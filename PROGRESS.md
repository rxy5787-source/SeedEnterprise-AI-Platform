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

## 分支统一
- PR #1 合并最新开发分支至 main；保留原 main 顶栏租户隐藏行为（历史提交 f034beb）。后续以 main 为准。尚未完成最新版本运行验收。

## B10 集中缺陷修复收尾（2026-12-11，main）
- 分支合并 PR #1；统一 README 入口，第三方许可说明独立保留。
- 登录界面与个人菜单精简：adecacb4、a7c61f19、02a70763。
- 部门、角色、员工及合成数据准备：52727d69、672cc337、1d9810be、ebf095ad、942d1a2f、c6d29d97、9bd3f19e、f4963913、f6c74788；启动器 405507f5、6c4c34b3。
- 路由覆盖、候选资格与初始化：098e7e66、dd01a6fd、650c10cd、4c3f5eff、e28492d3、61c72c24。
- AI草稿提示、校验与疑似重复：bd6d5dcb、d16ab960、cc106508、7e845f88、7116fcd0。
- 表单防护：83dc95e4、07091b77、a151bd3a、c490faf5；显示及关联查询：76deacb9、097a7fdc、1f131740、8b7ed1b7、eb5e9790、f003947d、0c111516；权限按钮：9e92512d、00ad60e5、95afda87。
- CI 主分支触发及类型声明配置：972c122e、15ddd7a7、1562db27、8b0fc248。历史 run 48782531192 / 48782530967 / 48782530959 中规则、Python、schema、完整迁移已有成功记录；前端构建曾通过但类型检查失败，最新修复尚未复测确认。最新完整后端结果尚未确认。
- 用户要求集中修改后统一测试；本批未主动运行测试，push 可能自动触发 CI，未核对其结果。未修改用户本地数据库。
- 下一步 B10：最新 main 完整构建及类型检查、Python 回归、隔离 MySQL 初始化与重复执行、角色/路由/跨租户权限、并发与幂等、Windows 启停、真实 Ollama 模型、生产到入库及异常分支浏览器验收。重点复核新增关联名称的授权边界、表单限制与后端契约、脚本退出码和失败清理。B11 正式交付仍待验收。


## 主分支业务智能助手增量优化（2026-12-11）
- 3b076e3：损耗率校验；d67aa39/d18dd09：独立生产资料助手；17510fb：调用者授权业务分析接口；b339af1：独立业务问答及证据展示；1508530：输入预算与引用范围校验；5d828e6：五项模拟接口单元测试。
- 上述源码已提交 main，尚未执行新增测试、前端构建、真实模型联调或多角色权限验收。模拟测试不能证明 Java 服务实际权限隔离。下一步运行 `cd d0-rag` 后 `python -m unittest test_business_analysis -v`，检查真实接口字段、分页范围、模型性能、前端交互及启动回归。不修改用户数据库，不使用付费 API。

## HR 隔离演示验收

- Windows 从空的 `seed_hr_demo` 完成基础表和 V001–V023 初始化，经正式接口生成七类业务状态及一个独立草稿。正式流程过账 960 kg；只读账号写入为 403，缺少幂等请求头为 400。跨部门可以按授权流转，读取仍受部门限制。
- 个人助手草稿完成创建、读取、修改和删除。共享 TXT 索引并检索到发芽率 95% 的原文。真实本地 Qwen 在研发、生产、质量和经营场景都返回了业务记录引用，统一 AI 工作助手识别了生产计划场景并生成草稿字段。
- 已就绪实例再次执行初始化预检查后保持 8 条计划、33 条任务、1 条入库单和 12 个账号。浏览器逐页人工操作仍待验收。


## B10 UX / B11 交付检查点（2026-12-12，main）
- UX1 审计 f7b97c1；工作台真实任务、授权导航 70f8709、101f885；任务定位及领取 bc14abb；跨部门办理结果提示 91eb0c2、8929267、2e417ad（提示预期下一步，不证明对方已领取）。
- AI 草稿与业务表单：b7b8c7f、dd12924、b6d30fe、6c18f17、cd145c3、5755a90；任务关联、回填、缺项提示、撤销恢复。重复回填、切换任务及人工编辑后的撤销边界待实测。
- 中文显示与关联编号：f4a652e、f3d7a48、f65ccff、e4703bd、27b2199；头像上传 d693d22、隔离库本地存储 adfa5fa；演示登录账号选择 31c35f6、c31388a。头像保存及授权边界仍待浏览器验证。
- 演示扩展 d9975f7、5154c9e、e5f59f4：新增三个合成场景，显式扩展前备份，已有计划跳过，部分失败不自动修复。
- B11：HR 指南 4f263eb；更新脚本 2097435、bf5e195；基础预检 980246d；异常提示 0ca1b39；产品技术说明 c21faed；README 2f6ac76。仅 main 提交，未执行用户本地数据库写入或迁移。
- CI 实际查询：c31388a schema run 48833252878 成功；Java run 48833252734 rules 成功、backend 仍运行；integration run 48833252758 frontend（依赖、build:local、ts:check）、migrations、python 全部成功。c21faed schema run 48834297107 成功；integration run 48834297124 migrations/python 成功、frontend 运行中；Java run 48834297106 rules 成功、backend 运行中。以上仅对应各自提交，不代表最新 main 或 Windows 通过。Maven package 跳过 Maven 测试。
- 人工证据：用户曾确认生产待办跳转正常、无加工权限时拒绝生成加工草稿；头像曾保存失败，修复未复验。
- 未验收：最新完整构建、Windows 更新/启动/失败恢复、头像、所有岗位完整业务闭环、AI 草稿确认及撤销、24项AI评测、并发和权限负例。无商业收益实测。停止扩大功能，待构建结果后修复实际失败，统一拉取后由用户完成浏览器验收。

## HR 注册配置兼容与本机恢复（2026-12-12）

- 本地与 GitHub `main` 在修复前均为 `1c9e867a`。本机 `seed_hr_demo` 的 V001–V029 均为 `APPLIED`，`infra_config` 中注册键的有效和软删除行均为 0。先完整备份，再补 1 条有效注册开关。启动复用原 Java JAR 与前端依赖。
- 注册兼容覆盖缺失、已有启用或关闭、重复、无效值、备份失败和非目标库。更新器 7 项、HR 启动器 22 项、业务问答 13 项测试通过。
- 本机批准注册的普通测试账号可重新登录，角色为空，对系统用户及种业计划接口均返回 403。演示账号正常登录，七个模块的入口和授权查询通过。两套 Ollama 模型可访问，Python 知识库接口可用。
- 使用新的演示生产计划触发真实审批通知。审核员未读数从 0 到 1；普通账号仍为 0。浏览器可通过头像打开消息中心，单条标记已读后页面和头像同时归零。库存告警周期、任务竞争、审批结果通知等仍待专项复验。

## HR 登录、注册和权限回归（2026-12-12）

- 修正公开认证请求携带旧会话、企业名称未编码、注册参数与接口不一致，以及令牌刷新与账号切换间的状态竞争。兼容历史用户名和 BCrypt 支持范围内的历史密码，保留注册输入校验与最小权限。
- 在 `seed_hr_demo_verify` 的备份后完成演示、普通注册、管理员、技术管理员真实接口登录及授权对照。双租户同名账号能独立登录，跨租户使用凭据或令牌被拒；验证过期、刷新和退出后的令牌失效。
- 浏览器完成长租户名注册、页面刷新、退出和重新登录，以及普通账号与演示账号互切。演示账号打开业务待办和消息中心，普通账号直访同一待办 URL 跳转 403。人工验证码、多标签同步、在线角色变更和头像正数未读红点仍待本轮复验。详见 [认证与权限验收](docs/business/auth-acceptance.md)。
- 全量 Vue TypeScript 检查仍报告原有业务视图的 8 处 `ElMessageBox` 类型错误。修正社交登录中的租户开关类型后，认证相关文件无诊断。
