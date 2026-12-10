-- Synthetic, local-only D0 baseline. Supply @seed_admin_hash and @seed_oauth_secret before import.
START TRANSACTION;
INSERT INTO system_tenant (id,name,contact_user_id,contact_name,contact_mobile,status,websites,package_id,expire_time,account_count)
VALUES (1,'芋道源码',1,'本地演示管理员','',0,'',0,'2099-12-31 23:59:59',100);
INSERT INTO system_dept (id,name,parent_id,sort,status,tenant_id)
VALUES (103,'模拟种业部门',0,1,0,1);
INSERT INTO system_users (id,username,password,nickname,dept_id,email,mobile,avatar,status,tenant_id)
VALUES (1,'admin',@seed_admin_hash,'本地演示管理员',103,'','','',0,1);
INSERT INTO system_role (id,name,code,sort,data_scope,status,type,tenant_id) VALUES
(1,'超级管理员','super_admin',1,1,0,1,1),
(248,'普通员工','seed_employee',40,1,0,2,1),
(249,'知识管理员','seed_knowledge_admin',41,1,0,2,1),
(250,'部门负责人','seed_department_lead',42,1,0,2,1),
(251,'AI产品经理','seed_ai_product_manager',43,1,0,2,1),
(252,'技术管理员','seed_technical_admin',44,1,0,2,1);
INSERT INTO system_user_role (user_id,role_id,tenant_id) VALUES (1,1,1);
INSERT INTO system_role_menu (role_id,menu_id,tenant_id) VALUES
(252,1,1),(252,4,1),(252,5,1),(252,6,1),(252,7,1),(252,12,1),
(252,21,1),(252,22,1),(252,23,1),(252,30,1),(252,35,1),(252,39,1),(252,62,1),(252,64,1);
INSERT INTO system_oauth2_client
(id,client_id,secret,name,logo,status,access_token_validity_seconds,refresh_token_validity_seconds,redirect_uris,authorized_grant_types,scopes,auto_approve_scopes,authorities,resource_ids,additional_information)
VALUES (1,'default',@seed_oauth_secret,'本地管理后台','',0,1800,2592000,'[]',
'["password","refresh_token"]','["user.read","user.write"]','[]','[]','[]','{}');
COMMIT;
