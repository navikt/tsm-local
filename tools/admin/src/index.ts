import { serve } from 'bun'

import { app } from '@/server/server.ts'

import index from './web/index.html'

const server = serve({
    routes: {
        '/api/*': app.fetch,
        '/*': index,
    },
    development: process.env.NODE_ENV !== 'production' && {
        // Enable browser hot reloading in development
        hmr: true,
        // Echo console logs from the browser to the server
        console: true,
    },
})

console.log(`🚀 tsm-local-admin running at ${server.url}`)
