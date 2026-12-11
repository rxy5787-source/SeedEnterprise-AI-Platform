-- Preserve existing templates and messages.
INSERT INTO system_notify_template
(name, code, type, nickname, content, params, status, remark, creator, updater)
SELECT '业务待办提醒', 'seed_task_notice', 1, '业务待办',
       '您有一项新的业务待办，请点击立即处理查看当前任务。',
       '["taskId","scope","eventKey"]', 0, '种业业务任务通知', 'system', 'system'
WHERE NOT EXISTS (
    SELECT 1 FROM system_notify_template WHERE code='seed_task_notice' AND deleted=0
);
