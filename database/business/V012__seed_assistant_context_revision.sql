CREATE TABLE seed_assistant_context_revision (
 session_id BIGINT NOT NULL,
 version INT NOT NULL,
 input_text TEXT NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 PRIMARY KEY(session_id,version),
 CONSTRAINT fk_seed_context_session FOREIGN KEY(session_id) REFERENCES seed_assistant_session(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
