-- Candidate migration after V001; not executed. MySQL 8.0.16+.
CREATE TABLE seed_plan_submission (
 id BIGINT NOT NULL AUTO_INCREMENT,
 tenant_id BIGINT NOT NULL,
 dept_id BIGINT NOT NULL,
 creator VARCHAR(64) NOT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 plan_id BIGINT NOT NULL,
 revision INT NOT NULL,
 submitter_id BIGINT NOT NULL,
 snapshot_json JSON NOT NULL,
 PRIMARY KEY(id),
 UNIQUE KEY uk_plan_revision(tenant_id,plan_id,revision),
 FOREIGN KEY(tenant_id,plan_id) REFERENCES seed_production_plan(tenant_id,id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
ALTER TABLE seed_quality_exception ADD COLUMN handler_id BIGINT NULL, ADD COLUMN handled_at DATETIME NULL;
ALTER TABLE seed_task ADD KEY idx_candidate(tenant_id,candidate_role,candidate_dept_id,status,id), ADD KEY idx_assignee(tenant_id,assignee_id,status,id), ADD KEY idx_object(tenant_id,biz_type,biz_id,status);
ALTER TABLE seed_state_history ADD KEY idx_object_time(tenant_id,biz_type,biz_id,occurred_at,id);
ALTER TABLE seed_production_batch ADD UNIQUE KEY uk_one_harvest(tenant_id,plan_id);
ALTER TABLE seed_quality_release ADD UNIQUE KEY uk_one_release(tenant_id,batch_id);
ALTER TABLE seed_processing_batch ADD COLUMN termination_reason TEXT NULL;
