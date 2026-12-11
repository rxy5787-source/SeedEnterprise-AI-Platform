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
