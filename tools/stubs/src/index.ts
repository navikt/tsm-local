import { unleashRoutes } from './unleash/unleash-routes.ts'

const server = Bun.serve({
    port: 1337,
    routes: {
        ...unleashRoutes,
        '/*': (request) => {
            console.warn(`Someone tried to access ${request.url}, this is not defined in tsm-local-stubs, 404`)
            return Response.json({ message: 'Not found' }, { status: 404 })
        },
    },
})

console.log(`tsm-local-stubs running at ${server.url.toString()}`)
