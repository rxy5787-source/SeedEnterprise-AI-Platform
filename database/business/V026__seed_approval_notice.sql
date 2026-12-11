CREATE TABLE seed_approval_notice_outbox (
 tenant_id BIGINT NOT NULL, event_id BIGINT NOT NULL, dept_id BIGINT NOT NULL,
 recipient_id BIGINT NOT NULL, plan_id BIGINT NOT NULL, revision INT NOT NULL,
 decision VARCHAR(16) NOT NULL, status VARCHAR(16) NOT NULL DEFAULT 'PENDING',
 attempts INT NOT NULL DEFAULT 0, next_attempt_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 PRIMARY KEY(tenant_id,event_id), KEY idx_approval_notice_due(status,next_attempt_at)
) ENGINE=InnoDB;
INSERT INTO system_notify_template (name,code,type,nickname,content,params,status,remark,creator,updater)
SELECT '审批结果提醒','seed_approval_notice',1,'审批结果','生产计划审批结果','["planId","revision","eventKey"]',0,'生产计划审批结果通知','system','system'
WHERE NOT EXISTS (SELECT 1 FROM system_notify_template WHERE code='seed_approval_notice' AND deleted=0);
