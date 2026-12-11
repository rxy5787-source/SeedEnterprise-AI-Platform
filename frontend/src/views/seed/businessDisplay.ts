const labels: Record<string,string> = {
 DRAFT:'草稿', ACTIVE:'已启用', AVAILABLE:'可用', PARTIAL:'部分完成',
 APPROVED:'已审核通过', PENDING_REVIEW:'待审核', RETURNED:'已退回',
 COMPLETED:'已完成', CLOSED:'已关闭', PASS:'合格', FAIL:'不合格',
 OPEN:'待处理', DONE:'已完成', HANDLED:'已处置', CLAIMED:'已领取', CANCELLED:'已取消', CONSUMED:'已耗尽', INACTIVE:'已停用'
}
export function displayBusinessValue(key:string,value:unknown):string {
 if(value===null||value===undefined||value==='')return '—'
 const raw=String(value)
 if(key==='status'||key==='rule_result')return labels[raw]||raw
 if(/(_at|_date)$/.test(key)&&/^\d{13}$/.test(raw)){
  return new Intl.DateTimeFormat('sv-SE',{timeZone:'Asia/Shanghai',year:'numeric',month:'2-digit',day:'2-digit',...(key.endsWith('_at')?{hour:'2-digit',minute:'2-digit',second:'2-digit'} as const:{})}).format(new Date(Number(raw)))
 }
 return raw
}

const fieldLabels:Record<string,string>={id:'内部记录编号',biz_id:'关联记录编号',plan_no:'计划编号',batch_no:'批次编号',report_no:'报告编号',sample_no:'样品编号',variety_name:'品种名称',site_name:'生产基地',variety_id:'品种记录编号',site_id:'基地记录编号',planned_qty:'计划产量',harvest_qty:'收获数量',harvest_date:'收获日期',start_date:'开始日期',end_date:'结束日期',status:'状态',unit:'单位',revision:'修订版本',version:'数据版本',code:'编码',name:'名称',crop:'适用作物',source_ref:'标准来源',effective_date:'生效日期',expiry_date:'失效日期',rule_result:'规则判定',reason:'原因',disposition:'处置方案',released_qty:'放行数量',released_at:'放行时间',remaining_qty:'剩余数量',tested_at:'检测时间',create_time:'创建时间',update_time:'更新时间',items:'明细'}
export function businessFieldLabel(key:string):string{return fieldLabels[key]||key}
