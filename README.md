# 种业企业 AI 知识与业务赋能平台

面向种业企业的本地化 AI 应用原型，将知识资产管理、跨部门业务协同与 AI 辅助填报结合，探索从知识检索到业务执行、反馈和评估的闭环。

**当前版本：B10 集成验收阶段。默认分支 `main` 是唯一推荐运行入口。** 本项目使用合成业务数据，真实企业流程尚未核实，不是已验收的生产系统。

## 产品功能

| 模块 | 当前源码覆盖 |
| --- | --- |
| 企业工作台 | 角色导航、任务领取、办理、调度 |
| 知识资产与智能问答 | 文档上传、索引、本地 RAG、原文引用、无依据拒答 |
| 生产管理 | 品种、基地、生产计划、独立审批、收获及田间记录 |
| 加工管理 | 加工批次、来源关联、数量守恒 |
| 质量管理 | 标准版本、检测报告、审核、异常处置及复检 |
| 仓储与追溯 | 分次入库、库存余额、流水及批次追溯 |
| 业务智能助手 | 自然语言及文档辅助生成可编辑草稿、任务导航 |
| AI 能力与效果评估 | 技能注册、执行记录、草稿快照、人工反馈及业务结果关联；当前统计范围有限 |
| 系统管理 | 复用芋道用户、部门、角色、租户及权限 |

以上为源码覆盖范围，不代表全部功能已经通过运行验收。

## 核心业务与 AI 设计

生产计划 → 独立审核 → 收获登记 → 加工 → 质检 → 质量审核 → 入库 → 批次追溯。

AI 辅助覆盖生产计划、田间记录、加工、质检和入库五类草稿。通过技能注册、有限路由、结构化字段校验、授权业务引用、人工确认及反馈记录，将 AI 输出接入既有业务接口。AI 不直接审批、放行或写入正式业务数据；模型生成内容需要人工核实。部门流转须有授权规则和具备对应权限的员工。

## 技术架构

- 前端：Vue 3 / Element Plus / Vite。
- 后端：JDK 17 / Spring Boot / 芋道框架 / MySQL / Redis。
- AI 服务：Python / SQLite / Ollama / Qwen，本地聊天及向量模型。
- 业务可靠性设计：租户及部门隔离、角色权限、状态机、幂等、版本控制、事务与审计。
- 不依赖付费模型 API；不分发真实业务数据、账号密码或模型权重。

## 本地运行（首次部署）

从仓库根目录执行。已有环境无需重新初始化数据库。

环境要求：JDK 17、Maven、Python 3.10+、MySQL 8、Redis、Ollama、Node.js 22.22.1–22.x 或 24.11+、pnpm 10.28.0。

1. 克隆并构建：

```sh
git clone https://github.com/rxy5787-source/SeedEnterprise-AI-Platform.git
cd SeedEnterprise-AI-Platform
mvn -f backend/pom.xml -pl yudao-server -am -Dmaven.test.skip=true package
cd frontend
corepack pnpm install --frozen-lockfile
cd ..
```

2. 启动 MySQL 和 Redis，创建空库 seed_d0，配置本地环境变量 SEED_MYSQL_HOST、SEED_MYSQL_PORT、SEED_MYSQL_USER、SEED_MYSQL_PASSWORD、SEED_MYSQL_DATABASE，必要时设置 SEED_MYSQL_BIN、SEED_REDIS_PORT、SEED_REDIS_DATABASE、SEED_REDIS_PASSWORD。普通启动默认 MySQL 3306、Redis 6379；演示初始化工具限定 MySQL 127.0.0.1:43306、seed_d0、租户 1，须显式设置端口。

```sh
python scripts/bootstrap_db.py
python scripts/migrate_seed_business.py
python scripts/migrate_seed_business.py --apply
```

仅空库执行 bootstrap；迁移前备份并停止应用。角色初始化需按 [迁移说明](docs/business/B9-database-migration.md) 审核执行 [角色 SQL](database/business/manual/seed_role_init.sql)，不可直接覆盖已有角色。

3. 启动两个 Ollama 实例，分别准备模型。PowerShell 示例：

```powershell
# 默认 Ollama 实例已启动
ollama pull qwen3:1.7b
# 独立向量服务终端
$env:OLLAMA_HOST='127.0.0.1:48134'
$env:OLLAMA_MODELS=Join-Path (Get-Location) 'runtime/embedding-models'
$env:OLLAMA_NO_CLOUD='1'
ollama serve
# 另一个终端
$env:OLLAMA_HOST='127.0.0.1:48134'
ollama pull qwen3-embedding:0.6b
```

4. 可选：在角色、总部部门及迁移准备完成后，停止应用、备份数据库并执行演示准备。该命令交互创建缺失部门和员工、检查角色及准备合成数据；已有账号异常需人工修复。

```sh
python scripts/start_seed_platform.py --prepare-demo
```

5. 统一检查和启动：

```sh
python scripts/start_seed_platform.py --check
python scripts/start_seed_platform.py
```

打开 [企业工作台](http://127.0.0.1:45173/index)。地址仅在运行项目的电脑上可用。使用初始化时设置的管理员密码和实际租户名称登录；由授权调度员配置部门流转规则。日志位于 runtime/launcher-*.log，Ctrl+C 停止本次启动的应用。启动器不自动安装依赖、下载模型或迁移数据库。需要本地文件存储时，审核后执行 `python scripts/start_backend.py --configure-storage-only`。

## 验收与限制

- 历史 D0 本地知识库上传、索引、引用问答及部分权限测试有实际记录。
- 历史 B10 隔离 CI 已记录 V001–V023 完整迁移、重复执行及 checksum 拒绝通过；不代表最新 main 已通过。
- 人工浏览器测试已到生产计划审批和收获任务办理；收获提交及后续全链路仍待验收。
- 最新 main 的完整构建、角色初始化、Windows 启动、真实模型及多账号端到端回归尚未确认。
- 演示数据及质检阈值均为合成样本，不作为实际种业质量标准。

详见 [项目目标](GOAL.md)、[开发与验证记录](PROGRESS.md)、[B10 验收清单](docs/business/B10-acceptance.md)。

## 来源与许可

保留两套上游源码的 MIT 许可证和版权声明：

- [芋道后端 LICENSE](backend/LICENSE)，上游 `YunaiV/ruoyi-vue-pro` 的 `master-jdk17`，提交 `24ea3bfd04c6af6d2dc645104eadfb5e5907609c`。
- [芋道前端 LICENSE](frontend/LICENSE)，上游 `yudaocode/yudao-ui-admin-vue3` 的 `master`，提交 `09932226b1a2350dabbbad4b2e9ea52855a1d86d`。

依赖和第三方组件维持各自许可证。原生 AI 模块源码用于评估，受限初始化附件未纳入仓库。
