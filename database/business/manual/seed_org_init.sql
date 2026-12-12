-- Optional demo organization setup. Stop backend, back up database, verify tenant and root department IDs.
-- Set @seed_tenant_id and @seed_root_dept_id explicitly in this connection before sourcing.
-- Does not update existing records, assign roles, or create accounts. Run serially.
START TRANSACTION;
SET @seed_org_ok = EXISTS(SELECT 1 FROM system_tenant t JOIN system_dept d ON d.tenant_id=t.id WHERE t.id=@seed_tenant_id AND t.deleted=0 AND t.status=0 AND d.id=@seed_root_dept_id AND d.parent_id=0 AND d.deleted=0 AND d.status=0);
SELECT @seed_org_ok AS valid_target;
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '研发部',@seed_root_dept_id,10,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_dept WHERE tenant_id=@seed_tenant_id AND parent_id=@seed_root_dept_id AND name='研发部' AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_RD_STAFF','研发专员',10,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_RD_STAFF' OR name='研发专员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_RD_LEAD','研发主管',20,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_RD_LEAD' OR name='研发主管') AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '生产部',@seed_root_dept_id,20,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_dept WHERE tenant_id=@seed_tenant_id AND parent_id=@seed_root_dept_id AND name='生产部' AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_PROD_STAFF','生产专员',30,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_PROD_STAFF' OR name='生产专员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_PROD_LEAD','生产主管',40,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_PROD_LEAD' OR name='生产主管') AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '加工部',@seed_root_dept_id,30,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_dept WHERE tenant_id=@seed_tenant_id AND parent_id=@seed_root_dept_id AND name='加工部' AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_PROC_STAFF','加工专员',50,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_PROC_STAFF' OR name='加工专员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_PROC_LEAD','加工主管',60,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_PROC_LEAD' OR name='加工主管') AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '质量部',@seed_root_dept_id,40,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_dept WHERE tenant_id=@seed_tenant_id AND parent_id=@seed_root_dept_id AND name='质量部' AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_QA_STAFF','质检专员',70,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_QA_STAFF' OR name='质检专员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_QA_LEAD','质检主管',80,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_QA_LEAD' OR name='质检主管') AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '仓储部',@seed_root_dept_id,50,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_dept WHERE tenant_id=@seed_tenant_id AND parent_id=@seed_root_dept_id AND name='仓储部' AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_WH_STAFF','仓储专员',90,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_WH_STAFF' OR name='仓储专员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator)
SELECT 'SEED_WH_LEAD','仓储主管',100,0,@seed_tenant_id,'seed-org-init' WHERE @seed_org_ok=1 AND NOT EXISTS(SELECT 1 FROM system_post WHERE tenant_id=@seed_tenant_id AND (code='SEED_WH_LEAD' OR name='仓储主管') AND deleted=0);
COMMIT;
SELECT id,name,parent_id,status FROM system_dept WHERE @seed_org_ok=1 AND tenant_id=@seed_tenant_id AND deleted=0;
SELECT id,code,name,status FROM system_post WHERE @seed_org_ok=1 AND tenant_id=@seed_tenant_id AND deleted=0;
