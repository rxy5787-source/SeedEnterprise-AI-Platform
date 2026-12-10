CREATE TABLE seed_assistant_knowledge_feedback (
 execution_id BIGINT NOT NULL PRIMARY KEY,
 verdict VARCHAR(24) NOT NULL,
 citation_verdict VARCHAR(24) NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 CONSTRAINT fk_seed_knowledge_execution FOREIGN KEY(execution_id) REFERENCES seed_assistant_execution(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
ALTER TABLE seed_assistant_execution ADD COLUMN citation_count INT NULL;
