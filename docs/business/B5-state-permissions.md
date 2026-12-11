# B5 状态机与权限契约 v1
设计未实现。依据 B2-business-workflows.md、V001__seed_p0.sql、seedAccess.ts。P0仅生产至入库。
## 角色与权限
复用 system_role / system_user_role，不硬编码角色ID，不以部门名称鉴权。新增角色代码及动作权限：
|角色代码|权限（seed: 前缀）|数据范围|
|---|---|---|
|seed_rd_operator|variety:write, variety:activate|本授权部门|
|seed_production_operator|site:read, plan:write, plan:submit, harvest:complete|本人负责或已领取任务|
|seed_production_reviewer|plan:review, site:write|授权生产部门，非提交人|
|seed_processing_operator|processing:complete|已领取来源批次任务|
|seed_quality_operator|report:submit, exception:handle|已领取检测或异常任务|
|seed_quality_reviewer|report:review, exception:decide, standard:write, standard:activate|授权质量部门，非提交人|
|seed_warehouse_operator|receipt:confirm, inventory:read|已领取任务及授权仓库|
|seed_warehouse_manager|warehouse:write, inventory:read|授权仓储部门|
|seed_business_dispatcher|task:assign, task:transfer|授权部门；不能代审批|
现有技术管理员、AI产品经理、知识管理员不自动获得业务写权限。super_admin 管理角色不免除自审、状态、租户及数量限制；业务操作须有明确业务角色。业务权限应接入后端权限服务，前端菜单仅展示。默认拒绝；所有请求由认证上下文确定租户、用户及部门，不信任请求中的身份字段。
## 数据可见性
本部门或本人负责的业务按动作权限读取；下游任务候选人仅能读取完成任务所需的上游投影，领取后仍须复核授权；禁止借关联ID读取任意单据。品种、基地、标准、仓库仅向需要该对象的授权岗位提供必要字段。跨部门追溯按每个节点授权裁剪；附件不得直接暴露公共URL，P0附件下载未验证前禁用。管理员分派任务不扩大数据权限；角色停用后立即拒绝新操作。
## 状态转换
|对象|当前状态|动作|下一状态|权限/前置条件|联动|
|---|---|---|---|---|---|
|品种|DRAFT|activate|ACTIVE|variety:activate，资料完整|可供计划选择|
|品种|ACTIVE|disable|DISABLED|variety:activate|禁止新计划引用，历史保留|
|计划|DRAFT/RETURNED|submit|PENDING_REVIEW|plan:submit，负责人，品种基地有效|revision+1，审核待办|
|计划|PENDING_REVIEW|approve|APPROVED|plan:review，非提交人|执行待办|
|计划|PENDING_REVIEW|return|RETURNED|plan:review，非提交人，原因必填|修改待办|
|计划|APPROVED|complete_harvest|COMPLETED|harvest:complete，领取任务，数量及田间记录完整|创建生产批次 AVAILABLE、加工待办|
|生产批次|AVAILABLE|consume|AVAILABLE/EXHAUSTED|processing:complete，已领取任务，累计投入合法|来源边及加工批次|
|加工批次|无|complete|PENDING_TEST|processing:complete，投入产出守恒|检测待办|
|加工批次|PENDING_TEST|submit_report|PENDING_REVIEW|report:submit，指标完整|报告 PENDING_REVIEW，审核待办|
|报告|PENDING_REVIEW|return|RETURNED|report:review，非提交人，原因必填|加工批次 PENDING_TEST，新版本待办|
|报告|PENDING_REVIEW|reject|REJECTED|report:review，非提交人，规则不合格|加工批次 QUARANTINED，异常 OPEN|
|报告|PENDING_REVIEW|approve|APPROVED|report:review，非提交人，规则合格|加工批次 RELEASED，放行 ACTIVE，入库待办|
|异常|OPEN|handle|HANDLED|exception:handle，处置说明|复检/终止决策待办|
|异常|HANDLED|retest|CLOSED|exception:decide，非处置人|加工批次 PENDING_TEST，新检测任务|
|异常|HANDLED|terminate|CLOSED|exception:decide，非处置人|加工批次 TERMINATED|
|放行|ACTIVE/PARTIAL|receive|PARTIAL/RECEIVED|receipt:confirm，数量不超剩余|入库单、库存流水、余额；全部入库关闭待办|
|加工批次|RELEASED|receive|RELEASED/STORED|同放行入库动作|累计全部入库时 STORED|
|任务|OPEN|claim|CLAIMED|候选角色、部门、业务权限有效|绑定领取人|
|任务|CLAIMED|finish|DONE|领取人完成合法业务动作|记录完成时间|
|任务|CLAIMED|transfer|OPEN|task:transfer，原因必填|清空领取人，记录历史|
|任务|OPEN/CLAIMED|cancel|CANCELLED|仅上游合法撤销动作|记录原因|
基地、仓库 ACTIVE/DISABLED；质量标准 DRAFT/ACTIVE/RETIRED，启用后指标不可编辑，新版本替代。库存 ACTIVE/FROZEN，P0仅合法入库生成 ACTIVE；冻结/召回业务不开放通用接口。
## 字段编辑与历史
计划 DRAFT/RETURNED 允许负责人编辑业务字段；PENDING_REVIEW 后只允许动作接口，禁止直接改状态。每次提交须保存不可变快照（B4缺表，B6前补充 seed_plan_submission，含提交人、revision、业务JSON、时间）；审批从快照取提交人。报告直接提交完整新版本，退回/复检不覆盖旧报告及明细。标准生效后禁止修改指标。加工及入库采用完整单次提交，不提供不完整草稿，符合现有NOT NULL约束。库存余额、审批、历史、来源边、流水无通用修改/删除接口。所有数量计算使用 BigDecimal，拒绝超精度输入。
## P0范围收敛
每个生产计划一次收获完成，可创建多个计划；单来源加工，可分次消耗，B2多来源合并暂延后，来源关系表保留扩展能力。加工领取任务不预占数量，完成时锁定来源批次并重算剩余；不足则拒绝，剩余量大于0时创建后续加工任务。放行一次覆盖全部合格产出，零产出不进入检测，需记录终止原因（B6补齐）。入库允许分次；同一任务领取人可多次提交，最后一次关闭。质量不合格只能隔离、复检或终止，不能人工绕过规则放行。暂不开放放行撤销、已入库更正、召回及销售，避免无补偿流程的逆向状态。
## 事务与测试
动作权限、租户、对象范围、状态、任务领取、版本和业务条件全部通过才执行；同一事务写历史、审批、任务及业务数据。并发锁顺序 B6确定。幂等重放先重新鉴权，核对actor及hash。验收：每个合法转换至少一例；非法状态、自审、跨租户、跨部门无任务、角色停用、越权附件、重复提交、并发领取、部分入库、AI越权均拒绝或按契约处理。未执行。
## B4待修正
计划提交快照缺失；异常处置人需持久化；待办及历史查询索引不足；B3单位类型 undefined 需修正文档。V001未执行，B6前补齐候选迁移及静态检查，不声称数据库已验证。
