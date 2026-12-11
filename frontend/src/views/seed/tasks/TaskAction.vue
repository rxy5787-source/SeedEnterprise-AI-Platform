<template>
 <el-form v-if="supported" label-position="top" :disabled="saving" @submit.prevent>
  <h3>办理任务</h3>
  <el-form-item v-if="choices.length" label="处理决定"><el-select v-model="decision"><el-option v-for="c in choices" :key="c" :value="c" :label="labels[c]"/></el-select></el-form-item>
  <el-form-item v-if="choices.length" label="处理意见"><el-input v-model="reason" type="textarea" maxlength="1000"/></el-form-item>
  <template v-if="task.action==='harvest:complete'">
   <el-form-item label="收获批次编号"><el-input v-model="batchNo" maxlength="64"/></el-form-item>
   <el-form-item label="收获数量（kg）"><el-input v-model="quantity"/></el-form-item>
   <el-form-item label="收获日期"><el-date-picker v-model="harvestDate" :disabled-date="futureDate" value-format="YYYY-MM-DD"/></el-form-item>
   <el-card shadow="never" class="mb-4">
    <h3>AI批量生成田间记录</h3>
    <el-input v-model="aiText" type="textarea" :rows="4" maxlength="8000" placeholder="描述实际农事活动及明确发生时间"/>
    <el-button :loading="aiLoading" :disabled="!aiText.trim()||saving" @click="generateRecords">生成并追加记录</el-button>
    <el-alert v-if="aiNotice" :title="aiNotice" type="info" :closable="false"/>
    <el-button v-if="usageId||assistantExecutionId" :disabled="saving||aiLoading" @click="discardDraft">放弃并移除AI记录</el-button>
    <el-checkbox v-if="aiApplied" v-model="aiConfirmed">已逐条核实AI生成的记录</el-checkbox>
   </el-card>
   <div v-for="(f,i) in records" :key="i">
    <el-input v-model="f.recordType" placeholder="田间记录类型" maxlength="32"/>
    <el-date-picker v-model="f.occurredAt" type="datetime" :disabled-date="futureDate" value-format="YYYY-MM-DDTHH:mm:ss"/>
    <el-input v-model="f.description" type="textarea" placeholder="实际生产活动" maxlength="4000"/>
    <el-button link @click="records.splice(i,1)">移除</el-button>
   </div>
   <el-button :disabled="records.length>=200" @click="records.push(blank())">添加田间记录</el-button>
  </template>
  <el-form-item v-if="task.action==='exception:handle'" label="处置方案"><el-input v-model="disposition" type="textarea" maxlength="4000"/></el-form-item>
  <el-form-item v-if="deptField" label="后续处理部门"><DepartmentSelect v-model="dept" :initiating-action="a" :target-action="routeTarget"/></el-form-item>
  <el-alert v-if="error" :title="error" type="warning" :closable="false"/>
  <el-button type="primary" :loading="saving" :disabled="saving||task.status!=='CLAIMED'||aiLoading||(aiApplied&&!aiConfirmed)||(!!deptField&&!dept)" @click="save">提交处理结果</el-button>
 </el-form>
</template>
<script setup lang="ts">
import DepartmentSelect from '../DepartmentSelect.vue'
import {useDraftUsage} from '../draftUsage'
import request from '@/config/axios'
import type {AssistantDraft} from '../assistantHandoff'
import {ref,computed,watch,onBeforeUnmount,onMounted} from 'vue'
import {businessWrite} from '@/api/seed/business'
import type {SeedTask,BusinessRow} from '@/api/seed/business'
const props=defineProps<{task:SeedTask;detail:BusinessRow;assistantDraft?:AssistantDraft}>()
const emit=defineEmits<{(e:'completed',result:{nextAction:string;departmentId:string}):void}>()
const decision=ref(''),reason=ref(''),dept=ref(''),batchNo=ref(''),quantity=ref(''),harvestDate=ref(''),disposition=ref('')
const today=()=>new Intl.DateTimeFormat('sv-SE',{timeZone:'Asia/Shanghai'}).format(new Date())
const futureDate=(d:Date)=>new Intl.DateTimeFormat('sv-SE',{timeZone:'Asia/Shanghai'}).format(d)>today()
const blank=()=>({recordType:'',occurredAt:'',description:''})
const records=ref([blank()]),saving=ref(false),error=ref('')
const a=computed(()=>props.task.action)
const supported=computed(()=>['plan:review','harvest:complete','report:review','exception:handle','exception:decide'].includes(a.value))
const labels:Record<string,string>={approve:'通过',return:'退回',reject:'不合格隔离',retest:'重新检验',terminate:'终止批次'}
const choices=computed(()=>a.value==='plan:review'?['approve','return']:a.value==='report:review'?['return',...(props.detail.rule_result==='PASS'?['approve']:props.detail.rule_result==='FAIL'?['reject']:[])]:a.value==='exception:decide'?['retest','terminate']:[])
const routeTarget=computed(()=>a.value==='harvest:complete'?'processing:complete':a.value==='report:review'?(decision.value==='approve'?'receipt:confirm':decision.value==='reject'?'exception:handle':decision.value==='return'?'report:submit':''):a.value==='exception:handle'?'exception:decide':a.value==='exception:decide'&&decision.value==='retest'?'report:submit':'')
const deptField=computed(()=>a.value==='harvest:complete'?'processingDeptId':a.value==='report:review'?'nextDeptId':a.value==='exception:handle'?'reviewerDeptId':a.value==='exception:decide'&&decision.value==='retest'?'qualityDeptId':'')
let openedAt=performance.now(),usedAI=false
const usage=useDraftUsage()
const usageId=usage.executionId
const assistantExecutionId=ref('')
const aiText=ref(''),aiNotice=ref(''),aiLoading=ref(false),aiApplied=ref(false),aiConfirmed=ref(false)
let aiToken=0
watch(routeTarget,()=>{dept.value=''})
watch(records,()=>{if(aiApplied.value)aiConfirmed.value=false},{deep:true})
watch(()=>props.task.id,()=>{openedAt=performance.now();decision.value='';reason.value='';dept.value='';batchNo.value='';quantity.value='';harvestDate.value='';disposition.value='';error.value='';usedAI=false;usage.reset();assistantExecutionId.value='';tracked=[];aiToken++;aiLoading.value=false;aiApplied.value=false;aiConfirmed.value=false;aiText.value='';aiNotice.value='';records.value=[blank()]})
onBeforeUnmount(()=>{aiToken++})
type FieldRow=ReturnType<typeof blank>
let tracked:{row:FieldRow;index:number;original:FieldRow}[]=[]
function finalFields(){const out:Record<string,string>={};for(const t of tracked){const row=records.value.find(r=>r===t.row);for(const k of ['recordType','occurredAt','description'] as const)if(t.original[k])out[t.index+':'+k]=row?.[k]??''}return out}
async function discardDraft(){try{if(usageId.value)await usage.report('DISCARDED');assistantExecutionId.value='';records.value=records.value.filter(r=>!tracked.some(t=>t.row===r));tracked=[];if(!records.value.length)records.value=[blank()];aiApplied.value=false;aiConfirmed.value=false}catch{aiNotice.value='反馈失败，请重试'}}
async function generateRecords(){
 if(usageId.value||assistantExecutionId.value){aiNotice.value='请先提交或放弃当前AI草稿';return}
 if(aiLoading.value||props.task.status!=='CLAIMED'||a.value!=='harvest:complete')return
 const token=++aiToken,initial=JSON.stringify(records.value)
 aiLoading.value=true;aiNotice.value=''
 try{
  const draft=await request.post<{executionId:string;fields:{records?:Record<string,unknown>[]};missing:string[];issues:string[]}>({url:'/seed/plans/'+props.task.biz_id+'/field-records/ai-draft',data:{taskId:props.task.id,text:aiText.value}})
  if(token!==aiToken)return
  if(initial!==JSON.stringify(records.value)){aiNotice.value='记录已修改，请重新生成。';return}
  applyDraft(draft)
 }catch{if(token===aiToken)aiNotice.value='AI暂不可用，可手动填写。'}
 finally{if(token===aiToken)aiLoading.value=false}
}
function applyDraft(draft:AssistantDraft){
  const rows=draft.fields?.records
  if(!Array.isArray(rows)||!rows.length){aiNotice.value='未提取到记录，请补充描述。';return}
  const existing=records.value.filter(r=>r.recordType||r.occurredAt||r.description)
  if(existing.length+rows.length>200){aiNotice.value='记录总数不能超过200条';return}
  records.value=[...existing,...rows.map((r:Record<string,unknown>)=>({recordType:typeof r.recordType==='string'?r.recordType:'',occurredAt:typeof r.occurredAt==='string'?r.occurredAt:'',description:typeof r.description==='string'?r.description:''}))]
  tracked=records.value.slice(existing.length).map((row,index)=>({row,index,original:{...row}}))
  const baseline:Record<string,string>={}
  for(const t of tracked)for(const k of ['recordType','occurredAt','description'] as const)if(t.original[k])baseline[t.index+':'+k]=t.original[k]
  if(Object.keys(baseline).length)usedAI=true
  assistantExecutionId.value=draft.draftExecutionId||''
  usage.capture(draft.executionId,baseline)
  aiApplied.value=true;aiConfirmed.value=false
  const similar=records.value.flatMap((r,i)=>records.value.slice(0,i).some(q=>q.occurredAt.slice(0,10)===r.occurredAt.slice(0,10)&&!!r.occurredAt&&q.recordType.trim()===r.recordType.trim())?['第'+(i+1)+'条与前面记录同日同类型，请核实是否重复']:[])
  const warnings=records.value.flatMap((r,i)=>[!r.description.trim()?'第'+(i+1)+'条缺少活动描述':'',!r.occurredAt?'第'+(i+1)+'条缺少时间':r.occurredAt.slice(0,10)>today()?'第'+(i+1)+'条为未来日期':''].filter(Boolean))
  aiNotice.value=['已追加 '+rows.length+' 条，请核实实际活动及时间。',...warnings,...similar,...(draft.missing||[]),...(draft.issues||[])].join('；')
}
onMounted(()=>{if(a.value==='harvest:complete'&&props.task.status==='CLAIMED'&&props.assistantDraft)applyDraft(props.assistantDraft)})
let previous='',key='',completedTask=''
watch(()=>props.task.id,()=>{previous='';key='';completedTask=''})
async function save(){
 if(saving.value||completedTask===props.task.id||aiLoading.value||(aiApplied.value&&!aiConfirmed.value))return
 error.value=''
 const t=props.task,d=decision.value
 if(reason.value.trim().length>1000||disposition.value.trim().length>4000){error.value='处理意见或处置方案超过长度限制';return}
 if(t.status!=='CLAIMED'||props.detail.version===undefined||(choices.value.length&&!choices.value.includes(d))||(['return','reject','retest','terminate'].includes(d)&&!reason.value.trim())||(deptField.value&&!/^[1-9]\d*$/.test(dept.value))){error.value='请检查决定、处理意见、部门和业务版本';return}
 const data:Record<string,unknown>={expectedVersion:props.detail.version,taskId:t.id,taskVersion:t.version}
 let path=''
 switch(a.value){
 case 'plan:review':path='plans/'+t.biz_id+'/review';Object.assign(data,{decision:d,reason:reason.value});break
 case 'report:review':path='reports/'+t.biz_id+'/review';Object.assign(data,{decision:d,reason:reason.value});break
 case 'exception:handle':if(!disposition.value.trim()){error.value='请填写处置方案';return}path='exceptions/'+t.biz_id+'/handle';data.disposition=disposition.value;break
 case 'exception:decide':path='exceptions/'+t.biz_id+'/decide';Object.assign(data,{decision:d,reason:reason.value,qualityDeptId:'0'});break
 case 'harvest:complete':
  if(!batchNo.value.trim()||batchNo.value.trim().length>64||records.value.length>200||!/^\d{1,15}(\.\d{1,3})?$/.test(quantity.value)||Number(quantity.value)<=0||!harvestDate.value||harvestDate.value>today()||!records.value.length||records.value.some(r=>!r.recordType.trim()||!r.occurredAt||r.occurredAt.slice(0,10)>harvestDate.value||!r.description.trim())){error.value='请检查批次编号、正数收获数量、非未来收获日期，以及每条田间记录的类型、时间和实际活动描述；记录日期不得晚于收获日期';return}
  const signatures=records.value.map(r=>JSON.stringify([r.recordType.trim(),r.occurredAt,r.description.trim()]));if(new Set(signatures).size!==signatures.length){error.value='存在完全重复的田间记录，请移除后再提交';return}
  path='plans/'+t.biz_id+'/harvest';Object.assign(data,{batchNo:batchNo.value.trim(),quantity:quantity.value,harvestDate:harvestDate.value,fieldRecords:records.value});if(assistantExecutionId.value){data.draftExecutionId=assistantExecutionId.value;data.draftRowMapping=tracked.map(t=>records.value.findIndex(row=>row===t.row))}break
 default:return
 }
 if(deptField.value)data[deptField.value]=dept.value
 const payload=JSON.stringify([path,data]);if(payload!==previous){previous=payload;key=crypto.randomUUID()}
 const nextAction=routeTarget.value,departmentId=dept.value
 saving.value=true
 try{const final=finalFields();const recordId=await businessWrite(path,data,key);completedTask=t.id;if(t.action==='harvest:complete'){await recordTiming(recordId)}try{await usage.report('CONFIRMED',final)}catch{console.warn('AI usage feedback unavailable')}emit('completed',{nextAction,departmentId})}catch{error.value='提交失败，请检查权限及版本；相同内容重试沿用请求编号。'}finally{saving.value=false}
}
async function recordTiming(recordId:string){
 const elapsedMs=Math.round(performance.now()-openedAt)
 if(elapsedMs<1||elapsedMs>3600000)return
 try{await request.post({url:'/seed/operation-timing/harvest',data:{recordId,mode:usedAI?'AI_ASSISTED':'MANUAL',elapsedMs}})}catch{console.warn('Operation timing unavailable')}
}
</script>
