-- Read-only inventory. Run against the existing seed database, not a fresh schema.
SELECT id,name,status,package_id,contact_user_id FROM system_tenant WHERE deleted=0;
SELECT t.id,t.name,
 (SELECT COUNT(*) FROM system_users u WHERE u.tenant_id=t.id AND u.deleted=0) AS users,
 (SELECT COUNT(*) FROM system_dept d WHERE d.tenant_id=t.id AND d.deleted=0) AS departments,
 (SELECT COUNT(*) FROM system_post p WHERE p.tenant_id=t.id AND p.deleted=0) AS posts,
 (SELECT COUNT(*) FROM system_role r WHERE r.tenant_id=t.id AND r.deleted=0) AS roles
FROM system_tenant t WHERE t.deleted=0;
SELECT a.id AS source_user_id,a.tenant_id AS source_tenant,b.id AS target_user_id,b.tenant_id AS target_tenant,a.username
FROM system_users a JOIN system_users b ON a.username=b.username AND a.tenant_id<b.tenant_id
WHERE a.deleted=0 AND b.deleted=0;
SELECT table_name FROM information_schema.columns
WHERE table_schema=DATABASE() AND column_name='tenant_id' ORDER BY table_name;
-- Generate read-only per-tenant counts for all seed business tables; review and execute the returned statements.
SELECT CONCAT('SELECT ',QUOTE(table_name),' AS table_name, tenant_id, COUNT(*) AS row_count FROM `',REPLACE(table_name,'`','``'),'` GROUP BY tenant_id;') AS audit_sql
FROM information_schema.columns WHERE table_schema=DATABASE() AND column_name='tenant_id' AND LEFT(table_name,5)='seed_' ORDER BY table_name;
-- No password hashes, writes, deletes or automatic account merging.

-- System management consolidation: shared menu catalog, no account or role copying.
-- The built-in package (0) and enabled super_admin are the existing seed baseline.
SELECT t.id AS tenant_id,t.name,t.package_id,u.id AS user_id,u.username,r.id AS role_id,r.code
FROM system_tenant t JOIN system_users u ON u.tenant_id=t.id AND u.deleted=0 AND u.status=0
JOIN system_user_role ur ON ur.user_id=u.id AND ur.tenant_id=t.id AND ur.deleted=0
JOIN system_role r ON r.id=ur.role_id AND r.tenant_id=t.id AND r.deleted=0 AND r.status=0
WHERE t.deleted=0 AND t.status=0 AND r.code='super_admin';
WITH RECURSIVE system_tree AS (
 SELECT id,parent_id,name,path,component,permission,type,status,visible,deleted,0 AS depth
 FROM system_menu WHERE parent_id=0 AND path='/system' AND deleted=0
 UNION ALL
 SELECT m.id,m.parent_id,m.name,m.path,m.component,m.permission,m.type,m.status,m.visible,m.deleted,s.depth+1
 FROM system_menu m JOIN system_tree s ON m.parent_id=s.id WHERE m.deleted=0 AND s.depth<20
)
SELECT * FROM system_tree ORDER BY depth,parent_id,id;
-- A disabled menu or missing parent requires review; never enable all menus automatically.
SELECT id,name,status,menu_ids FROM system_tenant_package WHERE deleted=0;
