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

第一条只读检查；第二条要求输入数据库名称确认。迁移清单包含 V001 至 V024，排除已退役的 V002__seed_workflow_support.sql。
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

## Windows 已有环境更新（V024）
先关闭应用启动器（Ctrl+C），保留 MySQL、Redis、Ollama。确认当前 Git 分支及工作区无未保存修改；使用原本的本地数据库环境配置，不将密码写入仓库。
在仓库根目录执行 PowerShell 命令，逐步检查退出状态：

```powershell
git status --short
git branch --show-current
git pull --ff-only origin feature/b0-business-foundation
python scripts/migrate_seed_business.py
````
仅当当前分支正确、工作区安全、目标数据库确认且已完成可恢复备份，才执行：

```powershell
python scripts/migrate_seed_business.py --apply
python scripts/migrate_seed_business.py --require-current
mvn -f backend/pom.xml -pl yudao-server -am -Dmaven.test.skip=true package
Push-Location frontend
corepack pnpm install --frozen-lockfile
Pop-Location
python scripts/start_seed_platform.py
```
每条命令失败即停止，不继续启动；已有库不得执行 bootstrap_db.py。启动器检查四个外部依赖端口及迁移台账，不负责自动备份或迁移。浏览器访问 http://127.0.0.1:45173/index，使用已有账号密码。V024 不自动建立历史部门岗位关联；管理员进入部门管理补齐演示组织或人工配置岗位，再创建人员及分配角色。离线组织脚本仅补部门和岗位，不建立关联。
以上命令依据仓库源码整理，未在用户 Windows 机器执行。隔离 CI 的 V001–V024 迁移及重复执行已通过，不等于已有本地库已迁移。
