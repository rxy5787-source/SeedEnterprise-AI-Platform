# D0 进度

## 已完成

- 应用全局 `token-optimizer`。在全局技能目录、插件缓存和本机技能目录未找到 `human-led-development`。
- 官方源码已归档到独立 D 盘目录。后端 `master-jdk17` 提交 `24ea3bfd04c6af6d2dc645104eadfb5e5907609c`，前端 `master` 提交 `09932226b1a2350dabbbad4b2e9ea52855a1d86d`。两端均属 2026.11 快照周期。
- 复用 JDK 17.0.18、IDEA Maven 3.9.9、桌面运行时 Node.js 24.22.3 及 MySQL 8.0.28、Redis 3.0.504、Ollama 0.40.21。Corepack 使用锁定的 pnpm 10.28.0。D 盘盘点时余约 304.3 GiB。
- 在独立 MySQL 数据目录导入基础和 Quartz SQL，共 59 张表、28 个种子用户。Vue3 首页和入口模块均返回 HTTP 200。
- Ollama 本地 Qwen 对话和工具调用请求通过。独立模型目录中的 `qwen3-embedding:0.6b` 对两段文本各返回 1024 维向量。

- 基础后端打包、启动及登录鉴权 API 验证通过。芋道 AI 三组上游单元测试 34 项通过。单独的 `yudao-server-ai.jar` 构建成功，检查 JAR 确认只包含系统、基础设施和 AI 业务模块。

## 本轮进展

- 核对固定提交的 MIT 许可证、AI DO、Mapper、枚举、Controller 和依赖。保留原生 AI 源码和构建产物，继续使用基础后端。
- 在既有 Python 上新增本地 RAG 服务和 SQLite 三表结构。Vue3 新增「种业知识库」入口，沿用芋道令牌和租户身份，不需原生 AI 初始化 SQL。
- 通过芋道 API 登录，并经 Vue3 代理调用 RAG 接口，创建知识库、上传合成 TXT、完成 1024 维向量化、检索和本地 Qwen 问答。返回标记 QS-D0-417、文件名和可追溯原文。无令牌及错误租户请求均返回 HTTP 401。结构化问答复测通过，样本未记载的采购单价返回无依据及零条引用。
- Windows 浏览器自动化无法验证本地 URL，登录界面、页面上传和点击引用均标记未验证。知学伴的指定模块在已检查目录未找到，尚未复用。等待人工确认后续步骤，仍在 D0。

## 浏览器交接

- 复用芋道 ContentWrap、Element Plus 表单控件和登录令牌，细化页面上传和问答进度，以及 401、502 与服务连接失败的提示。Python RAG API 未扩展。
- 本轮经 Vue3 代理复验正常问答、无依据拒答、空 TXT 上传失败和专用向量实例断连。向量实例恢复后，同题再次返回正确答案。未登录和错误租户仍为 HTTP 401。
- 已请求默认浏览器打开 http://127.0.0.1:45173/d0-rag，页面路由 HTTP 200。实际登录、选择文件、点击提问和展开引用仍待人工验收。
- Vue3、芋道、独立 MySQL/Redis、Python RAG 和专用向量服务留在本机后台运行，聊天沿用已有 Ollama。供直接体验的知识库为「D0 模拟种业样本 182955」。本轮停止开发，等待反馈。

## 产品信息架构与菜单精简

- 已重构七个一级菜单、企业工作台和绿色白色文字导航。知识资产中心与 AI智能问答分开，继续使用原有 RAG 服务、数据和本地模型。
- 本机隔离租户已配置五种角色。实测普通员工、部门负责人和 AI产品经理创建知识库均返回 403，知识管理员和技术管理员均成功。只有技术管理员的测试角色取得系统管理查询菜单。租户隔离、个人库隔离和员工上传限制通过，合成测试账号已禁用并移除角色。
- 在已有管理员浏览器会话核对七个中文菜单、知识资产库及已索引文档、评估中心的「待建设」状态和 RAG 原文引用。API 登录通过，未退出原浏览器会话重测登录表单。五种角色的浏览器逐一渲染和本轮页面重新上传仍待人工验收。
- 已将浏览器留在企业工作台，相关本机服务继续运行。仍停在 D0。

## 公开仓库基线整理

本轮只整理可运行基线，未进入 D1。已保留前后端源代码、RAG、数据库结构、脱敏种子、迁移和产品文档。本机运行数据、账号凭据、缓存、日志与模型权重未纳入。前一轮 D0 最终验收已实际完成管理员退出重登录、浏览器创建知识库并上传模拟文档、索引和按原文问答，空文档错误也已复验。五种角色的接口与隔离验证通过，各角色逐一浏览器登录和本轮浏览器模型故障验证因任务切换暂缓。


## B系列当前检查点（2026-12-11）
本节为当前开发入口，前文D0保留为历史。分支 feature/b0-business-foundation。
B0–B8设计初稿已提交，非实际功能验收。B9.0迁移SQL及CI已提交（5aa27c6a），MySQL运行结果未取得。B9.1已有SeedRules、SeedAccess、SeedIdempotency、SeedWorkflow、SeedTaskService；规则测试与Java CI提交 bcfc5b50、687e5300，未取得运行结果。统一异常处理、权限分页、SQL字段与框架兼容、角色配置、事务并发测试仍待完成。B9.2–B11未完成。
下一步：先检查实际CI结果与当前代码，运行可用规则测试及编译，修复基础层缺陷，再按GOAL.md自动推进。不得将上述提交视为通过。用户本地数据库未迁移。

## 自主开发检查点 2026-12-11
- 基线 7f4f53c1：GitHub Actions schema run 48619029084 job 149411884816 success，静态检查、MySQL迁移、22表/24外键、重复品种编号测试通过。Java run 48619029201 rules job 149411885623 success（19项规则）；backend job 149411884910 查询时仍运行。
- 630df3ca：SeedTaskService 增加有界扫描游标、部门SQL过滤、字符串ID，未编译验证。
- 新增 SeedErrors：已知业务异常映射，待API接入与编译验证。
- B9.0仍缺跨租户、回滚测试；B9.1仍缺真实编译、角色配置、事务并发、候选路由及API接入。下一步补齐并查询最新CI，再实现B9.2。未修改本地库，未达到B11。

## B9.0 专项测试检查点
- e2298de1：schema CI 新增跨租户生产计划外键拒绝（ERROR 1452）及事务回滚测试，尚未取得新运行结果。
- Java run 48619321051 rules job 149412929362 success；backend job 149412928872 查询时仍运行。
- 下一步核对新增CI、编译结果，补齐角色配置、任务路由及服务级并发测试；B9.2未开始。本地库未修改。

## B9.1 候选路由检查点
- 新增 SeedTaskRouting：显式部门路由、同租户启用员工/角色/部门筛选及权限复核，无候选时拒绝。尚未核对系统表全部字段或编译，未接入业务服务；无候选调度队列待实现。
- 基线 98ed3284 的 schema run 48619896214 与 Java run 48619896199 查询时仍运行。
- 角色初始化、服务级事务测试、B9.2仍未完成。下一步核对系统表和CI、修正路由、实现角色初始化及测试。未修改本地库。

## B9.1 角色初始化检查点
- 核对 backend/sql/mysql/ruoyi-vue-pro.sql：system_users/user_role/role/dept 路由查询字段均存在；menu 为全局表，role_menu 有 tenant_id。
- schema run 48620044823 success（含跨租户及回滚步骤）；Java run 48620044415 查询时仍运行。
- 新增 database/business/manual/seed_role_init.sql：显式租户、九类角色、权限按钮与角色菜单关联；不分配员工、不覆盖现有非初始化角色。需隔离库验证、核对租户套餐菜单约束及缓存，未执行。
- B9.1 服务级事务测试、角色初始化实测、路由集成及B9.2待完成。未修改本地库。

## B9.2 初始主数据接口检查点
- schema run 48620532557 success；Java run 48620532537 查询时仍运行。
- 新增 SeedMasterService 与 SeedMasterController：品种/基地创建、字段长度校验、幂等、历史记录、字符串ID及已知异常映射。待验证Controller扫描与admin-api前缀、编译、真实接口、重复业务编号提示及重放对象权限（当前仅复核操作权限）。
- 品种启用、列表详情、生产计划及后续流转尚未实现。B9.1角色脚本、套餐权限和服务级事务测试仍未验证；并行推进B9.2初始代码不代表B9.1验收。未修改本地库。

## B9.2 主数据启用与查询
- SeedMasterService/Controller 新增品种DRAFT→ACTIVE（部门、版本、幂等、历史）及品种/基地游标列表；编辑者仅本部门，生产计划人员仅同租户ACTIVE投影。待核对B6分页契约、详情、停用、权限及编译测试。
- 基线9be03175 Java run 48620839666、schema run 48620839517 查询时仍运行。生产计划、快照、审批、收获及服务级事务测试未完成。未修改本地库。

## B9.2 生产计划创建
- 新增 SeedProductionService/Controller，校验计划编号、日期、数量、同租户启用品种与基地，行锁、幂等事务、DRAFT及历史记录。未编译或运行验证，重放对象授权待补。
- 提交快照、审批、收获、加工待办及服务级事务测试未完成；本轮未查询最新CI。未修改本地数据库。

## B9.2–B9.5 集中开发检查点（2026-12-11）
- GOAL 2641715c：集中开发，B10统一验收。
- B9.2 7722a0c5、08e09488、936404e6、4185abcd、597a3d62：计划提交快照、独立审批、收获批次及加工待办与API。计划编辑、查询、田间记录仍缺。
- B9.3 dd2c62e8、d78d7e65：加工数量守恒、累计消耗、批次关联、剩余加工任务、质检任务与API；查询待补。
- B9.4 88c9e868、86a23939、d7c80a51、fc75022b、82573947、fa2fca91、bb5bca26、505ba50d：标准、指标、报告、规则判定、独立审核、隔离、放行、异常处置及复检API；查询待补。
- B9.5 7d1848b9、0bba939d：仓库、分次入库、库存余额及流水、状态流转API；查询与追溯待补。
- 下一步：公共任务领取/查询/指派/转派接口、业务查询与追溯、计划编辑及田间记录，B9.6真实前端，再B9.7/B9.8。部门路由当前由请求指定并校验候选资格，尚需服务端配置约束；创建重放部门授权、API字段/ID契约、框架扫描、事务并发、标准适用性等仍需修正或验证。所有本节代码未正式编译或验收，不宣称通过；B10统一测试。未修改main及用户本地数据库。


## B9.6 development checkpoint — 2026-12-11
- Task APIs, resource queries, trace, plan edit and harvest field records: source committed.
- Frontend API and workbench b1220f93 / 62fe5ea9; production ca11f128; processing eaa4a9ca; quality d0d458da; warehouse 4ed0c43; task actions e4ee42fb / 51575c10; inspection 37f5692 / 88ae4272; trace 16390974; role navigation 7a33e73d / 4a777199.
- All nine B9.6 frontend work items have initial source implementations, not acceptance completion. No formal build/runtime acceptance performed per GOAL.md.
- Remaining integration: department selector and server routing policy, dispatcher UI, direct task links for processing/receipt, granular action visibility, exact DTO/schema/source consistency, trace permissions and stock ledger, role assignment and route guard verification. Continue B9.7 AI integration and B9.8 integration before B10 formal acceptance. Main and local database unchanged.


## B9.7 development checkpoint
Initial code committed for five draft scenarios, local document extraction, scoped statistics, and unified work assistant. Assistant currently uses keyword routing, lists claimed tasks, and links to existing workspaces; processing/receipt deep-link handling and transferring the original request into forms remain pending. Quality/harvest task links resolve via authorized task pagination. No formal acceptance performed; B10 remains the acceptance phase. Quality analysis persistence and authorized knowledge retrieval still pending. No main or local database changes.


## B9.7–B9.8 最新开发检查点
分支 feature/b0-business-foundation。以下为源码提交记录，不是运行结果。
- 统一助手：V010–V017，预算、执行记录、会话及修订、路由/RAG反馈、草稿快照及字段评价；会话查询 55d9f30/a5a65ed，字段反馈 3b19487/eea8821/52ad389。
- 五类业务结果关联：V018加工、V019生产、V020入库、V021田间、V022质检；聚合接口 67bfb3e、界面 960b11c。字段一致不等于正确；个人范围，七天最多每类1000份。
- 迁移管理 bc8c2d7，说明 57df8fa；统一启动 0835d18，README 8173390。未运行迁移或启动器。
- f9a6aa8：修复运行时模式变量重名及失败响应误记成功，核对 CommonResult.isSuccess 源码，未编译。
- 遗留：B9.6部门路由配置、调度界面、权限粒度、库存流水查询、重放部门授权、实际DTO与SQL字段、前端交接及统计接口契约仍需源码核对；历史草稿只读，个人统计非企业汇总，迁移已有库基线需人工核对。不能宣称B9全部完成。
- 下一步优先修复幂等重放授权及核对五类结果关联源码、部署配置。B10集中编译、迁移、权限、事务、浏览器及AI评测；B11交付。未修改main或本地数据库，未执行正式验收。

## B9 权限收尾检查点
- fc75993：幂等记录增加原部门校验及当前操作身份复查；不替代业务对象授权回调。
- 5833c8a：核对 LoginUser/UserTypeEnum 源码，限定后台员工身份。
- 未编译、未执行正式验收；下一步跨部门任务路由配置及任务指派转派界面。未修改本地数据库或 main。

## B9 部门路由检查点
- V023 44685de：租户、发起部门、当前操作、目标操作、目标部门白名单。
- d81edf3：现有 resolve 强制检查启用规则及候选员工资格；9aab470：迁移清单纳入 V023。
- 默认无规则即拒绝，包括同部门流转；尚需配置管理接口、授权界面和目标部门查询，不能直接投入使用。未迁移、未验收。

## B9 接口收尾增量
- 36656cf：检验标准切换清除旧草稿关联及报告字段，解析期间禁止提交。
- b2f2391：统一助手田间草稿支持无旧反馈ID时放弃。
- 部门目标查询统一业务错误转换。调度接口请求字段与 TaskPage 响应已源码核对；未编译或运行验证。
- 后续继续核对生产、加工、仓储表单及部署配置，不新增业务范围。

## B9 业务表单接口收尾
- 核对生产计划、加工、入库 DTO 与前端保存字段；2e4e79f、60b0de7、dfe5364 修复统一助手草稿放弃入口及任务切换状态。
- 生产及加工放弃草稿仍保留已填字段供人工核对；仓储清空入库字段。未进行编译、运行或正式验收。
- 下一步核对启动脚本、迁移清单、服务端口及环境变量，再整理B10验收清单。

## B9 部署配置收尾
- 6b0beee：迁移程序新增只读 --require-current 门槛；ac725d8：统一启动器直接使用 Node/Vite 并固定 API 地址。
- 核对 Java 48180、RAG 48181、Agent 48182、Vue 45173、Ollama 11434/48134 源码配置；V001–V023 清单已包含 V023。
- 未运行启动器或迁移；台账检查不等于实际结构校验。下一步整理最终 B9 检查点与 B10 验收清单，保留所有未验证事项。

## B9 最终交接（2026-12-11）
- 新增 docs/business/B9-final-checkpoint.md 与 B10-acceptance.md，汇总源码交付、遗留实现、12类验收任务和24项AI用例。
- B9集中开发批次结束，不代表功能或验收完成；B10待执行，优先核对最新CI、完整构建及隔离迁移，再修复阻塞。B11未开始。
- 本轮仅文档提交，未运行测试、未修改main或本地数据库。

## B10 T01/T02 首轮 CI（2026-12-11）
- 基线 7c6e715d：Java run 48648063274 backend package（跳过 Maven 测试）与 rules 成功；schema run 48648063270 成功，但仅实际执行 V001/V002，不能视为 V001–V023 完整迁移。
- 8b97ec2f 新增 seed-b10.yml，执行 Vue 锁定依赖/类型检查/构建、Python 编译及 SQLite 单测、隔离 MySQL 基础结构与完整迁移台账、重复执行、checksum 拒绝。尚未取得新工作流结果，不宣称通过。
- 下一步查询 B10 CI 各步骤结果并修复失败，补实际全量 schema、角色及并发测试。Windows、本地模型及业务端到端未验收。本轮未改 main 或用户数据库。

## B10 T01/T02 缺陷修复
- run 48649744516：Python编译/单测及Vue构建通过，类型检查失败（大量自动导入名称缺失），完整迁移失败（MySQL ERROR 4163，锁名超过64字符），checksum步骤跳过。
- 5b4f63ef：获取与释放锁统一使用64字符以内名称；abfa6b33：先构建生成声明再类型检查。两项待新CI复测，未关闭检查。
- 下一步查询新CI日志，修复剩余类型和迁移错误；未修改main或本地数据库。

## B10 T02 全量迁移复测
- abfa6b33 run 48650466670 job 149524176438 success：隔离基础库、V001–V023完整执行、23条APPLIED、重复执行、checksum异常拒绝与恢复均通过；已核对步骤和日志。
- Python job 149524176484 success；前端仍在运行。T02仍缺全量物理结构、并发锁、失败恢复、已有库保护与角色初始化实测。未修改main或本地数据库。


## B10 人工验收反馈修复（2026-12-11）
- 用户截图证实 DEMOP001 审批通过、收获任务可办理；收获未提交，目标部门为空，AI记录有空描述、未来日期及语义重复。
- 4dcac81/15e6a25：生产权限按钮、主数据标签、日期与状态显示、编辑日期及缺失导入；0c83323：流转操作中文；ea1e719：目标部门排查提示；d67c738：待办调度入口权限与详情中文/日期；a0a3664：收获日期限制、草稿缺项提示、完全重复记录提交拦截及无目标部门禁用提交。
- 未运行构建或回归测试；未修复语义重复提取、主数据名称、用户表单标签、部门配置初始化及实际路由缺失。下一步核对CI、后端路由与AI提取契约，提供非破坏性配置工具。未修改main或用户数据库。

## B10 组织架构与账号维护（2026-12-12）
- 6ac050b：岗位菜单白名单；c3a991f：用户表单空数据提示；d15cc1b：可选手工组织初始化；eba4ab0：超级管理员部门页补齐演示组织；8b668b5：分页检查停用岗位；7c9e40e：只读菜单诊断。
- 7c9e40e CI：48951893640 schema 成功；48951893625 migrations/python 成功，frontend 构建及类型检查尚未完成；48951893581 rules 成功，backend package 尚未完成。上述检查未覆盖组织初始化专项实测。
- 部门入口缺失原因未确认；需读取实际登录权限响应与本地菜单诊断。网页初始化逐条调用接口，可能部分成功，不自动启用停用数据。岗位表没有部门外键，联动和角色推荐尚未实现。未修改 main 或用户数据库。
- 验收：管理员可见部门/岗位入口，补齐五部门十岗位，重复执行不新增，停用数据保留，创建账号并分配角色，新账号登录及跨部门业务流转。未验收不得标记完成。

## B10 人员管理专项交接（2026-12-12）
- V024 部门岗位关联、部门配置界面、超级管理员用户表单联动、新增账号后角色分配、用户列表岗位和角色展示已提交。新增岗位和调岗后端校验已接入；历史关联不自动回填。
- a056d30：Java run 48954899689 编译、规则及专项测试通过（UserRoleBatchTest 2、SeedDeptPostServiceTest 6、AdminUserServiceImplTest 4，合计12，零失败）；schema run 48954899610 通过；integration run 48954899612 隔离迁移及 Python 通过，前端构建通过，全量类型检查未确认。
- bea9cd3：删除自动重复专项类型检查，保留强制全量检查及本地专项命令。新 CI 尚未验证。
- 待验收：实际菜单权限、非超级管理员表单联动、导入异常事务边界、初始化重复执行、真实账号登录和跨部门业务流转。模拟测试不等于真实接口权限和事务验证。
- 本地已有库先备份，核对迁移台账，再执行 V024 增量迁移；不得重新 bootstrap 或重置数据库。未修改 main 或本地数据库。B10 尚未完成。

## B0 人员专项与全量类型检查（2026-12-12）

- 以 GitHub B0 分支 `449a6557` 为基线。schema 及 Java CI 成功，Java 作业日志实计 13 项全部通过。集成 CI 的 Python、迁移通过，前端失败于部门岗位选项的可空 ID（TS2322）。
- 过滤缺少数字 ID 的岗位选项。人员更新与导入使用现有部门数据范围，限制越权人员修改和越权调岗。补充部门岗位查询、跨部门拒绝、使用 H2 实际 SQL 隔离两租户及调岗两端权限的测试。
- 本地 Java 专项 17 项全部通过（原 13、新增 4），无失败、错误或跳过；前端生产构建通过。全量 TypeScript 检查通过（退出码 0，无类型错误）。本机 Node 24.10.0 低于项目声明的最低版本，pnpm 发出版本警告。没有执行真实浏览器或真实业务数据库验收。
- 修复提交 `7df127f3` 的 GitHub Actions 均已完成并通过：[schema](https://github.com/rxy5787-source/SeedEnterprise-AI-Platform/actions/runs/48958877906)、[Java](https://github.com/rxy5787-source/SeedEnterprise-AI-Platform/actions/runs/48958877877)、[集成（含前端全量类型检查）](https://github.com/rxy5787-source/SeedEnterprise-AI-Platform/actions/runs/48958877872)。

## B10 合并后租户登录回归（2026-12-13）

- 本地 `b10-acceptance` 从 `72770f8e` 快进至远端 B0 基线 `3c85e99a`，保留了已有提交。Java 继续使用原 `seed_b0_dev`，Vue 通过 45173 原实例热更新。
- 查明登录页硬编码查询「种业企业」，实际种业租户是「芋道源码」。登录表单按部署默认值或显式输入解析名称，按请求携带查询返回的租户编号，认证成功后才保存租户。使用本地芋道源码归档恢复布局、样式和现有登录交互，换用仓库的种业品牌。
- 浏览器实测租户误配被拦截，正确租户进入 Java 密码核验。普通员工真实接口登录、岗位角色和越权拒绝通过。管理员在原运行实例有成功审计，浏览器实测系统管理菜单。数据库、权限与业务数据未改动。详见 [RUNBOOK](RUNBOOK.md) 和 [真实验收记录](docs/business/B10-acceptance.md)。
- 修复提交 `8024c73a` 的 GitHub 检查已通过：[schema](https://github.com/rxy5787-source/SeedEnterprise-AI-Platform/actions/runs/49000049052)、[Java](https://github.com/rxy5787-source/SeedEnterprise-AI-Platform/actions/runs/49000049045)、[集成与全量 TypeScript](https://github.com/rxy5787-source/SeedEnterprise-AI-Platform/actions/runs/49000049071)。

## B10 租户名称统一与原账号回归（2026-12-13）

- 备份租户表后只改了 `seed_b0_dev` 租户 ID 1 的名称。新名称查询返回原 ID，旧名称不再匹配。只读抽查原管理员、生产账号和角色归属，以及 2 张计划、5 条任务均保留。
- 历史生产账号 `b0qaprod` 的失败审计已匹配正确账号、租户和启用状态，错误出现在密码验证。改名后使用该账号的既有凭据登录成功，工作角色为生产人员。无法从日志确认之前输入的密码。浏览器实测更换用户名会清除旧密码，租户显示「种业企业」。
- `admin` 和 `seedprod` 改名前有成功登录审计。改名后管理员原会话仍可打开用户管理，未用管理员密码重新登录。未创建账号、重置密码、重编后端或重启全栈。见 [RUNBOOK](RUNBOOK.md)。
