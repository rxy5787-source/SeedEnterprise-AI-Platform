CREATE TABLE seed_operation_timing (
 id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
 tenant_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 processing_batch_id BIGINT NOT NULL,
 mode VARCHAR(16) NOT NULL,
 elapsed_ms BIGINT NOT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_timing_batch (tenant_id,processing_batch_id),
 FOREIGN KEY (tenant_id,processing_batch_id) REFERENCES seed_processing_batch(tenant_id,id),
 CHECK(mode IN ('MANUAL','AI_ASSISTED')),
 CHECK(elapsed_ms BETWEEN 1 AND 3600000)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
