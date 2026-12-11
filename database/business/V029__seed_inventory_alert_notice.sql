CREATE TABLE seed_inventory_alert_delivery (
 tenant_id BIGINT NOT NULL, lot_id BIGINT NOT NULL, alert_type VARCHAR(32) NOT NULL,
 episode BIGINT NOT NULL, recipient_id BIGINT NOT NULL,
 sent_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
 PRIMARY KEY(tenant_id,lot_id,alert_type,episode,recipient_id)
) ENGINE=InnoDB;
INSERT INTO system_notify_template (name,code,type,nickname,content,params,status,remark,creator,updater)
SELECT '库存预警','seed_inventory_alert',1,'库存预警','库存异常提醒','["lotId","alertType","episode"]',0,'库存异常周期提醒','system','system'
WHERE NOT EXISTS (SELECT 1 FROM system_notify_template WHERE code='seed_inventory_alert' AND deleted=0);
