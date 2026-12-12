-- Read-only diagnostics. Set @seed_tenant_id and @seed_user_id explicitly.
SELECT u.id,u.username,u.tenant_id,r.id AS role_id,r.code,r.status AS role_status
FROM system_users u JOIN system_user_role ur ON ur.user_id=u.id AND ur.tenant_id=u.tenant_id AND ur.deleted=0
JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=u.tenant_id AND r.deleted=0
WHERE u.id=@seed_user_id AND u.tenant_id=@seed_tenant_id AND u.deleted=0;
SELECT id,name,parent_id,path,component,component_name,status,visible,deleted
FROM system_menu WHERE id IN (1,7,8) OR component IN ('system/dept/index','system/post/index') OR path='/system';
SELECT id,name,permission,parent_id,status,deleted FROM system_menu
WHERE permission LIKE 'system:dept:%' OR permission LIKE 'system:post:%';
SELECT id,name,parent_id,status FROM system_dept WHERE tenant_id=@seed_tenant_id AND deleted=0;
SELECT id,name,code,status FROM system_post WHERE tenant_id=@seed_tenant_id AND deleted=0;
