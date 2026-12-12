# 种业企业 AI 知识与业务赋能平台

面向种业企业的本地化 AI 应用原型，将知识资产管理、跨部门业务协同与 AI 辅助填报结合，探索从知识检索到业务执行、反馈和评估的闭环。

**当前版本：B11 交付准备与 B10 回归验收阶段。默认分支 `main` 是唯一推荐运行入口。** 本项目使用合成业务数据，真实企业流程尚未核实，不是已验收的生产系统。

## 产品功能

| 模块 | 当前源码覆盖 |
| --- | --- |
| 企业工作台 | 角色导航、任务领取、办理、调度 |
| 知识资产与智能问答 | 文档上传、索引、本地 RAG、原文引用、无依据拒答 |
| 生产管理 | 品种、基地、生产计划、独立审批、收获及田间记录 |
| 加工管理 | 加工批次、来源关联、数量守恒 |
| 质量管理 | 标准版本、检测报告、审核、异常处置及复检 |
| 仓储与追溯 | 分次入库、库存余额、流水、批次追溯及可配置库存阈值预警 |
| 消息中心 | 头像未读红点、个人消息、业务待办、审批结果、库存异常通知及授权任务跳转 |
| 业务智能助手 | 自然语言及文档辅助生成可编辑草稿、任务导航 |
| AI 能力与效果评估 | 技能注册、执行记录、草稿快照、人工反馈及业务结果关联；当前统计范围有限 |
| 系统管理 | 复用芋道用户、部门、角色、租户及权限 |

以上为源码覆盖范围，不代表全部功能已经通过运行验收。

## 核心业务与 AI 设计

生产计划 → 独立审核 → 收获登记 → 加工 → 质检 → 质量审核 → 入库 → 批次追溯。

AI 辅助覆盖生产计划、田间记录、加工、质检和入库五类草稿。通过技能注册、有限路由、结构化字段校验、授权业务引用、人工确认及反馈记录，将 AI 输出接入既有业务接口。AI 不直接审批、放行或写入正式业务数据；模型生成内容需要人工核实。部门流转须有授权规则和具备对应权限的员工。

### 消息与业务协同

任务创建及分配、审批结果和库存异常通过业务通知关联具体任务或业务记录。任务通知与审批通知使用持久化待投递记录，库存异常按周期去重；点击任务入口重新核实状态及权限。消息已读与任务完成相互独立。头像和可见个人消息页面采用约 30 秒轮询，不承诺即时推送。库存阈值由授权仓储管理人员配置，预警不直接修改库存。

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

4. 可选：在角色、总部部门及迁移准备完成后，停止应用、备份数据库并执行演示准备。该命令交互创建缺失部门和员工、检查角色及准备合成数据；已有账号异常需人工修复。可使用 `scripts/check_seed_demo_roles.py --tenant 1` 检查角色；部门、员工和演示数据初始化脚本默认预览，写入需明确确认备份。修复已有员工的脚本需指定账号并确认，不自动移动历史任务。

```sh
python scripts/start_seed_platform.py --prepare-demo
```

5. 统一检查和启动：

```sh
python scripts/start_seed_platform.py --check
python scripts/start_seed_platform.py
```

本地启动、前端开发服务及 Vite 预览均固定使用前端端口 45173。端口冲突时启动报错，先核对占用进程并关闭重复的项目实例。登录和退出使用同一站点内的路由，公开注册已关闭。

打开 [企业工作台](http://127.0.0.1:45173/index)。地址仅在运行项目的电脑上可用。使用初始化时设置的管理员账号和密码登录。单企业部署会自动识别企业，部门流转规则由授权调度员配置。日志位于 runtime/launcher-*.log，Ctrl+C 停止本次启动的应用。启动器不自动安装依赖、下载模型或迁移数据库。需要本地文件存储时，审核后执行 `python scripts/start_backend.py --configure-storage-only`。

## 已有环境更新

先备份本地修改及数据库，停止应用；确认工作区干净后执行 `git switch main` 和 `git pull --ff-only origin main`。重新构建后端并按锁文件更新前端依赖。先运行 `python scripts/start_seed_platform.py --check`，再启动应用。已有业务数据不要重新 bootstrap；如迁移检查不通过，先审阅迁移计划，不自动执行写入。

## HR 本地演示

已有演示环境：先关闭旧应用并备份本地代码和数据库，双击 `update-and-start-hr-demo.bat` 安全更新 main 后启动。首次获取该文件仍需手动拉取一次。只启动不更新时使用 `start-hr-demo.bat`。更新器拒绝非 main 分支、未提交修改及非快进更新；不会自动重置已有数据库。HR 启动器仅对符合演示环境校验的独立 `seed_hr_demo` 数据库检查迁移；存在待迁移版本时先生成非空备份，再执行增量迁移并核验版本，失败则停止启动。普通开发环境仍需人工审核迁移。基础环境诊断可执行 `python scripts/start_hr_demo.py --check`（先加载本地环境配置）；仅检查基础工具及端口，不代表完整服务可用。Windows 新入口尚待实机验证。

产品架构与技术说明见 [B11 交付说明](docs/business/B11-product-delivery.md)。

Windows 上启动本机 MySQL（43306）、Redis（46379）和两个 Ollama 实例（11434、48134）后，双击 `start-hr-demo.bat`。首次运行使用仓库内初始化脚本创建独立的 `seed_hr_demo`，生成模拟业务和共享知识库，并自动启动 Vue、Java 和 Python。需要 JDK 17、Maven、Python 3、Node.js、Corepack 和 MySQL 客户端工具。模型和工具准备见上文。MySQL 的本地凭据通过 `SEED_MYSQL_USER`、`SEED_MYSQL_PASSWORD` 提供。

Windows 首次克隆建议选较短的目录，并在克隆时启用仓库级长路径选项：

```cmd
git clone -c core.longpaths=true https://github.com/rxy5787-source/SeedEnterprise-AI-Platform.git SeedHR
```

打开 [员工登录页](http://127.0.0.1:45173/login)，点击「HR 体验入口」，也可直接打开 [HR 演示体验](http://127.0.0.1:45173/login?entry=hr-demo)。选择体验岗位后，输入本机演示密码 **`SeedDemo!2026`**。入口仅在本机 HR 演示环境可见。

| 演示账号 | 岗位与体验入口 |
|---|---|
| `b0demo` | HR 只读浏览，查看生产、加工、库存和授权范围内的追溯 |
| `b0qard` | 研发育种，查询、创建和启用模拟品种 |
| `b0qaprod` / `b0qaprodrev` | 生产与生产审核，分别创建、提交计划和独立审批 |
| `b0qaprocess` | 加工，登记投入、产出、损耗和包装 |
| `b0qaquality` / `b0qaqualityrev` | 质检与质量复核，分别操作检验、异常处置和独立放行或复检 |
| `b0qawh` / `b0qawhmgr` | 入库与仓储管理，查看放行、入库单和库存 |
| `b0qadispatch` | 业务调度，查看和分配本部门待办 |
| `hrknowledge` | 知识管理员，查看共享模拟作业资料及索引 |

演示环境独立使用 Redis DB 11 和 `runtime/hr-demo-rag.sqlite`。已有开发实例占用应用端口时，先停止旧应用。演示账号不得用于对外服务。用例、岗位操作和验收范围见 [HR 体验指南](docs/business/HR-demo.md)。

企业平台关闭公开注册，旧版 `system.user.register-enabled` 配置不再生效。管理员在系统管理的用户页面创建员工账号，选择授权范围内的部门、岗位和角色。账号初始密码及管理员重置密码须在首次登录时更换。

企业员工在 `/login` 输入账号和密码，默认企业由 `VITE_SEED_DEFAULT_TENANT` 配置，种业平台默认值为「种业企业」。在前端构建或启动前将该变量设置为实际企业名，多租户部署可设为空值以显示租户输入框。后端按账号所属租户、部门及角色检查权限。已有普通账号可以继续登录，业务岗位权限由授权管理员分配。已初始化的本机实例可用 `SEED_CAPTCHA_ENABLED=true` 同步开启前端和 Java 的滑块验证码。详细结果见 [认证与权限验收](docs/business/auth-acceptance.md)。

本机 HR 演示使用独立的 `seed_hr_demo` 数据库。旧开发库 `seed_b0_dev` 的账号只在原数据库中可用。员工登录页更换用户名时会清除当前密码，请使用对应账号的凭据。


### 历史账号排查与管理员恢复

仅在本机操作，保持前端 45173、后端 48180 和原数据库不变。先安装工具依赖（建议使用现有 Python 虚拟环境）：

```sh
python -m pip install pymysql bcrypt
python scripts/diagnose_hr_accounts.py --port 43306 --db-user YOUR_MYSQL_USER --database seed_hr_demo
python scripts/recover_hr_admin.py --port 43306 --db-user YOUR_MYSQL_USER
python -m unittest discover -s scripts -p test_recover_hr_admin.py
```

将用户名及 MySQL 端口替换为实际配置。诊断与恢复预览不写入数据库。只有确认管理员确需恢复、完成数据库备份并停止后端后，才可在恢复命令末尾加 `--apply`。交互输入新临时密码，首次登录须改密。工具不撤销已有会话，须另行撤销后再开放共享访问。不要重新初始化数据库，也不要自动复制旧库账号。上述新增工具尚未实机验收。

## 验收与限制

- 历史 D0 本地知识库上传、索引、引用问答及部分权限测试有实际记录。
- 隔离 CI 基线 `8208fab` 已确认 V001–V029 迁移、真实 MySQL V023→V029 增量升级及探针记录保留、数据库结构与租户隔离、Python、Windows/Linux 启动安全及 Java 业务规则检查通过；完整前端类型检查与 Java 后端打包在最近一次查询时仍运行中。
- 人工浏览器测试已到生产计划审批和收获任务办理；收获提交及后续全链路仍待验收。
- 最新 main 的完整构建、角色初始化、Windows 启动、真实模型及多账号端到端回归尚未确认。
- 演示数据及质检阈值均为合成样本，不作为实际种业质量标准。

本机已验证一次生产计划审批通知投递、头像未读徽标及标记已读。其余消息场景见 [消息中心验收清单](docs/business/message-center-acceptance.md)。

详见 [项目目标](GOAL.md)、[开发与验证记录](PROGRESS.md)、[B10 验收清单](docs/business/B10-acceptance.md)。


### 种业组织架构补充（2026-12-12）
V030 在租户 1 存在唯一启用的种业企业总部时增量补充 8 个部门及 14 个岗位；按现有名称或编码去重，不修改员工、密码、已有部门、角色授权及历史任务归属。岗位管理恢复到种业系统菜单白名单，仍受后端权限控制。已有 HR 演示库通过原启动器的备份及迁移流程升级，保持端口不变。若总部不匹配或已有同名停用记录，需管理员人工核查，不自动覆盖。尚未完成本地 MySQL 迁移及浏览器验收；新增员工表单自动填充问题仍待处理。
