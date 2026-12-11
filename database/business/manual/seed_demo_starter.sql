-- Synthetic starter data only. Run manually on seed_b0_dev, with application stopped.
-- Set @demo_user_id to an existing authorized demo account ID in this same connection.
-- No role changes, no approvals, no stock, no migration. Use mysql without --force.
SET NAMES utf8mb4;
START TRANSACTION;
SET @du = NULL, @dt = NULL, @dd = NULL;
SELECT u.id,u.tenant_id,u.dept_id INTO @du,@dt,@dd
FROM system_users u JOIN system_tenant t ON t.id=u.tenant_id
JOIN system_dept d ON d.id=u.dept_id AND d.tenant_id=u.tenant_id
WHERE DATABASE()='seed_b0_dev' AND u.id=@demo_user_id
AND u.deleted=0 AND u.status=0 AND t.deleted=0 AND t.status=0 AND d.deleted=0 AND d.status=0;
INSERT INTO seed_variety(tenant_id,dept_id,creator,code,name,crop,status,owner_id)
SELECT @dt,@dd,'demo-fixture','DEMO-CORN-01','【演示】玉米品种一号','玉米','ACTIVE',@du
WHERE @du IS NOT NULL AND NOT EXISTS(SELECT 1 FROM seed_variety WHERE tenant_id=@dt AND code='DEMO-CORN-01');
INSERT INTO seed_site(tenant_id,dept_id,creator,code,name,address,area,area_unit,status)
SELECT @dt,@dd,'demo-fixture','DEMO-SITE-01','【演示】制种基地','虚构演示地址',100,'亩','ACTIVE'
WHERE @du IS NOT NULL AND NOT EXISTS(SELECT 1 FROM seed_site WHERE tenant_id=@dt AND code='DEMO-SITE-01');
INSERT INTO seed_production_plan(tenant_id,dept_id,creator,plan_no,variety_id,site_id,planned_qty,unit,owner_id,start_date,end_date,status,revision)
SELECT @dt,@dd,'demo-fixture','DEMO-PLAN-01',v.id,s.id,1000,'kg',@du,CURDATE(),DATE_ADD(CURDATE(),INTERVAL 90 DAY),'DRAFT',0
FROM seed_variety v JOIN seed_site s ON s.tenant_id=v.tenant_id
WHERE v.tenant_id=@dt AND v.dept_id=@dd AND s.dept_id=@dd AND v.creator='demo-fixture' AND s.creator='demo-fixture'
AND v.code='DEMO-CORN-01' AND s.code='DEMO-SITE-01' AND v.status='ACTIVE' AND s.status='ACTIVE'
AND NOT EXISTS(SELECT 1 FROM seed_production_plan WHERE tenant_id=@dt AND plan_no='DEMO-PLAN-01');
INSERT INTO seed_quality_standard(tenant_id,dept_id,creator,code,name,crop,revision,source_ref,effective_date,status)
SELECT @dt,@dd,'demo-fixture','DEMO-QS-01','【演示】玉米质检标准','玉米',1,'虚构测试阈值，非国家标准',CURDATE(),'DRAFT'
WHERE @du IS NOT NULL AND NOT EXISTS(SELECT 1 FROM seed_quality_standard WHERE tenant_id=@dt AND code='DEMO-QS-01' AND revision=1);
INSERT INTO seed_quality_standard_item(tenant_id,dept_id,creator,standard_id,metric_code,metric_name,unit,min_value,max_value,required)
SELECT @dt,@dd,'demo-fixture',s.id,m.code,m.name,'%',m.lo,m.hi,1
FROM seed_quality_standard s CROSS JOIN (SELECT 'GERMINATION' code,'发芽率' name,85 lo,100 hi UNION ALL SELECT 'MOISTURE','水分',0,13) m
WHERE s.tenant_id=@dt AND s.dept_id=@dd AND s.code='DEMO-QS-01' AND s.revision=1 AND s.creator='demo-fixture' AND s.status='DRAFT'
AND NOT EXISTS(SELECT 1 FROM seed_quality_standard_item i WHERE i.tenant_id=@dt AND i.standard_id=s.id AND i.metric_code=m.code);
INSERT INTO seed_warehouse(tenant_id,dept_id,creator,code,name,address,status)
SELECT @dt,@dd,'demo-fixture','DEMO-WH-01','【演示】成品仓库','虚构演示地址','ACTIVE'
WHERE @du IS NOT NULL AND NOT EXISTS(SELECT 1 FROM seed_warehouse WHERE tenant_id=@dt AND code='DEMO-WH-01');
COMMIT;
SELECT IF(@du IS NULL,'SKIPPED: verify database and demo account','Starter fixture executed; inspect DEMO records') AS result,@du AS user_id,@dt AS tenant_id,@dd AS dept_id;
