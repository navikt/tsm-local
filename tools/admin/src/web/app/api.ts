import { hc } from 'hono/client'

import type { AppType } from '@/server/server.ts'

export const client = hc<AppType>('/')
