-- Manual only; backup first. Create b0demo via user management with a local password and department.
-- Set @seed_tenant_id and @seed_demo_user_id in this connection before execution.
-- Never run on production. No password or account is created by this script.
START TRANSACTION;
SET @demo_ok = DATABASE() IN ('seed_b0_dev','seed_hr_demo','seed_hr_demo_verify') AND EXISTS (
 SELECT 1 FROM system_users WHERE id=@seed_demo_user_id AND tenant_id=@seed_tenant_id
 AND username='b0demo' AND dept_id IS NOT NULL AND deleted=0 AND status=0
) AND NOT EXISTS (
 SELECT 1 FROM system_user_role ur JOIN system_role r ON r.id=ur.role_id
 WHERE ur.user_id=@seed_demo_user_id AND ur.deleted=0 AND r.deleted=0 AND r.code<>'seed_demo_viewer'
);
INSERT INTO system_role(name,code,sort,data_scope,status,type,remark,tenant_id,creator)
SELECT '综合演示只读','seed_demo_viewer',100,3,0,2,'Development department read only',@seed_tenant_id,'seed-demo-init'
WHERE @demo_ok AND NOT EXISTS(SELECT 1 FROM system_role WHERE tenant_id=@seed_tenant_id AND code='seed_demo_viewer' AND deleted=0);
INSERT INTO system_menu(name,permission,type,parent_id,status,visible,creator)
SELECT '演示查询','seed:demo:read',3,0,0,0,'seed-demo-init'
WHERE @demo_ok AND NOT EXISTS(SELECT 1 FROM system_menu WHERE permission='seed:demo:read' AND deleted=0);
INSERT INTO system_role_menu(role_id,menu_id,tenant_id,creator)
SELECT r.id,m.id,r.tenant_id,'seed-demo-init' FROM system_role r JOIN system_menu m ON m.permission='seed:demo:read' AND m.deleted=0 AND m.status=0 AND m.type=3 AND m.creator='seed-demo-init'
WHERE @demo_ok AND r.tenant_id=@seed_tenant_id AND r.code='seed_demo_viewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-demo-init'
AND NOT EXISTS(SELECT 1 FROM system_role_menu rm WHERE rm.role_id=r.id AND rm.menu_id=m.id AND rm.tenant_id=r.tenant_id AND rm.deleted=0);
INSERT INTO system_user_role(user_id,role_id,tenant_id,creator)
SELECT @seed_demo_user_id,r.id,r.tenant_id,'seed-demo-init' FROM system_role r
WHERE @demo_ok AND r.tenant_id=@seed_tenant_id AND r.code='seed_demo_viewer' AND r.deleted=0 AND r.status=0 AND r.creator='seed-demo-init'
AND NOT EXISTS(SELECT 1 FROM system_user_role ur WHERE ur.user_id=@seed_demo_user_id AND ur.role_id=r.id AND ur.deleted=0);
COMMIT;
SELECT @demo_ok AS eligible;
-- Verify actual role/permission assignment, refresh permission caches and log in again.
