-- Explicit tenant-scoped department/post mappings. No automatic backfill.
CREATE TABLE seed_dept_post (
 tenant_id BIGINT NOT NULL,
 dept_id BIGINT NOT NULL,
 post_id BIGINT NOT NULL,
 created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 PRIMARY KEY (tenant_id, dept_id, post_id),
 KEY idx_seed_dept_post_reverse (tenant_id, post_id, dept_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
