-- Candidate migration after V001; test on disposable MySQL first.
CREATE TABLE seed_plan_submission (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 tenant_id BIGINT NOT NULL, dept_id BIGINT NOT NULL,
 plan_id BIGINT NOT NULL, revision INT NOT NULL,
 submitter_id BIGINT NOT NULL, snapshot JSON NOT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uk_submission (tenant_id,plan_id,revision),
 FOREIGN KEY (tenant_id,plan_id) REFERENCES seed_production_plan(tenant_id,id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
ALTER TABLE seed_quality_exception ADD COLUMN handler_id BIGINT NULL;
ALTER TABLE seed_task ADD INDEX idx_candidate (tenant_id,candidate_role,candidate_dept_id,status), ADD INDEX idx_assignee (tenant_id,assignee_id,status);
ALTER TABLE seed_state_history ADD INDEX idx_biz_history (tenant_id,biz_type,biz_id,id);
ALTER TABLE seed_production_batch ADD UNIQUE KEY uk_plan_once (tenant_id,plan_id);
