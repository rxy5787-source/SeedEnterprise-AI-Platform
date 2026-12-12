-- Add synthetic organization defaults only to the seed tenant; never reassign existing users.
START TRANSACTION;
SET @seed_org_root = (SELECT IF(COUNT(*)=1,MIN(id),NULL) FROM system_dept WHERE tenant_id=1 AND name='种业企业总部' AND parent_id=0 AND deleted=0 AND status=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '研发部',@seed_org_root,20,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='研发部' AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '生产部',@seed_org_root,21,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='生产部' AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '加工部',@seed_org_root,22,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='加工部' AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '质量管理部',@seed_org_root,23,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='质量管理部' AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '仓储物流部',@seed_org_root,24,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='仓储物流部' AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '市场销售部',@seed_org_root,25,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='市场销售部' AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '数字化管理部',@seed_org_root,26,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='数字化管理部' AND deleted=0);
INSERT INTO system_dept(name,parent_id,sort,status,tenant_id,creator)
SELECT '综合管理部',@seed_org_root,27,0,1,'seed-org-init' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_dept WHERE tenant_id=1 AND name='综合管理部' AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'RD','研发人员',20,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='RD' OR name='研发人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'PROD','生产人员',21,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='PROD' OR name='生产人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'PROD_REVIEW','生产审核人员',22,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='PROD_REVIEW' OR name='生产审核人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'PROCESS','加工人员',23,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='PROCESS' OR name='加工人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'QC','质检人员',24,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='QC' OR name='质检人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'QC_REVIEW','质检审核人员',25,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='QC_REVIEW' OR name='质检审核人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'WAREHOUSE','仓储人员',26,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='WAREHOUSE' OR name='仓储人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'WH_MANAGER','仓储负责人',27,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='WH_MANAGER' OR name='仓储负责人') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'SALES','销售人员',28,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='SALES' OR name='销售人员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'DISPATCH','业务调度员',29,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='DISPATCH' OR name='业务调度员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'PM','AI产品经理',30,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='PM' OR name='AI产品经理') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'AI_DEV','AI开发工程师',31,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='AI_DEV' OR name='AI开发工程师') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'KNOWLEDGE','知识管理员',32,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='KNOWLEDGE' OR name='知识管理员') AND deleted=0);
INSERT INTO system_post(code,name,sort,status,tenant_id,creator,remark)
SELECT 'MANAGER','企业管理人员',33,0,1,'seed-org-init','种业演示基础岗位，不自动授予角色' WHERE @seed_org_root IS NOT NULL AND NOT EXISTS (SELECT 1 FROM system_post WHERE tenant_id=1 AND (code='MANAGER' OR name='企业管理人员') AND deleted=0);
COMMIT;
