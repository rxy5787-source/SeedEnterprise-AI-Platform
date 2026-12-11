CREATE TABLE seed_assistant_budget (
 tenant_id BIGINT NOT NULL, actor_id BIGINT NOT NULL, window_start BIGINT NOT NULL,
 calls INT NOT NULL DEFAULT 0,
 PRIMARY KEY(tenant_id,actor_id,window_start)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE seed_assistant_execution (
 id BIGINT NOT NULL AUTO_INCREMENT, tenant_id BIGINT NOT NULL, actor_id BIGINT NOT NULL,
 dept_id BIGINT NOT NULL, operation VARCHAR(32) NOT NULL,
 status VARCHAR(16) NOT NULL, started_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 finished_at DATETIME(3) NULL, duration_ms BIGINT NULL,
 PRIMARY KEY(id), KEY idx_seed_assistant_actor(tenant_id,actor_id,id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
