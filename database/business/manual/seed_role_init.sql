-- Explicit offline initialization, not an automatic migration.
-- Set @seed_tenant_id to the verified target tenant in the same connection.
-- Run with backend stopped and backup taken; restart to invalidate permission caches.
START TRANSACTION;
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '研发人员','seed_rd_operator',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_rd_operator' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:variety:write','seed:variety:write',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:variety:write' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:variety:write' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_rd_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:variety:activate','seed:variety:activate',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:variety:activate' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:variety:activate' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_rd_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '生产人员','seed_production_operator',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_production_operator' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:site:read','seed:site:read',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:site:read' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:site:read' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_production_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:plan:write','seed:plan:write',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:plan:write' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:plan:write' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_production_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:plan:submit','seed:plan:submit',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:plan:submit' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:plan:submit' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_production_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:harvest:complete','seed:harvest:complete',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:harvest:complete' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:harvest:complete' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_production_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '生产审核人员','seed_production_reviewer',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_production_reviewer' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:plan:review','seed:plan:review',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:plan:review' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:plan:review' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_production_reviewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:site:write','seed:site:write',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:site:write' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:site:write' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_production_reviewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '加工人员','seed_processing_operator',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_processing_operator' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:processing:complete','seed:processing:complete',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:processing:complete' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:processing:complete' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_processing_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '质检人员','seed_quality_operator',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_quality_operator' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:report:submit','seed:report:submit',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:report:submit' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:report:submit' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_quality_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:exception:handle','seed:exception:handle',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:exception:handle' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:exception:handle' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_quality_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '质检审核人员','seed_quality_reviewer',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_quality_reviewer' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:report:review','seed:report:review',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:report:review' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:report:review' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_quality_reviewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:exception:decide','seed:exception:decide',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:exception:decide' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:exception:decide' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_quality_reviewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:standard:write','seed:standard:write',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:standard:write' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:standard:write' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_quality_reviewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:standard:activate','seed:standard:activate',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:standard:activate' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:standard:activate' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_quality_reviewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '仓储人员','seed_warehouse_operator',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_warehouse_operator' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:receipt:confirm','seed:receipt:confirm',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:receipt:confirm' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:receipt:confirm' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_warehouse_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:inventory:read','seed:inventory:read',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:inventory:read' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:inventory:read' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_warehouse_operator' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '仓储管理员','seed_warehouse_manager',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_warehouse_manager' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:warehouse:write','seed:warehouse:write',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:warehouse:write' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:warehouse:write' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_warehouse_manager' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:inventory:read','seed:inventory:read',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:inventory:read' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:inventory:read' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_warehouse_manager' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '业务调度员','seed_business_dispatcher',100,3,0,2,'Seed P0 business role',@seed_tenant_id,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_business_dispatcher' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:task:assign','seed:task:assign',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:task:assign' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:task:assign' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_business_dispatcher' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT 'seed:task:transfer','seed:task:transfer',3,0,0,0,'seed-init'
WHERE @seed_tenant_id IS NOT NULL AND EXISTS(SELECT 1 FROM system_tenant WHERE id=@seed_tenant_id AND deleted=0 AND status=0)
AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:task:transfer' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-init' FROM system_role r JOIN system_menu m ON m.permission='seed:task:transfer' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-init'
WHERE r.tenant_id=@seed_tenant_id AND r.code='seed_business_dispatcher' AND r.deleted=0 AND r.status=0 AND r.creator='seed-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
COMMIT;
-- No employee assignments. Existing non-seed-init roles are never granted permissions.
