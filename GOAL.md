# 种业企业 AI 知识资产管理与智能复用平台

## D0 目标

保留芋道 `master-jdk17` 单体与 Vue3 Element Plus，复用系统登录、身份和租户。以独立本地 RAG 服务补齐最小知识问答链路。使用既有 Python、SQLite 和 Ollama，不采购会员、API 或初始化脚本。

## 验收门槛

- 浏览器登录既有芋道页面，并进入「种业知识库」。
- 创建知识库，上传并解析 UTF-8 TXT 或 Markdown。用本地向量模型入库，检索样本中的事实给本地 Qwen。
- 答案显示对应文件和原文片段。无令牌和跨租户的请求应被拒绝。
- 芋道原生 AI、Agent、Skills 和工作流作为后续评估范围。D0 结果按实际记录，D1 等待人工确认。

## 当前交接

继续停在 D0。服务保持运行，用户在浏览器完成人工验收后再记录页面结果。现有 Python API 保持原有功能范围。

## 产品架构重构

暂定产品名为「种业企业AI知识与业务赋能平台」。限定七个一级入口，将企业工作台、知识资产中心和本地 AI 智能问答作为当前使用路径。系统管理复用已有登录和授权，三个规划板块明确显示待建设。维持 D0，下一阶段待人工确认。


## 当前有效目标：B系列自主开发（覆盖上文D0暂停指令，保留D0历史）
在 main 分支完成可运行的种业企业业务与AI平台。以 docs/business/B0-B11-roadmap.md 和 B0–B8 设计文档为依据；真实企业流程尚未核实，合成数据必须标注。
### 执行循环
每次启动先读取本文件、PROGRESS.md 最新记录、git status/log、实际源码和测试结果；按需读取设计契约。不要把提交或文档当作测试通过。选择最早未满足的验收项，实际修改代码，运行可用测试，修复失败，复核安全与契约，提交独立小批次，更新 PROGRESS.md（commit、文件、命令、结果、未验证项、下一步）。自动进入下一项，无需逐步询问。每次运行受工具时间和预算约束；结束前保存检查点，下一次从检查点恢复。不得声称会在会话结束后自行继续。
### 顺序与门槛
- B9.0：核对正式V001/V002、迁移清单、独立MySQL执行、外键/唯一约束/跨租户及回滚测试；重复V002注释文件不得执行。
- B9.1：核对SeedRules、SeedAccess、SeedIdempotency、SeedWorkflow、SeedTaskService与实际SQL及框架API；统一异常映射、修复分页与授权、角色权限配置、任务候选路由；运行19项规则测试、Maven编译、MySQL事务/并发测试。
- B9.2：品种、基地、生产计划、提交快照、独立审批、收获及加工待办，真实API和测试。
- B9.3：加工来源、数量守恒、剩余量、质量待办；防重复和超额。
- B9.4：标准版本、指标、报告、审核、异常与复检；不合格不得放行。
- B9.5：放行关联、分次入库、库存流水、余额、并发与幂等。
- B9.6：角色工作台、任务办理、业务列表/详情/表单、追溯；按B7规范，真实API，无空壳菜单。
- B9.7：按B8接入质量AI辅助，授权快照、结构化校验、证据、过期、反馈；AI不得审批或写业务数据。
- B9.8：完整构建、迁移预检、前后端联通、旧AI功能回归。
- B10：多账号生产→加工→质检→入库端到端，退回/复检/分次入库/越权/并发/故障，24项AI评测；保留实际证据。
- B11：更新README、交付说明、产品复盘、飞书六模块可复制资料、演示脚本与已知限制。人工浏览器验收由用户完成，不冒充。
### 自主权限与停止条件
普通实现细节自行决定并记录；仅在用户授权的 main 分支提交、不自动公开额外资料、不使用付费API、不泄露凭据、不绕过授权、不删除用户数据、不自动迁移用户数据库、不引入未经许可源码。优先复用Vue3/Element Plus、Spring Boot、MySQL、现有RAG/Ollama。测试使用隔离库与合成数据。遇到重大架构变更、真实数据授权、破坏性操作、费用或无法解决的环境阻塞，记录并请求用户；可继续无依赖任务，但不得跳过阻塞验收或虚构通过。全部门槛满足或明确记录未满足后交付，停止扩展范围。

## 执行策略更新（2026-12-11，用户明确授权）
B9.2–B9.8集中实际开发，不以逐模块验收作为推进门槛，不等待人工验收；保留所有未实现功能和未验证风险，开发期间进行必要的源码契约与安全检查。B10统一执行编译、接口、事务、权限、端到端及AI评测并修复问题，B11交付。此策略覆盖上文逐阶段测试门槛及执行循环中的逐批测试要求，不取消最终验收，不将未测试功能标记为通过。继续遵守分支、费用、数据及安全限制。


## B9.7 scope expansion — AI-assisted business work
Prioritize natural-language and document-to-editable business drafts, not chat-only analysis. Reuse existing business APIs and authorization. Implement registry, bounded intent routing, draft extraction, missing-field clarification, authorized reference resolution, deterministic validation, explicit human confirmation, then existing business submission. Never invent business IDs, measurements or approvals; no arbitrary SQL or model-directed writes. Start with processing registration, then production, inspection and receipt; extend to document parsing and authorized reports. Local free models only. Formal acceptance remains B10. Existing quality analysis remains in scope.


## B9 收尾执行边界
五类业务草稿、人工反馈、正式业务结果关联、个人评估中心、V001–V023迁移管理及统一启动已有初版提交。停止新增范围，优先修复源码契约和授权缺口；不得把初版提交视为功能完成或验收通过。B10须统一验证编译、迁移、权限、业务事务、模型和端到端流程，B11才交付。未经用户明确确认不执行本地数据库迁移或人工验收。

## 最新执行检查点（2026-12-11）
旧开发分支已合并至 main，后续以 main 为唯一推荐入口。用户要求先集中修改、再统一测试。当前停止扩大功能范围，进入 B10 验收准备；下一步核对最新源码与 CI，执行完整编译、隔离数据库初始化、权限与事务、真实模型及多角色端到端验证。保留历史记录，不将代码提交视为验收通过。未经确认不迁移用户本地数据库。
