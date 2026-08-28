import { BodyShort, Box, CopyButton, Detail, HStack, Loader, Alert, Button } from '@navikt/ds-react'
import { useQuery } from '@tanstack/react-query'
import type { ReactElement } from 'react'

import { client } from './api.ts'

async function fetchLogs(appId: string): Promise<string> {
    const response = await client.api.logs[':app'].$get({ param: { app: appId } })

    if (!response.ok) {
        throw new Error(`Klarte ikke hente logger for ${appId} (${response.status})`)
    }

    return response.text()
}

export function LogViewer({ appId }: { appId: string }): ReactElement {
    const { data, error, isPending, isFetching, refetch } = useQuery({
        queryKey: ['logs', appId],
        queryFn: () => fetchLogs(appId),
        refetchInterval: 5000,
    })

    if (isPending) {
        return (
            <HStack gap="space-8" align="center" paddingBlock="space-16">
                <Loader size="small" />
                <BodyShort>Laster logger for {appId}...</BodyShort>
            </HStack>
        )
    }

    if (error) {
        return (
            <Alert variant="error" className="mt-4">
                {error.message}
            </Alert>
        )
    }

    const logs = data.trim()

    return (
        <div className="mt-4">
            <HStack gap="space-8" align="center" justify="space-between" className="mb-2">
                <Detail>{isFetching ? 'Oppdaterer...' : 'Oppdateres hvert 5. sekund'}</Detail>
                <HStack gap="space-4">
                    <CopyButton copyText={logs} size="small" text="Kopier" />
                    <Button size="small" variant="secondary" onClick={() => refetch()} loading={isFetching}>
                        Oppdater
                    </Button>
                </HStack>
            </HStack>
            <Box background="neutral-moderate" borderRadius="8" padding="space-16" className="max-h-[70vh] overflow-auto">
                <pre className="text-xs whitespace-pre-wrap break-all font-mono">
                    {logs || 'Ingen logger for denne appen.'}
                </pre>
            </Box>
        </div>
    )
}
