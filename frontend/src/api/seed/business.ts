import request from '@/config/axios'
export type TaskScope = 'mine' | 'available' | 'done'
export interface SeedTask {business_no?:string|null;
  id: string
  biz_id: string
  biz_type: string
  action: string
  status: string
  version: number
  create_time: string
}
export interface CursorPage<T> { items: T[]; nextCursor: string | null }
export type BusinessRow = Record<string, unknown>
export const taskPage = (scope: TaskScope, before?: string) =>
  request.get<CursorPage<SeedTask>>({ url: '/seed/tasks/page', params: { scope, before, limit: 20 } })
export const claimTask = (task: SeedTask) =>
  request.post<boolean>({ url: '/seed/tasks/' + task.id + '/claim', data: { expectedVersion: task.version } })
export const businessPage = (resource: string, before?: string) =>
  request.get<CursorPage<BusinessRow>>({ url: '/seed/' + resource + '/page', params: { before, limit: 20 } })
export const businessDetail = (resource: string, id: string) =>
  request.get<BusinessRow>({ url: '/seed/' + resource + '/' + id })
export const businessWrite = (path: string, data: unknown, key: string, method: 'post' | 'put' = 'post') =>
  request[method]<string>({ url: '/seed/' + path, data, headers: { 'Idempotency-Key': key } })

export const taskNoticeState = (id: string) => request.get<{ state: 'mine' | 'available' | 'done' | 'unavailable' }>({ url: '/seed/tasks/' + id + '/notice-state' })
