CREATE TABLE seed_assistant_field_feedback (
 execution_id BIGINT NOT NULL,
 field_name VARCHAR(128) NOT NULL,
 verdict VARCHAR(24) NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 PRIMARY KEY(execution_id,field_name),
 CONSTRAINT fk_seed_field_snapshot FOREIGN KEY(execution_id) REFERENCES seed_assistant_draft_snapshot(execution_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
