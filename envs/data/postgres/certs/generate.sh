#!/usr/bin/env bash
# Regenerates the local-development Postgres TLS certificates.
#
# These certs are checked in to git on purpose: they are only ever used by the
# local docker-compose setup, and having them checked in means `docker compose up`
# works without any extra setup steps. They are NOT secret.
#
# The certs are mounted read-only at /certs in both the `postgres` container
# (server cert) and the `syk-inn-api` container (client cert), since syk-inn-api
# uses r2dbc and requires DB_SSLCERT / DB_SSLKEY_PK8 / DB_SSLROOTCERT.
#
# Note: the server cert CN/SAN must match the hostname used to connect (`postgres`,
# the compose service name), and the client cert CN must match the database
# username (`tsm-local`).

set -euo pipefail

cd "$(dirname "$0")"

DAYS=7300 # ~20 years, so nobody has to think about this again

openssl req -new -x509 -nodes -days $DAYS -newkey rsa:2048 \
	-keyout ca.key -out ca.crt -subj "/CN=tsm-local-ca"

openssl req -new -nodes -newkey rsa:2048 \
	-keyout server.key -out server.csr -subj "/CN=postgres"
printf "subjectAltName=DNS:postgres,DNS:localhost,IP:127.0.0.1\n" >server.ext
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
	-out server.crt -days $DAYS -extfile server.ext

openssl req -new -nodes -newkey rsa:2048 \
	-keyout client.key -out client.csr -subj "/CN=tsm-local"
openssl x509 -req -in client.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
	-out client.crt -days $DAYS

# The postgres JDBC/R2DBC driver only reads unencrypted DER-encoded PKCS#8 keys.
openssl pkcs8 -topk8 -inform PEM -outform DER -in client.key -out client.key.pk8 -nocrypt

rm -f ./*.csr server.ext ca.srl
chmod 644 ./*.crt ./*.key ./*.pk8

echo "Done. Regenerated certs in $(pwd)"
