# B9 数据库迁移操作说明

状态：开发初版，未执行正式验收。

## 新环境
先按 README 初始化空的芋道基础库，再停止业务服务，备份数据库。
沿用 SEED_MYSQL_HOST、PORT、USER、PASSWORD、DATABASE、BIN 对应的完整环境变量名（例如 SEED_MYSQL_DATABASE）。
从仓库根目录执行：

```sh
python scripts/migrate_seed_business.py
python scripts/migrate_seed_business.py --apply
```

第一条只读检查；第二条要求输入数据库名称确认。迁移清单包含 V001 至 V023，排除已退役的 V002__seed_workflow_support.sql。
manual/seed_role_init.sql 不属于自动迁移，需明确目标租户并独立审核执行，不自动分配员工角色。

## 已有环境
如果已有 seed_ 业务表但没有迁移台账，程序拒绝执行。不得通过删除表或伪造 APPLIED 记录绕过。
应先备份，在隔离副本中逐版本核对实际表、列、索引、外键及数据约束，再制定人工基线登记方案。当前不提供自动基线。

## 失败处理
MySQL DDL 隐式提交，不能保证整批回滚。APPLYING 表示可能部分执行，不能直接重跑。
停止服务，检查错误和实际结构，优先恢复备份；人工修复后才可经审核更新台账。
不得修改已登记的 SQL 文件；后续变更应新增迁移版本。

## B10 待验证
空库完整迁移、重复执行、历史 checksum 变化、失败恢复、并发锁、已有库保护、角色初始化及业务端到端。
本说明不代表上述验收已通过。

统一启动使用 `python scripts/migrate_seed_business.py --require-current`，仅检查台账与文件校验值，不证明实际表结构完整。V023须配置部门流转规则。
