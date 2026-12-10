CREATE TABLE seed_assistant_draft_snapshot (
 execution_id BIGINT NOT NULL PRIMARY KEY,
 skill VARCHAR(32) NOT NULL,
 business_id BIGINT NULL,
 task_id BIGINT NULL,
 fields_json JSON NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 CONSTRAINT fk_seed_draft_execution FOREIGN KEY(execution_id) REFERENCES seed_assistant_execution(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
