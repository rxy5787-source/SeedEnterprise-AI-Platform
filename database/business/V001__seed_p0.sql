-- B4 P0 candidate migration; MySQL >= 8.0.16. Empty seed namespace only.
-- Do not run against production. DDL auto-commits; backup and disposable schema validation required.

CREATE TABLE `seed_variety` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  `crop` VARCHAR(64) NOT NULL,
  `parent_source` TEXT NULL,
  `registration_no` VARCHAR(128) NULL,
  `status` VARCHAR(32) NOT NULL,
  `owner_id` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_site` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  `address` VARCHAR(255) NOT NULL,
  `area` DECIMAL(18,6) NULL,
  `area_unit` VARCHAR(16) NULL,
  `status` VARCHAR(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_production_plan` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `plan_no` VARCHAR(64) NOT NULL,
  `variety_id` BIGINT NOT NULL,
  `site_id` BIGINT NOT NULL,
  `planned_qty` DECIMAL(18,3) NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `owner_id` BIGINT NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE NOT NULL,
  `status` VARCHAR(32) NOT NULL,
  `revision` INT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`plan_no`),
  CHECK (planned_qty > 0),
  CHECK (end_date >= start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_production_batch` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_no` VARCHAR(64) NOT NULL,
  `plan_id` BIGINT NOT NULL,
  `harvest_qty` DECIMAL(18,3) NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `harvest_date` DATE NOT NULL,
  `status` VARCHAR(32) NOT NULL,
  `owner_id` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`batch_no`),
  CHECK (harvest_qty > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_field_record` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `batch_id` BIGINT NOT NULL,
  `record_type` VARCHAR(32) NOT NULL,
  `occurred_at` DATETIME NOT NULL,
  `description` TEXT NOT NULL,
  `attachment_id` BIGINT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_processing_batch` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_no` VARCHAR(64) NOT NULL,
  `variety_id` BIGINT NOT NULL,
  `input_qty` DECIMAL(18,3) NOT NULL,
  `output_qty` DECIMAL(18,3) NOT NULL,
  `loss_qty` DECIMAL(18,3) NOT NULL,
  `loss_reason` TEXT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `package_spec` VARCHAR(128) NULL,
  `processed_at` DATETIME NULL,
  `status` VARCHAR(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`batch_no`),
  CHECK (input_qty > 0 AND output_qty >= 0 AND loss_qty >= 0 AND input_qty = output_qty + loss_qty),
  CHECK (loss_qty = 0 OR (loss_reason IS NOT NULL AND CHAR_LENGTH(TRIM(loss_reason)) > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_batch_relation` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `production_batch_id` BIGINT NOT NULL,
  `processing_batch_id` BIGINT NOT NULL,
  `input_qty` DECIMAL(18,3) NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`production_batch_id`,`processing_batch_id`),
  CHECK (input_qty > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_quality_standard` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  `crop` VARCHAR(64) NOT NULL,
  `revision` INT NOT NULL,
  `source_ref` VARCHAR(255) NOT NULL,
  `effective_date` DATE NOT NULL,
  `expiry_date` DATE NULL,
  `status` VARCHAR(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`code`,`revision`),
  CHECK (expiry_date IS NULL OR expiry_date >= effective_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_quality_standard_item` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `standard_id` BIGINT NOT NULL,
  `metric_code` VARCHAR(64) NOT NULL,
  `metric_name` VARCHAR(128) NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `min_value` DECIMAL(18,6) NULL,
  `max_value` DECIMAL(18,6) NULL,
  `required` BIT(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`standard_id`,`metric_code`),
  CHECK (min_value IS NULL OR max_value IS NULL OR min_value <= max_value)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_quality_report` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `report_no` VARCHAR(64) NOT NULL,
  `batch_id` BIGINT NOT NULL,
  `standard_id` BIGINT NOT NULL,
  `revision` INT NOT NULL,
  `previous_report_id` BIGINT NULL,
  `sample_no` VARCHAR(64) NOT NULL,
  `tested_at` DATETIME NOT NULL,
  `tester_id` BIGINT NOT NULL,
  `status` VARCHAR(32) NOT NULL,
  `rule_result` VARCHAR(32) NOT NULL,
  `attachment_id` BIGINT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`report_no`,`revision`),
  UNIQUE KEY `uk_biz_1` (`tenant_id`,`batch_id`,`revision`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_quality_item` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `report_id` BIGINT NOT NULL,
  `standard_item_id` BIGINT NOT NULL,
  `measured_value` DECIMAL(18,6) NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `rule_result` VARCHAR(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`report_id`,`standard_item_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_quality_exception` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_id` BIGINT NOT NULL,
  `report_id` BIGINT NOT NULL,
  `reason` TEXT NOT NULL,
  `disposition` TEXT NULL,
  `status` VARCHAR(32) NOT NULL,
  `owner_id` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_quality_release` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `batch_id` BIGINT NOT NULL,
  `report_id` BIGINT NOT NULL,
  `released_qty` DECIMAL(18,3) NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `reviewer_id` BIGINT NOT NULL,
  `released_at` DATETIME NOT NULL,
  `status` VARCHAR(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`report_id`),
  CHECK (released_qty > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_warehouse` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `code` VARCHAR(64) NOT NULL,
  `name` VARCHAR(128) NOT NULL,
  `address` VARCHAR(255) NULL,
  `status` VARCHAR(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_receipt` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `receipt_no` VARCHAR(64) NOT NULL,
  `release_id` BIGINT NOT NULL,
  `warehouse_id` BIGINT NOT NULL,
  `qty` DECIMAL(18,3) NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `received_at` DATETIME NOT NULL,
  `operator_id` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`receipt_no`),
  CHECK (qty > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_inventory_lot` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `warehouse_id` BIGINT NOT NULL,
  `processing_batch_id` BIGINT NOT NULL,
  `unit` VARCHAR(16) NOT NULL,
  `on_hand` DECIMAL(18,3) NOT NULL,
  `reserved` DECIMAL(18,3) NOT NULL,
  `status` VARCHAR(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`warehouse_id`,`processing_batch_id`,`unit`),
  CHECK (on_hand >= 0 AND reserved >= 0 AND reserved <= on_hand)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_stock_transaction` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `lot_id` BIGINT NOT NULL,
  `source_type` VARCHAR(32) NOT NULL,
  `source_id` BIGINT NOT NULL,
  `delta_qty` DECIMAL(18,3) NOT NULL,
  `balance_after` DECIMAL(18,3) NOT NULL,
  `occurred_at` DATETIME NOT NULL,
  `operator_id` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`source_type`,`source_id`,`lot_id`),
  CHECK (delta_qty <> 0 AND balance_after >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_task` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `version` INT NOT NULL DEFAULT 0,
  `updater` VARCHAR(64) NULL,
  `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `biz_type` VARCHAR(32) NOT NULL,
  `biz_id` BIGINT NOT NULL,
  `action` VARCHAR(32) NOT NULL,
  `candidate_role` VARCHAR(64) NOT NULL,
  `candidate_dept_id` BIGINT NULL,
  `assignee_id` BIGINT NULL,
  `status` VARCHAR(32) NOT NULL,
  `source_event_id` BIGINT NOT NULL,
  `claimed_at` DATETIME NULL,
  `completed_at` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`source_event_id`,`action`,`biz_type`,`biz_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_state_history` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `biz_type` VARCHAR(32) NOT NULL,
  `biz_id` BIGINT NOT NULL,
  `action` VARCHAR(32) NOT NULL,
  `from_status` VARCHAR(32) NULL,
  `to_status` VARCHAR(32) NOT NULL,
  `actor_id` BIGINT NOT NULL,
  `reason` TEXT NULL,
  `occurred_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_approval` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `biz_type` VARCHAR(32) NOT NULL,
  `biz_id` BIGINT NOT NULL,
  `submission_revision` INT NOT NULL,
  `submitter_id` BIGINT NOT NULL,
  `reviewer_id` BIGINT NOT NULL,
  `decision` VARCHAR(32) NOT NULL,
  `reason` TEXT NULL,
  `reviewed_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`biz_type`,`biz_id`,`submission_revision`),
  CHECK (submitter_id <> reviewer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `seed_idempotency` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `tenant_id` BIGINT NOT NULL,
  `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `dept_id` BIGINT NOT NULL,
  `creator` VARCHAR(64) NOT NULL,
  `action` VARCHAR(32) NOT NULL,
  `request_key` VARCHAR(128) NOT NULL,
  `request_hash` VARCHAR(64) NOT NULL,
  `actor_id` BIGINT NOT NULL,
  `result_ref` VARCHAR(255) NOT NULL,
  `created_at` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_tenant_id` (`tenant_id`,`id`),
  KEY `idx_dept` (`tenant_id`,`dept_id`),
  UNIQUE KEY `uk_biz_0` (`tenant_id`,`action`,`request_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

ALTER TABLE `seed_production_plan` ADD FOREIGN KEY (`tenant_id`,`variety_id`) REFERENCES `seed_variety` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_production_plan` ADD FOREIGN KEY (`tenant_id`,`site_id`) REFERENCES `seed_site` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_production_batch` ADD FOREIGN KEY (`tenant_id`,`plan_id`) REFERENCES `seed_production_plan` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_field_record` ADD FOREIGN KEY (`tenant_id`,`batch_id`) REFERENCES `seed_production_batch` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_processing_batch` ADD FOREIGN KEY (`tenant_id`,`variety_id`) REFERENCES `seed_variety` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_batch_relation` ADD FOREIGN KEY (`tenant_id`,`production_batch_id`) REFERENCES `seed_production_batch` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_batch_relation` ADD FOREIGN KEY (`tenant_id`,`processing_batch_id`) REFERENCES `seed_processing_batch` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_standard_item` ADD FOREIGN KEY (`tenant_id`,`standard_id`) REFERENCES `seed_quality_standard` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_report` ADD FOREIGN KEY (`tenant_id`,`batch_id`) REFERENCES `seed_processing_batch` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_report` ADD FOREIGN KEY (`tenant_id`,`standard_id`) REFERENCES `seed_quality_standard` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_report` ADD FOREIGN KEY (`tenant_id`,`previous_report_id`) REFERENCES `seed_quality_report` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_item` ADD FOREIGN KEY (`tenant_id`,`report_id`) REFERENCES `seed_quality_report` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_item` ADD FOREIGN KEY (`tenant_id`,`standard_item_id`) REFERENCES `seed_quality_standard_item` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_exception` ADD FOREIGN KEY (`tenant_id`,`batch_id`) REFERENCES `seed_processing_batch` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_exception` ADD FOREIGN KEY (`tenant_id`,`report_id`) REFERENCES `seed_quality_report` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_release` ADD FOREIGN KEY (`tenant_id`,`batch_id`) REFERENCES `seed_processing_batch` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_quality_release` ADD FOREIGN KEY (`tenant_id`,`report_id`) REFERENCES `seed_quality_report` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_receipt` ADD FOREIGN KEY (`tenant_id`,`release_id`) REFERENCES `seed_quality_release` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_receipt` ADD FOREIGN KEY (`tenant_id`,`warehouse_id`) REFERENCES `seed_warehouse` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_inventory_lot` ADD FOREIGN KEY (`tenant_id`,`warehouse_id`) REFERENCES `seed_warehouse` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_inventory_lot` ADD FOREIGN KEY (`tenant_id`,`processing_batch_id`) REFERENCES `seed_processing_batch` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_stock_transaction` ADD FOREIGN KEY (`tenant_id`,`lot_id`) REFERENCES `seed_inventory_lot` (`tenant_id`,`id`) ON DELETE RESTRICT;
ALTER TABLE `seed_task` ADD FOREIGN KEY (`tenant_id`,`source_event_id`) REFERENCES `seed_state_history` (`tenant_id`,`id`) ON DELETE RESTRICT;
