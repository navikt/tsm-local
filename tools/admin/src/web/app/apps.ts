export type LocalApp = {
    /** docker compose service name */
    id: string
    label: string
}

export const APPS: LocalApp[] = [
    { id: 'syk-inn', label: 'syk-inn' },
    { id: 'syk-inn-wonderwall', label: 'syk-inn (wonderwall)' },
    { id: 'syk-inn-api', label: 'syk-inn-api' },
    { id: 'tsm-pdl-cache', label: 'tsm-pdl-cache' },
    { id: 'local-stubs', label: 'local-stubs' },
]
