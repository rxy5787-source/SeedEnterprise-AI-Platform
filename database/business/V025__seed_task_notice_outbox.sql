-- Durable task notification queue; no changes to existing business records.
CREATE TABLE seed_task_notice_outbox (
  tenant_id BIGINT NOT NULL,
  task_id BIGINT NOT NULL,
  task_version INT NOT NULL,
  status VARCHAR(16) NOT NULL DEFAULT 'PENDING',
  attempts INT NOT NULL DEFAULT 0,
  next_attempt_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  sent_at DATETIME(3) NULL,
  PRIMARY KEY (tenant_id, task_id, task_version),
  KEY idx_notice_due (status, next_attempt_at)
) ENGINE=InnoDB;
