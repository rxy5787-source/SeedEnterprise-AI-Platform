-- B9.7 candidate migration. Apply explicitly after canonical V002.
CREATE TABLE seed_ai_execution (
 id BIGINT NOT NULL AUTO_INCREMENT,
 tenant_id BIGINT NOT NULL,
 dept_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 report_id BIGINT NOT NULL,
 report_version INT NOT NULL,
 snapshot_hash CHAR(64) NOT NULL,
 prompt_version VARCHAR(32) NOT NULL,
 model VARCHAR(128) NOT NULL,
 model_version VARCHAR(128) NULL,
 request_key VARCHAR(128) NOT NULL,
 input_snapshot JSON NOT NULL,
 evidence_json JSON NOT NULL,
 output_json JSON NULL,
 status VARCHAR(32) NOT NULL,
 error_code VARCHAR(64) NULL,
 elapsed_ms BIGINT NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 finish_time DATETIME NULL,
 PRIMARY KEY(id),
 UNIQUE KEY uk_tenant_id(tenant_id,id),
 UNIQUE KEY uk_request(tenant_id,actor_id,request_key),
 KEY idx_report(tenant_id,report_id,id),
 KEY idx_running(status,create_time),
 FOREIGN KEY(tenant_id,report_id) REFERENCES seed_quality_report(tenant_id,id),
 CHECK(status IN ('RUNNING','SUCCEEDED','FAILED','INVALID_OUTPUT','STALE')),
 CHECK(elapsed_ms IS NULL OR elapsed_ms >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE seed_ai_feedback (
 id BIGINT NOT NULL AUTO_INCREMENT,
 tenant_id BIGINT NOT NULL,
 execution_id BIGINT NOT NULL,
 actor_id BIGINT NOT NULL,
 rating VARCHAR(16) NOT NULL,
 comment VARCHAR(2000) NULL,
 create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY(id),
 KEY idx_execution(tenant_id,execution_id,id),
 FOREIGN KEY(tenant_id,execution_id) REFERENCES seed_ai_execution(tenant_id,id),
 CHECK(rating IN ('HELPFUL','UNHELPFUL','INCORRECT'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
