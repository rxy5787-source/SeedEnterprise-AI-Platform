-- Optional warehouse-specific stock thresholds in kg; no default thresholds.
CREATE TABLE seed_inventory_alert_rule (
 tenant_id BIGINT NOT NULL, dept_id BIGINT NOT NULL, warehouse_id BIGINT NOT NULL,
 min_available DECIMAL(18,3) NULL, max_on_hand DECIMAL(18,3) NULL,
 enabled TINYINT NOT NULL DEFAULT 0, version INT NOT NULL DEFAULT 0,
 updated_by BIGINT NULL, updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
 PRIMARY KEY(tenant_id,warehouse_id),
 CHECK(min_available IS NULL OR min_available>=0),
 CHECK(max_on_hand IS NULL OR max_on_hand>=0),
 CHECK(min_available IS NULL OR max_on_hand IS NULL OR min_available<=max_on_hand)
) ENGINE=InnoDB;
CREATE TABLE seed_inventory_alert_state (
 tenant_id BIGINT NOT NULL, lot_id BIGINT NOT NULL, alert_type VARCHAR(32) NOT NULL,
 dept_id BIGINT NOT NULL, warehouse_id BIGINT NOT NULL,
 active TINYINT NOT NULL DEFAULT 0, episode BIGINT NOT NULL DEFAULT 0,
 observed_qty DECIMAL(18,3) NULL, threshold_qty DECIMAL(18,3) NULL,
 opened_at DATETIME(3) NULL, resolved_at DATETIME(3) NULL,
 PRIMARY KEY(tenant_id,lot_id,alert_type),
 KEY idx_alert_dept(tenant_id,dept_id,active)
) ENGINE=InnoDB;
