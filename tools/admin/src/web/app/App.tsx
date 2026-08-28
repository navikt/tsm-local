import { Heading, Page, Tabs } from '@navikt/ds-react'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { useState, type ReactElement } from 'react'

import '../index.css'

import { APPS } from './apps.ts'
import { LogViewer } from './LogViewer.tsx'

const queryClient = new QueryClient({
    defaultOptions: {
        queries: {
            retry: false,
            refetchOnWindowFocus: false,
        },
    },
})

export function App(): ReactElement {
    const [active, setActive] = useState(APPS[0]?.id ?? '')

    return (
        <QueryClientProvider client={queryClient}>
            <Page>
                <Page.Block as="header" width="xl" gutters className="py-6">
                    <Heading level="1" size="large">
                        TSM Local Admin
                    </Heading>
                </Page.Block>
                <Page.Block as="main" width="xl" gutters>
                    <Tabs value={active} onChange={setActive}>
                        <Tabs.List>
                            {APPS.map((app) => (
                                <Tabs.Tab key={app.id} value={app.id} label={app.label} />
                            ))}
                        </Tabs.List>
                        {APPS.map((app) => (
                            <Tabs.Panel key={app.id} value={app.id}>
                                {active === app.id && <LogViewer appId={app.id} />}
                            </Tabs.Panel>
                        ))}
                    </Tabs>
                </Page.Block>
            </Page>
        </QueryClientProvider>
    )
}
