# B6 API、事务与模块联动
候选契约，未实现。依据 B5、V001、V002。统一 /admin-api/seed 前缀，使用框架 CommonResult；所有ID以字符串传输防JS精度丢失，数量为十进制字符串，kg，拒绝超过3位小数；指标最多6位。服务端生成身份、状态、编号、审核结果。所有写操作需 Idempotency-Key，更新携带 expectedVersion；任务动作另带 taskId/taskVersion。以下路径相对于前缀。
|方法与路径|输入（业务字段）|权限/输出|
|---|---|---|
|POST /varieties|name,crop,parentSource,registrationNo|variety:write；DRAFT ID|
|POST /varieties/{id}/activate|expectedVersion|variety:activate；ACTIVE|
|POST /varieties/{id}/disable|expectedVersion|variety:activate；DISABLED|
|POST /sites|name,address,area,areaUnit|site:write；基地ID|
|POST /warehouses|name,address|warehouse:write；仓库ID|
|POST /standards|code,name,crop,sourceRef,effectiveDate,expiryDate,items|standard:write；新版本ID|
|POST /standards/{id}/activate|expectedVersion|standard:activate；ACTIVE|
|POST /plans|varietyId,siteId,plannedQty,startDate,endDate|plan:write；DRAFT ID|
|PUT /plans/{id}|同创建字段,expectedVersion|plan:write；更新草稿或退回|
|POST /plans/{id}/submit|expectedVersion,taskId/taskVersion（退回重提）|plan:submit；快照及审核任务|
|POST /plans/{id}/review|decision,reason,expectedVersion,taskId,taskVersion|plan:review；审批及下一任务|
|POST /plans/{id}/harvest|harvestQty,harvestDate,fieldRecords,expectedVersion,taskId,taskVersion|harvest:complete；生产批次及加工任务|
|POST /production-batches/{id}/process|inputQty,outputQty,lossQty,lossReason,packageSpec,processedAt,expectedVersion,taskId,taskVersion|processing:complete；加工批次及检测任务或终止|
|POST /processing-batches/{id}/reports|standardId,sampleNo,testedAt,items,expectedVersion,taskId,taskVersion|report:submit；报告版本及审核任务|
|POST /reports/{id}/review|decision,reason,expectedVersion,taskId,taskVersion|report:review；放行或异常/修改任务|
|POST /exceptions/{id}/handle|disposition,expectedVersion,taskId,taskVersion|exception:handle；处置人及决策任务|
|POST /exceptions/{id}/decide|decision,reason,expectedVersion,taskId,taskVersion|exception:decide；复检或终止|
|POST /releases/{id}/receipts|warehouseId,qty,expectedVersion,taskId,taskVersion|receipt:confirm；入库单及剩余量|
|POST /tasks/{id}/claim|expectedVersion|候选权限；领取|
|POST /tasks/{id}/assign|assigneeId,reason,expectedVersion|task:assign；核验候选人后绑定|
|POST /tasks/{id}/transfer|reason,expectedVersion|task:transfer；重新开放|
GET /tasks/page?scope=mine|available|done, GET /{resource}/page, GET /{resource}/{id}, GET /trace/{batchId}?type=production|processing。资源仅白名单；列表和详情使用同一授权谓词，分页上限100，排序白名单。任务详情只返回必要上游投影。读取权限及字段映射在B9接入实际框架时验证。写响应 data={id,status,version,relatedIds}，不得返回未经授权下游详情。错误业务码暂定符号：INVALID_INPUT, FORBIDDEN, NOT_FOUND, STATE_CONFLICT, VERSION_CONFLICT, TASK_CONFLICT, QUANTITY_EXCEEDED, IDEMPOTENCY_CONFLICT, STANDARD_INVALID；B9映射框架数字码。跨租户对象统一不可见。
## 事务
先认证及角色检查，再在事务内以唯一幂等键占位（result_ref 暂空字符串，仅未提交事务内可见）；重复键等待首事务完成后重新授权并校验actor/hash，返回已提交结果或冲突。失败回滚占位。锁顺序：幂等行→计划→生产批次→加工批次→报告→异常→放行→仓库→库存批次→任务（同类ID升序）；先非锁定读取定位关联，锁后重读校验，不逆序加锁。领取/转派只锁任务，不反向锁业务；业务操作锁任务后再次验证候选权限。库存首次创建用唯一键保护，仓库行串行化同仓入库；死锁有限重试整个事务且沿用幂等键。业务写、历史、审批、任务及幂等结果同一事务提交。外部AI、通知不在事务内；P0工作台查询持久化待办，无外部推送承诺。
## 联动
计划提交保存V002快照，审批读取提交人；收获原子创建批次和田间记录；加工锁来源计算累计投入，剩余量>0生成下一加工任务，零产出写TERMINATED及原因不生成质检任务；报告锁加工批次分配版本，验证标准有效日期、作物、指标归属及单位，确定性规则计算；审核通过仅一次全量放行，拒绝则隔离；异常处置记录handler_id，独立决策；入库锁放行和仓库，重算累计入库，更新余额和流水，部分入库保留任务，全部入库关闭。无候选人任务保持OPEN且不可被无权限者领取；调度只能指派合格候选人。任务候选部门由服务端配置映射，未配置不自动扩大范围。
## 待验证
V002补充快照、处置人、索引、一次收获/放行约束及终止原因。未执行SQL；真实角色映射、标准适用性、框架数据权限、错误码、锁并发测试待B9/B10。P0不支持销售、多来源合并、召回、附件下载或通用删除。B7按上述接口设计表单与工作台。
