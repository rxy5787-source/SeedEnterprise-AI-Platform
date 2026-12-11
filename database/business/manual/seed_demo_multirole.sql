-- Synthetic starter only; use the validated Python wrapper, never production.
SET NAMES utf8mb4;
START TRANSACTION;
SET @prod=NULL,@pd=NULL,@dt=NULL,@rd=NULL,@rdd=NULL,@sup=NULL,@sd=NULL,@qa=NULL,@qd=NULL,@wh=NULL,@wd=NULL;
-- The wrapper validates exact accounts, departments and roles before executing.
SELECT id,tenant_id,dept_id INTO @prod,@dt,@pd FROM system_users WHERE tenant_id=1 AND id=@demo_prod_id AND deleted=0 AND status=0;
SELECT id,dept_id INTO @rd,@rdd FROM system_users WHERE tenant_id=@dt AND id=@demo_rd_id AND deleted=0 AND status=0;
SELECT id,dept_id INTO @sup,@sd FROM system_users WHERE tenant_id=@dt AND id=@demo_sup_id AND deleted=0 AND status=0;
SELECT id,dept_id INTO @qa,@qd FROM system_users WHERE tenant_id=@dt AND id=@demo_qa_id AND deleted=0 AND status=0;
SELECT id,dept_id INTO @wh,@wd FROM system_users WHERE tenant_id=@dt AND id=@demo_wh_id AND deleted=0 AND status=0;
SET @ok=DATABASE()='seed_d0' AND @prod IS NOT NULL AND @rd IS NOT NULL AND @sup IS NOT NULL AND @qa IS NOT NULL AND @wh IS NOT NULL;
INSERT INTO seed_variety(tenant_id,dept_id,creator,code,name,crop,status,owner_id)
SELECT @dt,@rdd,'demo-fixture','DEMO-CORN-01','【演示】玉米品种一号','玉米','ACTIVE',@rd
WHERE @ok AND NOT EXISTS(SELECT 1 FROM seed_variety WHERE tenant_id=@dt AND code='DEMO-CORN-01');
INSERT INTO seed_site(tenant_id,dept_id,creator,code,name,address,area,area_unit,status)
SELECT @dt,@sd,'demo-fixture','DEMO-SITE-01','【演示】制种基地','虚构演示地址',100,'亩','ACTIVE'
WHERE @ok AND NOT EXISTS(SELECT 1 FROM seed_site WHERE tenant_id=@dt AND code='DEMO-SITE-01');
INSERT INTO seed_production_plan(tenant_id,dept_id,creator,plan_no,variety_id,site_id,planned_qty,unit,owner_id,start_date,end_date,status,revision)
SELECT @dt,@pd,'demo-fixture','DEMO-PLAN-01',v.id,s.id,1000,'kg',@prod,DATE_SUB(CURDATE(),INTERVAL 120 DAY),CURDATE(),'DRAFT',0
FROM seed_variety v JOIN seed_site s ON s.tenant_id=v.tenant_id
WHERE v.tenant_id=@dt AND v.dept_id=@rdd AND s.dept_id=@sd AND @ok AND v.creator='demo-fixture' AND s.creator='demo-fixture'
AND v.code='DEMO-CORN-01' AND s.code='DEMO-SITE-01' AND v.status='ACTIVE' AND s.status='ACTIVE'
AND NOT EXISTS(SELECT 1 FROM seed_production_plan WHERE tenant_id=@dt AND plan_no='DEMO-PLAN-01');
INSERT INTO seed_quality_standard(tenant_id,dept_id,creator,code,name,crop,revision,source_ref,effective_date,status)
SELECT @dt,@qd,'demo-fixture','DEMO-QS-01','【演示】玉米质检标准','玉米',1,'虚构测试阈值，非国家标准',CURDATE(),'DRAFT'
WHERE @ok AND NOT EXISTS(SELECT 1 FROM seed_quality_standard WHERE tenant_id=@dt AND code='DEMO-QS-01' AND revision=1);
INSERT INTO seed_quality_standard_item(tenant_id,dept_id,creator,standard_id,metric_code,metric_name,unit,min_value,max_value,required)
SELECT @dt,@qd,'demo-fixture',s.id,m.code,m.name,'%',m.lo,m.hi,1
FROM seed_quality_standard s CROSS JOIN (SELECT 'GERMINATION' code,'发芽率' name,85 lo,100 hi UNION ALL SELECT 'MOISTURE','水分',0,13) m
WHERE s.tenant_id=@dt AND s.dept_id=@qd AND @ok AND s.code='DEMO-QS-01' AND s.revision=1 AND s.creator='demo-fixture' AND s.status='DRAFT'
AND NOT EXISTS(SELECT 1 FROM seed_quality_standard_item i WHERE i.tenant_id=@dt AND i.standard_id=s.id AND i.metric_code=m.code);
INSERT INTO seed_warehouse(tenant_id,dept_id,creator,code,name,address,status)
SELECT @dt,@wd,'demo-fixture','DEMO-WH-01','【演示】成品仓库','虚构演示地址','ACTIVE'
WHERE @ok AND NOT EXISTS(SELECT 1 FROM seed_warehouse WHERE tenant_id=@dt AND code='DEMO-WH-01');
COMMIT;
SELECT IF(NOT COALESCE(@ok,0),'SKIPPED: verify database and demo account','Starter fixture executed; inspect DEMO records') AS result,@prod AS user_id,@dt AS tenant_id,@pd AS dept_id;
