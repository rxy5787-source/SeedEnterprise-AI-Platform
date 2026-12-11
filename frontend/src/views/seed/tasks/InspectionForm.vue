<template>
 <el-form label-position="top" v-loading="loading">
  <h3>质量检测录入</h3>
  <el-alert v-if="pendingDraft" title="已接收AI草稿，请先选择实际适用的检验标准，再匹配指标及单位。" type="info" :closable="false"/>
  <el-form-item label="检验标准"><el-select v-model="standardId" :disabled="saving||aiLoading||documentLoading" filterable @change="selectStandard"><el-option v-for="s in standards" :key="String(s.id)" :value="String(s.id)" :label="String(s.name)+' / '+String(s.crop)+' / V'+String(s.revision)"/></el-select></el-form-item>
  <el-form-item label="报告编号"><el-input v-model="reportNo" maxlength="64"/></el-form-item>
  <el-form-item label="样品编号"><el-input v-model="sampleNo" maxlength="64"/></el-form-item>
  <el-form-item label="检测时间"><el-date-picker v-model="testedAt" type="datetime" value-format="YYYY-MM-DDTHH:mm:ss"/></el-form-item>
  <el-card shadow="never" class="mb-4">
   <h3>AI检测报告填表</h3>
   <input type="file" accept=".txt,.csv,.tsv,.xlsx,.docx,.pdf,.png,.jpg,.jpeg" :disabled="documentLoading||aiLoading||saving" @change="readTextFile"/>
   <el-input v-model="aiText" type="textarea" :rows="5" maxlength="8000" placeholder="粘贴检测报告原文，或导入Excel、Word、PDF、图片及文本文件"/>
   <el-button :loading="aiLoading" :disabled="!aiText.trim()||!metrics.length||loading||saving||documentLoading" @click="generate">提取并填充检测数据</el-button>
   <el-alert v-if="aiNotice" :title="aiNotice" type="info" :closable="false"/>
   <el-checkbox v-if="aiApplied" v-model="aiConfirmed">已对照原始报告核实全部字段</el-checkbox>
  </el-card>
  <el-table :data="metrics">
   <el-table-column prop="name" label="检测指标"/>
   <el-table-column prop="unit" label="单位"/>
   <el-table-column prop="range" label="标准范围"/>
   <el-table-column label="实测值"><template #default="{row}"><el-input v-model="row.value" :placeholder="row.required?'必填':'选填'"/></template></el-table-column>
  </el-table>
  <el-alert v-if="missingFields.length" :title="'提交前待补充：'+missingFields.join('、')" type="info" :closable="false"/>
  <el-form-item label="审核部门"><DepartmentSelect v-model="department" initiating-action="report:submit" target-action="report:review"/></el-form-item>
  <el-alert v-if="error" :title="error" type="warning" :closable="false"/>
  <el-button type="primary" :loading="saving" :disabled="loading||!metrics.length||aiLoading||documentLoading||(aiApplied&&!aiConfirmed)" @click="save">提交检验报告</el-button>
 </el-form>
</template>
<script setup lang="ts">
import DepartmentSelect from '../DepartmentSelect.vue'
import type {AssistantDraft} from '../assistantHandoff'
import {nextTick} from 'vue'
import {useDraftUsage} from '../draftUsage'
import request from '@/config/axios'
import {ref,computed,onMounted,onBeforeUnmount,watch} from 'vue'
import {businessPage,businessDetail,businessWrite} from '@/api/seed/business'
import type {SeedTask,BusinessRow} from '@/api/seed/business'
const props=defineProps<{task:SeedTask;detail:BusinessRow;assistantDraft?:AssistantDraft}>()
const emit=defineEmits<{(e:'completed',result:{nextAction:string;departmentId:string}):void}>()
const standards=ref<BusinessRow[]>([]),standardId=ref(''),reportNo=ref(''),sampleNo=ref(''),testedAt=ref(''),department=ref('')
const metrics=ref<{id:string;code:string;name:string;unit:string;range:string;required:boolean;value:string}[]>([])
const loading=ref(false),saving=ref(false),error=ref('')
let generation=0,previous='',key='',aiToken=0
let openedAt=performance.now(),usedAI=false
const usage=useDraftUsage()
const assistantExecutionId=ref('')
const aiText=ref(''),aiNotice=ref(''),aiLoading=ref(false),aiApplied=ref(false),aiConfirmed=ref(false)
watch([metrics,reportNo,sampleNo,testedAt],()=>{if(aiApplied.value)aiConfirmed.value=false},{deep:true})
watch(standardId,()=>{if(aiApplied.value){reportNo.value='';sampleNo.value='';testedAt.value='';aiNotice.value='检验标准已切换，请重新提取或手动填写。'}assistantExecutionId.value='';usage.reset();aiToken++;aiLoading.value=false;aiApplied.value=false;aiConfirmed.value=false})
const documentLoading=ref(false)
const missingFields=computed(()=>[...(!standardId.value?['检验标准']:[]),...(!reportNo.value.trim()?['报告编号']:[]),...(!sampleNo.value.trim()?['样品编号']:[]),...(!testedAt.value?['检测时间']:[]),...metrics.value.filter(m=>m.required&&!m.value.trim()).map(m=>m.name),...(!department.value?['审核部门']:[])])
function finalFields(){return {reportNo:reportNo.value,sampleNo:sampleNo.value,testedAt:testedAt.value,...Object.fromEntries(metrics.value.map(m=>['metric:'+m.id,m.value.trim()]))}}
async function readTextFile(event:Event){
 const input=event.target as HTMLInputElement
 const file=input.files?.[0];input.value=''
 if(!file||documentLoading.value)return
 if(/\.(xlsx|docx|pdf|png|jpg|jpeg)$/i.test(file.name)){
  if(file.size>8*1024*1024){aiNotice.value='文件不能超过8MB';return}
  const token=++aiToken,original=aiText.value;documentLoading.value=true
  try{const data=new FormData();data.append('file',file);data.append('taskId',props.task.id);const result=await request.post<{text:string}>({url:'/seed/processing-batches/'+props.task.biz_id+'/inspection/document',data,headers:{'Content-Type':'multipart/form-data'}});if(token!==aiToken)return;if(aiText.value!==original){aiNotice.value='原文已修改，请重新导入。';return}if(typeof result.text!=='string'||result.text.length>8000)throw Error();aiText.value=result.text;aiNotice.value='已提取文档内容及来源位置，请核对原件后生成表格。'}catch{if(token===aiToken)aiNotice.value='解析失败：请检查文件格式、大小、扫描件及本地解析服务。'}finally{documentLoading.value=false}
  return
 }
 if(!/\.(txt|csv|tsv)$/i.test(file.name)||file.size>32768){aiNotice.value='仅支持32KB以内的UTF-8文本、CSV、TSV文件';return}
 const token=++aiToken,original=aiText.value;documentLoading.value=true
 try{const text=new TextDecoder('utf-8',{fatal:true}).decode(await file.arrayBuffer());if(token!==aiToken)return;if(aiText.value!==original){aiNotice.value='原文已修改，请重新导入。';return}if(text.length>8000)throw Error();aiText.value=text;aiNotice.value='已读取原文，请确认内容完整后提取。'}
 catch{if(token===aiToken)aiNotice.value='文件编码不支持或文本超过8000字符，请转换为UTF-8或分段处理。'}finally{documentLoading.value=false}
}
async function generate(){
 if(aiLoading.value||loading.value||saving.value||documentLoading.value||!aiText.value.trim()||!metrics.value.length)return
 const token=++aiToken
 const snapshot=()=>JSON.stringify([standardId.value,metrics.value,reportNo.value,sampleNo.value,testedAt.value])
 const initial=snapshot()
 aiLoading.value=true;aiNotice.value=''
 try{
  const draft=await request.post<{executionId:string;fields:{reportNo?:string;sampleNo?:string;testedAt?:string;measurements?:{name:string;value:string;unit:string}[]};missing:string[];issues:string[]}>({url:'/seed/processing-batches/'+props.task.biz_id+'/inspection/ai-draft',data:{taskId:props.task.id,text:aiText.value}})
  if(token!==aiToken)return
  if(snapshot()!==initial){aiNotice.value='表单已修改，请重新提取。';return}
  applyDraft(draft)
 }catch{if(token===aiToken)aiNotice.value='AI暂不可用，可手动录入。'}
 finally{if(token===aiToken)aiLoading.value=false}
}
function applyDraft(draft:AssistantDraft){
  const f=draft.fields as {reportNo?:string;sampleNo?:string;testedAt?:string;measurements?:{name:string;value:string;unit:string}[]},notes:string[]=[],baseline:Record<string,string>={}
  if(typeof f.reportNo==='string'&&f.reportNo.trim()){reportNo.value=f.reportNo;baseline.reportNo=f.reportNo}
  if(typeof f.sampleNo==='string'&&f.sampleNo.trim()){sampleNo.value=f.sampleNo;baseline.sampleNo=f.sampleNo}
  if(typeof f.testedAt==='string'&&f.testedAt.trim()){testedAt.value=f.testedAt;baseline.testedAt=f.testedAt}
  const matched=new Map<string,string[]>()
  for(const m of f.measurements||[]){
   const candidates=metrics.value.filter(x=>(x.name===m.name||x.code===m.name)&&x.unit===m.unit)
   if(candidates.length!==1){notes.push('未唯一匹配指标或单位：'+m.name);continue}
   const id=candidates[0].id;matched.set(id,[...(matched.get(id)||[]),m.value])
  }
  let count=0
  for(const m of metrics.value){const values=matched.get(m.id);if(!values)continue;if(new Set(values).size!==1){notes.push('实测值冲突：'+m.name);continue}m.value=values[0];baseline['metric:'+m.id]=m.value.trim();count++}
  assistantExecutionId.value=Object.keys(baseline).length?draft.draftExecutionId||'':'';if(Object.keys(baseline).length)usedAI=true;usage.capture(draft.executionId,baseline);aiApplied.value=Object.keys(baseline).length>0;aiConfirmed.value=false
  aiNotice.value=['已填充 '+count+' 项实测指标，请对照原文核实。',...notes,...(draft.missing||[]),...(draft.issues||[])].join('；')
}
const pendingDraft=ref<AssistantDraft|undefined>(props.assistantDraft)
async function load(){
 loading.value=true
 try{let before:string|undefined;const all:BusinessRow[]=[];for(let i=0;i<50;i++){const p=await businessPage('standards',before);all.push(...p.items.filter(s=>s.status==='ACTIVE'));if(!p.nextCursor)break;before=p.nextCursor}standards.value=all}
 catch{error.value='无法读取检验标准'}finally{loading.value=false}
}
async function selectStandard(){
 const token=++generation;metrics.value=[];error.value='';loading.value=true
 try{const d=await businessDetail('standards',standardId.value);if(token!==generation)return;if(d.status!=='ACTIVE'||!Array.isArray(d.items))throw new Error('invalid standard');metrics.value=(d.items as BusinessRow[]).map(i=>({id:String(i.id),code:String(i.metric_code),name:String(i.metric_name),unit:String(i.unit),range:String(i.min_value??'不限')+' ～ '+String(i.max_value??'不限'),required:i.required===true||String(i.required)==='1',value:''}));await nextTick();if(token===generation&&pendingDraft.value){const draft=pendingDraft.value;pendingDraft.value=undefined;applyDraft(draft)}}
 catch{if(token===generation)error.value='标准指标读取失败'}finally{if(token===generation)loading.value=false}
}
async function save(){
 if(saving.value||loading.value||aiLoading.value||documentLoading.value||(aiApplied.value&&!aiConfirmed.value))return
 error.value=''
 const decimal=/^-?\d{1,12}(\.\d{1,6})?$/
 if(props.task.status!=='CLAIMED'||props.detail.version===undefined||!standardId.value||!reportNo.value.trim()||!sampleNo.value.trim()||!testedAt.value||!(/^[1-9]\d*$/.test(department.value))||!metrics.value.length||metrics.value.some(m=>(m.required&&!m.value.trim())||(m.value.trim()&&!decimal.test(m.value.trim())))){error.value='请检查报告信息、必检指标、实测值及审核部门';return}
 const data={...(assistantExecutionId.value?{draftExecutionId:assistantExecutionId.value}:{}),expectedVersion:props.detail.version,taskId:props.task.id,taskVersion:props.task.version,standardId:standardId.value,reportNo:reportNo.value,sampleNo:sampleNo.value,testedAt:testedAt.value,reviewerDeptId:department.value,items:metrics.value.filter(m=>m.value.trim()).map(m=>({standardItemId:m.id,value:m.value.trim(),unit:m.unit}))}
 const payload=JSON.stringify(data);if(payload!==previous){previous=payload;key=crypto.randomUUID()}
 saving.value=true
 try{const final=finalFields();const recordId=await businessWrite('processing-batches/'+props.task.biz_id+'/reports',data,key);await recordTiming(recordId);try{await usage.report('CONFIRMED',final)}catch{console.warn('AI usage feedback unavailable')}emit('completed',{nextAction:'report:review',departmentId:data.reviewerDeptId})}catch{error.value='提交失败，请检查标准适用性、检测数据及任务版本。'}finally{saving.value=false}
}
onMounted(load)
onBeforeUnmount(()=>{generation++;aiToken++})
async function recordTiming(recordId:string){
 const elapsedMs=Math.round(performance.now()-openedAt)
 if(elapsedMs<1||elapsedMs>3600000)return
 try{await request.post({url:'/seed/operation-timing/inspection',data:{recordId,mode:usedAI?'AI_ASSISTED':'MANUAL',elapsedMs}})}catch{console.warn('Operation timing unavailable')}
}
</script>
