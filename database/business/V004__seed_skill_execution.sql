CREATE TABLE seed_skill_execution (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 tenant_id BIGINT NOT NULL,
 dept_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 skill VARCHAR(32) NOT NULL,
 status VARCHAR(16) NOT NULL,
 elapsed_ms BIGINT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 finish_time DATETIME NULL,
 KEY idx_actor_skill (tenant_id,actor_id,skill,create_time),
 CHECK (status IN ('RUNNING','SUCCEEDED','FAILED')),
 CHECK (elapsed_ms IS NULL OR elapsed_ms>=0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
