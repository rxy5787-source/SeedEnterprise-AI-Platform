CREATE TABLE seed_harvest_timing (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 tenant_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 record_id BIGINT NOT NULL,
 mode VARCHAR(16) NOT NULL,
 elapsed_ms BIGINT NOT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_record (tenant_id,record_id),
 FOREIGN KEY (tenant_id,record_id) REFERENCES seed_production_batch(tenant_id,id),
 CHECK(mode IN ('MANUAL','AI_ASSISTED')),
 CHECK(elapsed_ms BETWEEN 1 AND 3600000)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE seed_inspection_timing (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 tenant_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 record_id BIGINT NOT NULL,
 mode VARCHAR(16) NOT NULL,
 elapsed_ms BIGINT NOT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_record (tenant_id,record_id),
 FOREIGN KEY (tenant_id,record_id) REFERENCES seed_quality_report(tenant_id,id),
 CHECK(mode IN ('MANUAL','AI_ASSISTED')),
 CHECK(elapsed_ms BETWEEN 1 AND 3600000)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;