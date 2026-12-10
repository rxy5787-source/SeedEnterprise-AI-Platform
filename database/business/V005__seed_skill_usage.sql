CREATE TABLE seed_skill_usage (
 execution_id BIGINT NOT NULL PRIMARY KEY,
 tenant_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 decision VARCHAR(16) NOT NULL,
 applied_fields INT NOT NULL,
 modified_fields INT NOT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(execution_id) REFERENCES seed_skill_execution(id),
 CHECK(decision IN ('CONFIRMED','DISCARDED')),
 CHECK(applied_fields BETWEEN 0 AND 200),
 CHECK(modified_fields BETWEEN 0 AND applied_fields),
 CHECK(decision <> 'DISCARDED' OR (applied_fields=0 AND modified_fields=0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
