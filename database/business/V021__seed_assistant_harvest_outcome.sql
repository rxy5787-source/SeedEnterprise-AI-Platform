CREATE TABLE seed_assistant_harvest_outcome (
 execution_id BIGINT NOT NULL PRIMARY KEY,
 production_batch_id BIGINT NOT NULL,
 tenant_id BIGINT NOT NULL,
 comparison_json JSON NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 UNIQUE KEY uk_seed_assistant_harvest_result(tenant_id,production_batch_id),
 CONSTRAINT fk_seed_harvest_outcome_snapshot FOREIGN KEY(execution_id) REFERENCES seed_assistant_draft_snapshot(execution_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
