# B3 业务对象与字段字典 v0.1
依据 B2-business-workflows.md F01–F12。逻辑设计，非已执行DDL。P0采用kg作为质量单位的暂定规则，面积单位独立；实际行业标准待核验。
## 公共字段
所有对象 id BIGINT 系统生成主键、tenant_id BIGINT 服务端登录上下文、create_time DATETIME 系统时间；可变对象另有 version INT 默认0、update_time、creator/updater（沿用框架类型待B4核验）。历史、流水、审批、来源边禁止普通删除或覆盖。所有关联必须同租户。必填指提交时，草稿可按B5放宽。
## 字段规则
编号由服务端生成且租户内唯一；id引用由授权选择或上游继承；owner/operator/tester/reviewer 等身份由服务端校验，操作人取登录身份；status、rule_result、balance_after、delta_qty、revision、时间审计由服务端控制，不允许任意客户端覆盖。业务日期由经办人填写；qty 非负且动作数量严格正值；unit 来自单位字典；文本长度按类型校验；无默认值的业务字段不得用0或空字符串伪造。状态枚举和动作权限B5冻结。

## seed_variety (P0)
责任域：研发；流程：F01。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|code|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|name|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|crop|VARCHAR(64)|是|责任岗位录入或业务计算，提交后受状态约束|
|parent_source|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|registration_no|VARCHAR(128)|否|服务端编号（样本号由质检登记）|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|owner_id|BIGINT|是|授权关联/服务端校验|

## seed_site (P0)
责任域：生产；流程：F02。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|code|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|name|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|address|VARCHAR(255)|是|责任岗位录入或业务计算，提交后受状态约束|
|area|DECIMAL(18,6)|否|责任岗位录入或业务计算，提交后受状态约束|
|area_unit|VARCHAR(16)|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_production_plan (P0)
责任域：生产；流程：F02 F03。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|plan_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|variety_id|BIGINT|是|授权关联/服务端校验|
|site_id|BIGINT|是|授权关联/服务端校验|
|planned_qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|owner_id|BIGINT|是|授权关联/服务端校验|
|start_date|DATE|是|责任岗位录入或业务计算，提交后受状态约束|
|end_date|DATE|是|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|revision|INT|是|服务端生成/受控动作|

## seed_production_batch (P0)
责任域：生产；流程：F04。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|batch_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|plan_id|BIGINT|是|授权关联/服务端校验|
|harvest_qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|harvest_date|DATE|是|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|owner_id|BIGINT|是|授权关联/服务端校验|

## seed_field_record (P0)
责任域：生产；流程：F04。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|batch_id|BIGINT|是|授权关联/服务端校验|
|record_type|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|occurred_at|DATETIME|是|服务端生成/受控动作|
|description|TEXT|是|责任岗位录入或业务计算，提交后受状态约束|
|attachment_id|BIGINT|否|授权关联/服务端校验|

## seed_processing_batch (P0)
责任域：加工；流程：F05。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|batch_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|variety_id|BIGINT|是|授权关联/服务端校验|
|input_qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|output_qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|loss_qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|loss_reason|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|package_spec|VARCHAR(128)|否|责任岗位录入或业务计算，提交后受状态约束|
|processed_at|DATETIME|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_batch_relation (P0)
责任域：加工；流程：F05。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|production_batch_id|BIGINT|是|授权关联/服务端校验|
|processing_batch_id|BIGINT|是|授权关联/服务端校验|
|input_qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|

## seed_quality_standard (P0)
责任域：质量；流程：F06。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|code|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|name|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|crop|VARCHAR(64)|是|责任岗位录入或业务计算，提交后受状态约束|
|revision|INT|是|服务端生成/受控动作|
|source_ref|VARCHAR(255)|是|责任岗位录入或业务计算，提交后受状态约束|
|effective_date|DATE|是|责任岗位录入或业务计算，提交后受状态约束|
|expiry_date|DATE|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_quality_standard_item (P0)
责任域：质量；流程：F06。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|standard_id|BIGINT|是|授权关联/服务端校验|
|metric_code|VARCHAR(64)|是|责任岗位录入或业务计算，提交后受状态约束|
|metric_name|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|min_value|DECIMAL(18,6)|否|责任岗位录入或业务计算，提交后受状态约束|
|max_value|DECIMAL(18,6)|否|责任岗位录入或业务计算，提交后受状态约束|
|required|BIT|是|责任岗位录入或业务计算，提交后受状态约束|

## seed_quality_report (P0)
责任域：质量；流程：F06 F07 F08。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|report_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|batch_id|BIGINT|是|授权关联/服务端校验|
|standard_id|BIGINT|是|授权关联/服务端校验|
|revision|INT|是|服务端生成/受控动作|
|previous_report_id|BIGINT|否|授权关联/服务端校验|
|sample_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|tested_at|DATETIME|是|责任岗位录入或业务计算，提交后受状态约束|
|tester_id|BIGINT|是|授权关联/服务端校验|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|rule_result|VARCHAR(32)|是|服务端生成/受控动作|
|attachment_id|BIGINT|否|授权关联/服务端校验|

## seed_quality_item (P0)
责任域：质量；流程：F06。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|report_id|BIGINT|是|授权关联/服务端校验|
|standard_item_id|BIGINT|是|授权关联/服务端校验|
|measured_value|DECIMAL(18,6)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|rule_result|VARCHAR(32)|是|服务端生成/受控动作|

## seed_quality_exception (P0)
责任域：质量；流程：F08。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|batch_id|BIGINT|是|授权关联/服务端校验|
|report_id|BIGINT|是|授权关联/服务端校验|
|reason|TEXT|是|责任岗位录入或业务计算，提交后受状态约束|
|disposition|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|owner_id|BIGINT|是|授权关联/服务端校验|

## seed_quality_release (P0)
责任域：质量；流程：F07。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|batch_id|BIGINT|是|授权关联/服务端校验|
|report_id|BIGINT|是|授权关联/服务端校验|
|released_qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|reviewer_id|BIGINT|是|授权关联/服务端校验|
|released_at|DATETIME|是|服务端生成/受控动作|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_warehouse (P0)
责任域：仓储；流程：F09。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|code|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|name|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|address|VARCHAR(255)|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_receipt (P0)
责任域：仓储；流程：F09。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|receipt_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|release_id|BIGINT|是|授权关联/服务端校验|
|warehouse_id|BIGINT|是|授权关联/服务端校验|
|qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|received_at|DATETIME|是|责任岗位录入或业务计算，提交后受状态约束|
|operator_id|BIGINT|是|授权关联/服务端校验|

## seed_inventory_lot (P0)
责任域：仓储；流程：F09 F11。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|warehouse_id|BIGINT|是|授权关联/服务端校验|
|processing_batch_id|BIGINT|是|授权关联/服务端校验|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|
|on_hand|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|reserved|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_stock_transaction (P0)
责任域：仓储；流程：F09 F11。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|lot_id|BIGINT|是|授权关联/服务端校验|
|source_type|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|source_id|BIGINT|是|授权关联/服务端校验|
|delta_qty|DECIMAL(18,6)|是|服务端生成/受控动作|
|balance_after|DECIMAL(18,3)|是|服务端生成/受控动作|
|occurred_at|DATETIME|是|服务端生成/受控动作|
|operator_id|BIGINT|是|授权关联/服务端校验|

## seed_task (P0)
责任域：协同；流程：F02-F09。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|biz_type|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|biz_id|BIGINT|是|授权关联/服务端校验|
|action|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|candidate_role|VARCHAR(64)|是|责任岗位录入或业务计算，提交后受状态约束|
|candidate_dept_id|BIGINT|否|授权关联/服务端校验|
|assignee_id|BIGINT|否|授权关联/服务端校验|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|source_event_id|BIGINT|是|服务端生成/受控动作|
|claimed_at|DATETIME|否|服务端生成/受控动作|
|completed_at|DATETIME|否|服务端生成/受控动作|

## seed_state_history (P0)
责任域：协同；流程：F01-F12。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|biz_type|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|biz_id|BIGINT|是|授权关联/服务端校验|
|action|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|from_status|VARCHAR(32)|否|责任岗位录入或业务计算，提交后受状态约束|
|to_status|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|actor_id|BIGINT|是|授权关联/服务端校验|
|reason|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|occurred_at|DATETIME|是|服务端生成/受控动作|

## seed_approval (P0)
责任域：协同；流程：F03 F07。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|biz_type|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|biz_id|BIGINT|是|授权关联/服务端校验|
|submission_revision|INT|是|责任岗位录入或业务计算，提交后受状态约束|
|submitter_id|BIGINT|是|授权关联/服务端校验|
|reviewer_id|BIGINT|是|授权关联/服务端校验|
|decision|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|reason|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|reviewed_at|DATETIME|是|服务端生成/受控动作|

## seed_idempotency (P0)
责任域：协同；流程：F01-F12。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|action|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|request_key|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|request_hash|VARCHAR(64)|是|服务端生成/受控动作|
|actor_id|BIGINT|是|授权关联/服务端校验|
|result_ref|VARCHAR(255)|是|服务端生成/受控动作|
|created_at|DATETIME|是|服务端生成/受控动作|

## seed_customer (P1)
责任域：销售；流程：F10。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|code|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|name|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|address|VARCHAR(255)|是|责任岗位录入或业务计算，提交后受状态约束|
|contact|VARCHAR(128)|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_sales_order (P1)
责任域：销售；流程：F10。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|order_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|customer_id|BIGINT|是|授权关联/服务端校验|
|owner_id|BIGINT|是|授权关联/服务端校验|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_sales_order_item (P1)
责任域：销售；流程：F10。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|order_id|BIGINT|是|授权关联/服务端校验|
|variety_id|BIGINT|是|授权关联/服务端校验|
|qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|unit|VARCHAR(16)|是|责任岗位录入或业务计算，提交后受状态约束|

## seed_stock_reservation (P1)
责任域：仓储；流程：F10 F11。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|order_item_id|BIGINT|是|授权关联/服务端校验|
|lot_id|BIGINT|是|授权关联/服务端校验|
|qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_shipment_item (P1)
责任域：仓储；流程：F11。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|shipment_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|order_item_id|BIGINT|是|授权关联/服务端校验|
|reservation_id|BIGINT|是|授权关联/服务端校验|
|lot_id|BIGINT|是|授权关联/服务端校验|
|qty|DECIMAL(18,3)|是|责任岗位录入或业务计算，提交后受状态约束|
|shipped_at|DATETIME|是|责任岗位录入或业务计算，提交后受状态约束|

## seed_customer_feedback (P1)
责任域：客服；流程：F12。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|customer_id|BIGINT|是|授权关联/服务端校验|
|order_id|BIGINT|否|授权关联/服务端校验|
|shipment_item_id|BIGINT|否|授权关联/服务端校验|
|description|TEXT|是|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|owner_id|BIGINT|是|授权关联/服务端校验|

## seed_trial (P1)
责任域：研发；流程：R07。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|variety_id|BIGINT|是|授权关联/服务端校验|
|trial_no|VARCHAR(64)|是|服务端编号（样本号由质检登记）|
|site_id|BIGINT|否|授权关联/服务端校验|
|observations|TEXT|是|责任岗位录入或业务计算，提交后受状态约束|
|conclusion|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|

## seed_ai_execution (B8)
责任域：AI；流程：R08。
|字段|类型|提交必填|来源/编辑规则|
|---|---|---|---|
|biz_type|VARCHAR(32)|是|责任岗位录入或业务计算，提交后受状态约束|
|biz_id|BIGINT|是|授权关联/服务端校验|
|input_snapshot|TEXT|是|责任岗位录入或业务计算，提交后受状态约束|
|model|VARCHAR(128)|是|责任岗位录入或业务计算，提交后受状态约束|
|output_json|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|evidence_json|TEXT|否|责任岗位录入或业务计算，提交后受状态约束|
|status|VARCHAR(32)|是|服务端生成/受控动作|
|reviewer_id|BIGINT|否|授权关联/服务端校验|
|review_result|VARCHAR(32)|否|责任岗位录入或业务计算，提交后受状态约束|

## 关键关联与校验
计划→品种/基地；生产批次→计划；加工来源边→生产批次/加工批次，来源边组合唯一，累计投入不得超收获量，投入等于产出加损耗；损耗大于0须说明。报告→加工批次/标准版本；检测明细→报告/标准指标，指标必须属于该标准；报告批次+版本唯一，复检保留前版本。放行→报告及批次必须一致，累计有效放行不得超产出；入库→放行/仓库，累计不得超放行；库存批次按租户+仓库+加工批次+单位唯一，余额与流水事务一致，预占不超可售余额。订单明细→订单/品种；预占→订单明细/库存批次；出库→预占，累计不超预占。客诉至少关联订单或出库明细。审批不得自审，退回原因必填。任务来源事件+动作+业务对象唯一；幂等键租户+动作+请求键唯一，校验请求人和参数哈希。多来源加工在B2允许，但兼容条件未核验，P0暂限同品种同单位；B4/B5须明确是否启用。标准阈值不在本文件虚构。附件引用现有文件服务待审计。AI输出不写业务状态。
## 未完成
逐字段中文标签、精确默认值及状态编辑矩阵需在B4/B5结合真实schema完善；本文件不代表物理表已建成。现有框架表、迁移和索引未审计。
