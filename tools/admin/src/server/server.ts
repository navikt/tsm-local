import { $ } from 'bun'
import { Hono } from 'hono'

const repoRoot = new URL('../../../../', import.meta.url).pathname

export const app = new Hono().basePath('/api')

const route = app.get('/logs/:app', async (c) => {
    const appName = c.req.param('app')
    const logs = await $`docker compose logs --no-color --tail 1000 ${appName}`.cwd(repoRoot).quiet().nothrow()

    if (logs.exitCode !== 0) {
        return c.text(logs.stderr.toString() || `Kunne ikke hente logger for ${appName}`, 500)
    }

    return c.text(logs.text())
})

export type AppType = typeof route
