import { Layout } from '@/utils/routerHelper'
import { seedAccess, seedLogSections, seedSystemSections } from './seedAccess'

export const seedProductEnabled = import.meta.env.VITE_SEED_PRODUCT !== 'false'
export { seedAccess }

export function seedSystemMenus(menus: AppCustomRouteRecordRaw[], roles: string[]) {
  if (!seedProductEnabled) return menus
  if (!seedAccess(roles).system) return []
  return menus.flatMap((menu) => {
    if (menu.path.replace(/\/+$/, '') !== '/system') return []
    // Super administrators retain every server-authorized System Management child.
    // Technical administrators keep the existing restricted product menu.
    if (roles.includes('super_admin')) return [menu]
    const section = (path: string) => path.replace(/^\/system\//, '').replace(/^\/+|\/+$/g, '')
    const children = (menu.children || []).filter((child) => seedSystemSections.includes(section(child.path)) && (section(child.path) !== 'menu' || roles.includes('super_admin')))
      .map((child) => section(child.path) === 'log'
        ? { ...child, children: (child.children || []).filter((item) => seedLogSections.includes(item.path)) }
        : child
      )
      .filter((child) => child.component || child.children?.length)
    return children.length ? [{ ...menu, children }] : []
  })
}

export const seedNavigation = [
  { path: '/index', name: 'SeedWorkbench', title: '企业工作台', icon: 'ep:house',
    view: () => import('@/views/SeedProduct/Workbench.vue') },
  { path: '/seed/assistant', name: 'SeedWorkAssistant', title: 'AI工作助手', icon: 'ep:magic-stick', access: 'businessTasks',
    view: () => import('@/views/seed/WorkAssistant.vue') },
  { path: '/seed/tasks', name: 'SeedBusinessTasks', title: '业务待办', icon: 'ep:list', access: 'businessTasks',
    view: () => import('@/views/seed/tasks/index.vue') },
  { path: '/seed/production', name: 'SeedProduction', title: '研发与生产', icon: 'ep:management', access: 'production',
    view: () => import('@/views/seed/production/index.vue') },
  { path: '/seed/processing', name: 'SeedProcessing', title: '加工管理', icon: 'ep:operation', access: 'processing',
    view: () => import('@/views/seed/processing/index.vue') },
  { path: '/seed/quality', name: 'SeedQuality', title: '质量管理', icon: 'ep:finished', access: 'quality',
    view: () => import('@/views/seed/quality/index.vue') },
  { path: '/seed/warehouse', name: 'SeedWarehouse', title: '仓储与库存', icon: 'ep:box', access: 'warehouse',
    view: () => import('@/views/seed/warehouse/index.vue') },
  { path: '/seed/trace', name: 'SeedTrace', title: '批次追溯', icon: 'ep:connection', access: 'trace',
    view: () => import('@/views/seed/trace/index.vue') },
  { path: '/d0-rag', name: 'SeedKnowledge', title: '知识资产中心', icon: 'ep:collection',
    view: () => import('@/views/D0Rag/Index.vue') },
  { path: '/ai-qa', name: 'SeedAsk', title: 'AI智能问答', icon: 'ep:chat-dot-round',
    view: () => import('@/views/D0Rag/Index.vue') },
  { path: '/business-assistants', name: 'SeedAssistants', title: '业务智能助手', icon: 'ep:briefcase',
    view: () => import('@/views/SeedProduct/Assistants.vue') },
  { path: '/ai-capabilities', name: 'SeedCapabilities', title: 'AI能力中心', icon: 'ep:cpu',
    access: 'capabilities', view: () => import('@/views/SeedProduct/Capabilities.vue') },
  { path: '/effect-evaluation', name: 'SeedEvaluation', title: '效果评估中心', icon: 'ep:data-analysis',
    access: 'evaluation', view: () => import('@/views/SeedProduct/Evaluation.vue') }
] as const

export function seedRouteAllowed(path: string, roles: string[]) {
  if (/^\/system\/menu\/?$/.test(path)) return roles.includes('super_admin')
  const entry = seedNavigation.find((item) => item.path === path.replace(/\/+$/, ''))
  return !entry || !('access' in entry) || seedAccess(roles)[entry.access]
}

export const seedRoutes: AppRouteRecordRaw[] = [
  { path: '/', redirect: '/index', name: 'SeedRoot', meta: { hidden: true } },
  ...seedNavigation.map((entry) => ({
    path: entry.path,
    component: Layout,
    name: entry.name + 'Layout',
    meta: { title: entry.title, icon: entry.icon },
    children: [{
      path: '',
      name: entry.name,
      component: entry.view,
      meta: { title: entry.title, icon: entry.icon, affix: entry.name === 'SeedWorkbench', noCache: true }
    }]
  }))
]
