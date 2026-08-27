#!/usr/bin/env bash
# Regenerates the local-development Kafka TLS keystores/truststores.
#
# These are checked in to git on purpose: they are only ever used by the local
# docker-compose setup and are NOT secret.
#
# Layout mirrors what NAIS/Aiven hands to an app:
#   - client.truststore.jks  -> KAFKA_TRUSTSTORE_PATH  (type: jks)
#   - client.keystore.p12    -> KAFKA_KEYSTORE_PATH    (type: PKCS12)
#   - one shared password    -> KAFKA_CREDSTORE_PASSWORD
#
# openssl runs on the host; keytool is borrowed from the kafka image, since the
# JKS format can only be produced by keytool.

set -euo pipefail

cd "$(dirname "$0")"

PASSWORD="localdev"
DAYS=7300 # ~20 years, so nobody has to think about this again
KAFKA_IMAGE="confluentinc/confluent-local:8.1.0"

keytool() {
	docker run --rm --user "$(id -u):$(id -g)" \
		-v "$PWD:/certs" -w /certs \
		--entrypoint keytool "$KAFKA_IMAGE" "$@"
}

rm -f ./*.crt ./*.key ./*.p12 ./*.jks ./*.srl credentials

# --- CA
openssl req -new -x509 -nodes -days $DAYS -newkey rsa:2048 \
	-keyout ca.key -out ca.crt -subj "/CN=tsm-local-kafka-ca"

# --- Broker cert. SAN must cover every host clients use to reach the broker.
openssl req -new -nodes -newkey rsa:2048 \
	-keyout broker.key -out broker.csr -subj "/CN=kafka"
printf "subjectAltName=DNS:kafka,DNS:localhost,IP:127.0.0.1\n" >broker.ext
openssl x509 -req -in broker.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
	-out broker.crt -days $DAYS -extfile broker.ext

# --- Client cert. Used by every app connecting over the SSL listener.
openssl req -new -nodes -newkey rsa:2048 \
	-keyout client.key -out client.csr -subj "/CN=tsm-local-client"
openssl x509 -req -in client.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
	-out client.crt -days $DAYS

# --- Broker stores: keystore with its own key, truststore with the CA (for client auth).
openssl pkcs12 -export -in broker.crt -inkey broker.key -certfile ca.crt \
	-name kafka -out broker.p12 -passout "pass:$PASSWORD"
keytool -importkeystore -noprompt \
	-srckeystore broker.p12 -srcstoretype PKCS12 -srcstorepass "$PASSWORD" \
	-destkeystore kafka.keystore.jks -deststoretype JKS -deststorepass "$PASSWORD" \
	-destkeypass "$PASSWORD"
keytool -importcert -noprompt -alias ca -file ca.crt \
	-keystore kafka.truststore.jks -storetype JKS -storepass "$PASSWORD"

# --- Client stores: PKCS12 keystore + JKS truststore, as the app expects.
openssl pkcs12 -export -in client.crt -inkey client.key -certfile ca.crt \
	-name client -out client.keystore.p12 -passout "pass:$PASSWORD"
keytool -importcert -noprompt -alias ca -file ca.crt \
	-keystore client.truststore.jks -storetype JKS -storepass "$PASSWORD"

# The confluent docker scripts read the store passwords from files in /etc/kafka/secrets.
printf '%s' "$PASSWORD" >credentials

rm -f ./*.csr broker.ext ca.srl broker.p12
chmod 644 ./*.crt ./*.key ./*.p12 ./*.jks credentials

echo "Done. Regenerated kafka certs in $(pwd) (password: $PASSWORD)"
