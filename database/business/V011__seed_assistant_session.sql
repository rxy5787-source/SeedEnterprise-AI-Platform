CREATE TABLE seed_assistant_session (
 id BIGINT NOT NULL AUTO_INCREMENT,
 tenant_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 dept_id BIGINT NOT NULL,
 input_text TEXT NOT NULL,
 version INT NOT NULL DEFAULT 0,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
 PRIMARY KEY(id),
 KEY idx_seed_session_owner(tenant_id,actor_id,dept_id,updated_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
