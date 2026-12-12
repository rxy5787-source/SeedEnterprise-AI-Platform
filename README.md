# 种业企业AI知识与业务赋能平台

面向种业研发、质量和经营团队的本地知识管理与问答工作台。员工查看和询问本人可访问的知识库，知识管理员上传和索引资料，技术管理员使用芋道系统管理。部门负责人和 AI 产品经理可查看对应的规划入口。

## 功能和进度

| 模块 | 当前状态 |
| --- | --- |
| 企业工作台 | 已实现产品入口与导航 |
| 知识资产中心 | 已实现知识库创建、UTF-8 TXT/Markdown 上传和索引 |
| AI智能问答 | 已实现本地 Qwen 问答、拒答和片段级原文引用 |
| 业务智能助手 | 待建设 |
| AI能力中心 | 待建设 |
| 效果评估中心 | 待建设 |
| 系统管理 | 复用芋道登录、用户、部门、角色、菜单和审计日志 |

本次提交保存当前 D0 可运行基线。知识库仍按租户和所有者隔离，部门共享、原生 AI 联调和 D1 界面重构留待后续。详见 [GOAL.md](GOAL.md)、[PROGRESS.md](PROGRESS.md)、[产品信息架构](产品信息架构.md)、[功能取舍清单](功能取舍清单.md)和 [D0 验收记录](D0验收.md)。

## 架构

- `frontend/` 为 Vue 3、Element Plus 和 Vite，开发代理转发本地 RAG 请求。
- `backend/` 为芋道 JDK 17 Spring Boot 单体。D0 运行系统管理与基础设施，使用 MySQL 和 Redis。
- `d0-rag/` 为标准库 Python 服务，使用芋道令牌验证用户和租户，以 SQLite 保存独立知识库和索引。Ollama 运行 Qwen 聊天模型和向量模型。
- `database/` 含脱敏 MySQL 种子和 SQLite 结构。后端的基础结构、Quartz 建表脚本和上游迁移位于 `backend/sql/`。非 MySQL 方言以结构参考为主，D0 启动仅验证 MySQL。
- `fixtures/` 为明确标注的合成测试文本及上传失败样本。

## B9 统一启动（开发初版，未验收）

先完成下方基础环境准备、后端打包、前端依赖安装及 Ollama 模型下载。
业务数据库按 [迁移说明](docs/business/B9-database-migration.md) 单独处理。
如需本地文件存储，明确确认后执行 `python scripts/start_backend.py --configure-storage-only`；统一启动不会修改存储配置。

从仓库根目录执行：

```sh
python scripts/start_seed_platform.py
```

MySQL、Redis、两个 Ollama 实例须事先启动。应用端口固定为 48180、48181、48182、45173。
内部通信令牌由启动器生成或读取 SEED_AI_INTERNAL_TOKEN，不写入仓库。
各服务输出位于 runtime/launcher-*.log；Ctrl+C 关闭本次启动的应用进程。
端口监听不等于功能可用，B10 仍需验证登录、数据库迁移、模型、业务流程及 Windows 进程清理。
启动器不会自动迁移数据库、安装依赖或下载模型。

以下为原 D0 基础环境准备说明，模块状态表仅反映历史基线，不代表 B9 最新功能。

## 本地启动

需要 JDK 17、Maven、Python 3.10+、MySQL 8、Redis、Ollama，以及 Node.js 22.22.1 至 22.x 或 24.11+。前端使用项目锁定的 pnpm 10.28.0。以下命令从仓库根目录开始，每个长期运行进程用单独终端启动。

1. 打包后端。

   ```sh
   mvn -f backend/pom.xml -pl yudao-server -am -Dmaven.test.skip=true package
   ```

2. 启动本机 MySQL 和 Redis，在 MySQL 创建一个空库 `seed_d0`，为本地账号授权该库。按需在本地提供 `SEED_MYSQL_HOST`、`SEED_MYSQL_PORT`、`SEED_MYSQL_USER`、`SEED_MYSQL_PASSWORD`、`SEED_MYSQL_DATABASE`、`SEED_MYSQL_BIN` 和 `SEED_REDIS_PORT`、`SEED_REDIS_DATABASE`、`SEED_REDIS_PASSWORD`。默认连接 MySQL `127.0.0.1:3306` 与 Redis `127.0.0.1:6379`。初始化脚本拒绝覆盖非空数据库，并交互读取本地管理员密码。

   ```sh
   python scripts/bootstrap_db.py
   python scripts/start_backend.py
   ```

3. 在本机 Ollama 的默认端口 11434 准备 `qwen3:1.7b`。另起一个 Ollama 实例，把 `OLLAMA_HOST` 设为 `127.0.0.1:48134`，在该实例准备 `qwen3-embedding:0.6b`。建议为实例设置本地专用 `OLLAMA_MODELS` 目录并开启 `OLLAMA_NO_CLOUD=1`。示例 PowerShell 命令：

   ```powershell
   # 默认 Ollama 已运行时执行
   ollama pull qwen3:1.7b
   # 向量终端
   $env:OLLAMA_HOST='127.0.0.1:48134'
   $env:OLLAMA_MODELS=Join-Path (Get-Location) 'runtime/embedding-models'
   $env:OLLAMA_NO_CLOUD='1'
   ollama serve
   # 另一终端指向向量实例后执行下载
   $env:OLLAMA_HOST='127.0.0.1:48134'
   ollama pull qwen3-embedding:0.6b
   ```

4. 启动 RAG 和前端。

   ```sh
   python d0-rag/server.py
   ```

   ```sh
   cd frontend
   corepack pnpm install --frozen-lockfile
   corepack pnpm exec vite --mode env.local --host 127.0.0.1 --port 45173 --strictPort
   ```

5. 打开 [企业工作台](http://127.0.0.1:45173/index)，登录租户填写当前数据库里的实际名称。B10 本机 `seed_b0_dev` 使用 `芋道源码`，部署默认值来自 `VITE_APP_DEFAULT_LOGIN_TENANT`，用户名为 `admin`，密码使用初始化时设置的本地值。进入知识资产中心，上传 `fixtures/seed-lot-d0.txt`，再询问“青穗 17 种子批次的留样编号是什么？”。预期得到 `QS-D0-417` 和原文引用。

本地基线使用回环地址及开发配置。发布和部署前单独设置环境凭据。项目不分发运行数据库、日志、管理员密码、模型权重或受限 AI 初始化 SQL。

## 来源与许可

保留两套上游源码的 MIT 许可证和版权声明：

- [芋道后端 LICENSE](backend/LICENSE)，上游 `YunaiV/ruoyi-vue-pro` 的 `master-jdk17`，提交 `24ea3bfd04c6af6d2dc645104eadfb5e5907609c`。
- [芋道前端 LICENSE](frontend/LICENSE)，上游 `yudaocode/yudao-ui-admin-vue3` 的 `master`，提交 `09932226b1a2350dabbbad4b2e9ea52855a1d86d`。

依赖和第三方组件维持各自许可证。原生 AI 模块源码用于评估，受限初始化附件未纳入仓库。

### B9 启动配置补充
统一启动器直接调用已安装的 Vite JS 入口，要求符合 package.json 的 Node 版本。启动前只读检查 V001–V024 迁移台账；不自动迁移。V023 部门流转规则须由授权调度员配置。服务地址为固定本地端口，尚未验证 Windows 运行及模型可用性。

## B10 组织架构与人员账号维护（待专项验收）
超级管理员登录后，在系统管理 → 部门管理使用“补齐演示部门和岗位”，预期补齐五个部门及十个岗位；已有数据不覆盖，停用数据提示人工确认。随后在用户管理创建账号并单独分配角色。V024 新增租户级部门岗位关联；超级管理员可在部门管理配置岗位，新增人员时按部门筛选岗位。后端校验新增岗位及调岗，角色仍独立分配。已有岗位关联需人工确认，非超级管理员表单联动及真实权限仍待验收。
若部门或岗位菜单缺失，先检查登录权限响应与 [只读诊断脚本](database/business/manual/seed_org_menu_diagnose.sql)。可选 [离线初始化脚本](database/business/manual/seed_org_init.sql) 仅在备份、停止后端并明确核对租户和总部 ID 后执行；已有库不要重新运行 bootstrap_db.py。网页初始化不是整体事务，失败可能部分成功。
CI 基线 a056d30 的前端构建、V001–V024 隔离迁移、schema、Python、Java 规则及打包通过；人员专项测试 12 项通过（含模拟依赖测试）。全量类型检查尚未确认；bea9cd3 移除重复专项检查，保留强制全量检查。实际账号、权限、事务及业务流转尚未验收。详见 PROGRESS.md。

## Windows 已有环境一键更新
首次获取脚本前，确认当前分支为 feature/b0-business-foundation、工作区干净，执行 git pull --ff-only origin feature/b0-business-foundation。关闭旧应用，保留 MySQL、Redis、Ollama，沿用本地数据库连接配置，显式设置 SEED_MYSQL_DATABASE，并完成可恢复备份。

在仓库根目录 PowerShell 执行：

```powershell
.\scripts\update_seed_platform.ps1
```

脚本检查工具、分支、工作区和应用端口，快进更新代码，检查迁移并要求备份确认，随后增量迁移、编译、安装依赖和统一启动。失败即停止。不会自动备份、重置数据库或安装外部服务。若执行策略阻止脚本，先核对源码及本机策略，不需要全局放宽策略。
Windows CI 48955551216 的语法及命令失败拦截步骤已通过；完整 Windows 应用启动和真实数据库更新仍待实机验收。详细见 docs/business/B9-database-migration.md。

### B0 人员管理回归

部门岗位查询沿用已有用户管理权限及部门数据范围。调岗和导入更新员工时，原部门和目标部门都要在操作者的授权范围内，同部门编辑及系统内部调用遵循各自现有规则。岗位关联还必须属于当前租户，且处于启用状态。

从本分支执行 `corepack pnpm build:local` 生成前端自动导入声明，再执行 `corepack pnpm ts:check`。Java 人员专项命令及执行数量检查见 [.github/workflows/seed-business-java.yml](.github/workflows/seed-business-java.yml)，实测记录见 [PROGRESS.md](PROGRESS.md)。


### Windows 快速更新入口

在仓库根目录双击 `update.cmd`，或在 CMD 执行 `update.cmd`。首次使用需先拉取包含该入口的提交。沿用本地数据库配置及已运行的外部依赖。新版启动器成功启动后记录运行版本；仅前端源码或文档变化且运行状态可识别时可跳过完整重启。存在待执行数据库迁移时才要求备份确认。其他变更仍可能需要手动停止应用并完整启动；不自动终止未知进程。`-Full` 强制完整更新。Windows 实机验收待完成。
