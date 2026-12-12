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
  const business = (...codes: string[]) => has('seed_demo_viewer') || codes.some(code => has('seed_'+code))
  return {
    businessTasks: business('production_operator','production_reviewer','processing_operator','quality_operator','quality_reviewer','warehouse_operator','business_dispatcher'),
    production: business('rd_operator','production_operator','production_reviewer'),
    processing: business('production_operator','processing_operator'),
    quality: business('quality_operator','quality_reviewer'),
    warehouse: business('warehouse_operator','warehouse_manager'),
    trace: business('production_operator','production_reviewer','processing_operator','quality_operator','quality_reviewer','warehouse_operator','warehouse_manager'),
    manageKnowledge: superAdmin || technical || knowledge,
    assistants: superAdmin || technical || product || lead,
    capabilities: superAdmin || technical || product,
    evaluation: superAdmin || technical || product || lead,
    system: superAdmin || technical
  }
}

export const seedSystemSections = ['user', 'dept', 'post', 'role', 'menu', 'log']
export const seedLogSections = ['operate-log', 'login-log', 'operateLog', 'loginLog']
