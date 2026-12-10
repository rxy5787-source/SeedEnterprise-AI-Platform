CREATE TABLE seed_department_route (
 tenant_id BIGINT NOT NULL,
 source_dept_id BIGINT NOT NULL,
 initiating_action VARCHAR(32) NOT NULL,
 target_action VARCHAR(32) NOT NULL,
 target_dept_id BIGINT NOT NULL,
 enabled TINYINT NOT NULL DEFAULT 1,
 PRIMARY KEY(tenant_id,source_dept_id,initiating_action,target_action,target_dept_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
