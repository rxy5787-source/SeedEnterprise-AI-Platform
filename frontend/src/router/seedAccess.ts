export const seedRoles = {
  employee: 'seed_employee',
  knowledge: 'seed_knowledge_admin',
  lead: 'seed_department_lead',
  product: 'seed_ai_product_manager',
  technical: 'seed_technical_admin'
} as const

export function seedAccess(roles: readonly string[]) {
  const has = (role: string) => roles.includes(role)
  const superAdmin = has('super_admin')
  const technical = has(seedRoles.technical)
  const product = has(seedRoles.product)
  const lead = has(seedRoles.lead)
  const knowledge = has(seedRoles.knowledge)
  return {
    manageKnowledge: superAdmin || technical || knowledge,
    assistants: superAdmin || technical || product || lead,
    capabilities: superAdmin || technical || product,
    evaluation: superAdmin || technical || product || lead,
    system: superAdmin || technical
  }
}

export const seedSystemSections = ['user', 'dept', 'role', 'menu', 'log']
export const seedLogSections = ['operate-log', 'login-log', 'operateLog', 'loginLog']
