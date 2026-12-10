CREATE TABLE seed_assistant_route_feedback (
 execution_id BIGINT NOT NULL PRIMARY KEY,
 predicted_skill VARCHAR(32) NOT NULL,
 selected_skill VARCHAR(32) NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 CONSTRAINT fk_seed_route_execution FOREIGN KEY(execution_id) REFERENCES seed_assistant_execution(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
ALTER TABLE seed_assistant_execution ADD COLUMN routed_skill VARCHAR(32) NULL;
