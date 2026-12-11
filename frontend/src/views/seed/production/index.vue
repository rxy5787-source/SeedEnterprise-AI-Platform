<template>
  <ContentWrap>
    <StatisticsPanel :allowed-kinds="['production']" class="mb-4"/>
    <h2>研发与生产管理</h2>
    <el-tabs v-model="resource" @tab-change="reload">
      <el-tab-pane v-for="t in tabs" :key="t.key" :name="t.key" :label="t.label" />
    </el-tabs>
    <el-button v-if="canCreate" type="primary" @click="open()">新增</el-button>
    <el-button @click="reload">刷新</el-button>
    <el-alert v-if="error" :title="error" type="error" :closable="false" />
    <el-table v-loading="loading" :data="rows" row-key="id">
      <el-table-column prop="id" label="编号" width="110" />
      <el-table-column v-for="c in columns[resource]" :key="c.key" :prop="c.key" :label="c.label" min-width="120"><template #default="{row}">{{ displayValue(c.key,row[c.key] ?? (c.key==='variety_name'?'未获取名称（ID '+row.variety_id+'）':c.key==='site_name'?'未获取名称（ID '+row.site_id+'）':'—')) }}</template></el-table-column>
      <el-table-column label="操作" min-width="160">
        <template #default="{row}">
          <el-button v-if="resource==='varieties' && row.status==='DRAFT' && can('seed_rd_operator','variety:activate')" link type="primary" @click="activate(row)">启用</el-button>
          <template v-if="resource==='plans' && ['DRAFT','RETURNED'].includes(row.status)">
            <el-button v-if="canCreate" link type="primary" @click="open(row)">编辑</el-button>
            <el-button v-if="can('seed_production_operator','plan:submit')" link type="primary" @click="submit(row)">提交审批</el-button>
          </template>
        </template>
      </el-table-column>
    </el-table>
    <el-button v-if="cursor" :loading="loading" @click="load(true)">加载更多</el-button>
    <el-dialog v-model="detailVisible" title="生产计划详情" width="min(650px,95%)">
      <el-descriptions v-if="detail" :column="1" border>
        <el-descriptions-item v-for="c in columns.plans" :key="c.key" :label="c.label">{{ displayValue(c.key,detail[c.key] ?? "—") }}</el-descriptions-item>
      </el-descriptions>
      <template #footer><el-button @click="detailVisible=false">关闭</el-button><el-button v-if="detail && canCreate && ['DRAFT','RETURNED'].includes(String(detail.status))" type="primary" @click="editDetail">编辑计划</el-button></template>
    </el-dialog>
    <el-dialog v-model="submitVisible" title="提交生产计划审批" width="min(500px,95%)" :close-on-click-modal="false">
 <DepartmentSelect v-if="submitVisible" v-model="reviewDept" initiating-action="plan:submit" target-action="plan:review"/>
 <template #footer><el-button :disabled="submitting" @click="submitVisible=false">取消</el-button><el-button type="primary" :loading="submitting" :disabled="!reviewDept" @click="confirmSubmit">确认提交</el-button></template>
 </el-dialog>
 <el-dialog v-model="visible" :title="editing?'编辑生产计划':'新增'+tabs.find(t=>t.key===resource)?.label" width="min(600px,95%)" :close-on-click-modal="false">
      <el-card v-if="resource==='plans'" shadow="never" class="mb-4">
        <h3>AI生成生产计划</h3>
        <el-input v-model="aiText" type="textarea" :rows="4" maxlength="8000" placeholder="描述计划编号、品种、基地、计划产量及明确起止日期"/>
        <el-button :loading="aiLoading" :disabled="!aiText.trim()||saving" @click="generatePlan">生成计划草稿</el-button>
        <el-alert v-if="aiNotice" :title="aiNotice" type="info" :closable="false"/>
        <el-checkbox v-if="aiApplied" v-model="aiConfirmed">已核实AI生成的全部字段</el-checkbox>
        <el-button v-if="usageId||assistantExecutionId" :disabled="aiLoading||saving" @click="discardDraft">记录放弃草稿</el-button>
      </el-card>
      <el-form label-position="top" @submit.prevent>
        <el-form-item v-for="f in fields[resource]" :key="f.key" :label="f.label" required>
          <el-date-picker v-if="f.date" v-model="form[f.key]" type="date" value-format="YYYY-MM-DD" />
          <el-select v-else-if="f.key==='varietyId'||f.key==='siteId'" v-model="form[f.key]" filterable>
            <el-option v-for="m in (f.key==='varietyId'?varieties:sites)" :key="String(m.id)" :label="String(m.name)+' ('+String(m.code)+')'" :value="String(m.id)" />
          </el-select>
          <el-input v-else v-model="form[f.key]" :maxlength="f.max||128" />
        </el-form-item>
      </el-form>
      <template #footer><el-button @click="visible=false">取消</el-button><el-button type="primary" :loading="saving" :disabled="aiLoading||(aiApplied&&!aiConfirmed)" @click="save">保存</el-button></template>
    </el-dialog>
  </ContentWrap>
</template>
<script setup lang="ts">
import {displayBusinessValue} from '../businessDisplay'
import DepartmentSelect from '../DepartmentSelect.vue'
import {useDraftUsage} from '../draftUsage'
import StatisticsPanel from '../StatisticsPanel.vue'
import { ref, computed, onMounted, onBeforeUnmount, watch } from 'vue'
import { useRoute } from 'vue-router'
import { takeDraft, type AssistantDraft } from '../assistantHandoff'
import { useUserStore } from '@/store/modules/user'
const route=useRoute()
const user=useUserStore()
const can=(role:string,action:string)=>user.getRoles.includes(role)&&user.getPermissions.has('seed:'+action)
import { ElMessage, ElMessageBox } from 'element-plus'
import request from '@/config/axios'
import { businessDetail, businessPage, businessWrite } from '@/api/seed/business'
import type { BusinessRow } from '@/api/seed/business'
defineOptions({name:'SeedProductionManagement'})
type Resource = 'varieties'|'sites'|'plans'
type Field = {key:string;label:string;date?:boolean;max?:number}
const allTabs: {key:Resource;label:string}[] = [{key:'varieties',label:'品种档案'},{key:'sites',label:'生产基地'},{key:'plans',label:'生产计划'}]
const canReadMaster=(kind:string)=>can('seed_demo_viewer','demo:read')||can('seed_production_operator','plan:write')||(kind==='varieties'?can('seed_rd_operator','variety:write'):can('seed_production_reviewer','site:write'))
const tabs=computed(()=>allTabs.filter(t=>t.key==='plans'||canReadMaster(t.key)))
const canCreate=computed(()=>resource.value==='varieties'?can('seed_rd_operator','variety:write'):resource.value==='sites'?can('seed_production_reviewer','site:write'):can('seed_production_operator','plan:write'))
const fields: Record<Resource,Field[]> = {
 varieties:[{key:'code',label:'品种编码',max:64},{key:'name',label:'品种名称'},{key:'crop',label:'作物',max:64}],
 sites:[{key:'code',label:'基地编码',max:64},{key:'name',label:'基地名称'},{key:'address',label:'地址',max:255}],
 plans:[{key:'planNo',label:'计划编号',max:64},{key:'varietyId',label:'品种'},{key:'siteId',label:'基地'},{key:'quantity',label:'计划产量（kg）'},{key:'startDate',label:'开始日期',date:true},{key:'endDate',label:'结束日期',date:true}]
}
const columns: Record<Resource,Field[]> = {
 varieties:[...fields.varieties,{key:'status',label:'状态'}],
 sites:[...fields.sites,{key:'status',label:'状态'}],
 plans:[{key:'plan_no',label:'计划编号'},{key:'variety_name',label:'品种名称'},{key:'site_name',label:'基地名称'},{key:'planned_qty',label:'计划产量（kg）'},{key:'start_date',label:'开始日期'},{key:'end_date',label:'结束日期'},{key:'status',label:'状态'}]
}
const resource=ref<Resource>('plans'), rows=ref<BusinessRow[]>([]), cursor=ref<string|null>(null)
const loading=ref(false), saving=ref(false), visible=ref(false), error=ref('')
const editing=ref<BusinessRow|null>(null), form=ref<Record<string,string>>({})
const varieties=ref<BusinessRow[]>([]), sites=ref<BusinessRow[]>([])
let generation=0
let aiToken=0
let openedAt=0,usedAI=false,pendingPayload='',pendingKey=''
const usage=useDraftUsage()
const usageId=usage.executionId
const assistantExecutionId=ref('')
async function discardDraft(){try{if(usageId.value)await usage.report('DISCARDED');assistantExecutionId.value='';aiNotice.value='已记录放弃；请手动核对并修改现有字段。'}catch{aiNotice.value='反馈记录失败，请重试。'}}
const aiText=ref(''),aiNotice=ref(''),aiLoading=ref(false),aiApplied=ref(false),aiConfirmed=ref(false)
watch(form,()=>{if(aiApplied.value)aiConfirmed.value=false},{deep:true})
watch(visible,v=>{if(!v){aiToken++;aiLoading.value=false}})
function resetAI(){usage.reset();assistantExecutionId.value='';aiToken++;aiText.value='';aiNotice.value='';aiLoading.value=false;aiApplied.value=false;aiConfirmed.value=false}
async function generatePlan(){
 if(aiLoading.value||resource.value!=='plans'||!visible.value)return
 const token=++aiToken,initial=JSON.stringify(form.value)
 aiLoading.value=true;aiNotice.value=''
 try{
  const draft=await request.post<{executionId:string;fields:Record<string,unknown>;missing:string[];issues:string[]}>({url:'/seed/plans/ai-draft',data:{text:aiText.value}})
  if(token!==aiToken||!visible.value)return
  if(initial!==JSON.stringify(form.value)){aiNotice.value='表单已修改，请重新生成。';return}
  applyDraft(draft)
 }catch{if(token===aiToken)aiNotice.value='AI暂不可用，可手动填写。'}
 finally{if(token===aiToken)aiLoading.value=false}
}
function applyDraft(draft:AssistantDraft){
 assistantExecutionId.value=''
  const notes:string[]=[];const baseline:Record<string,string>={}
  for(const k of ['planNo','quantity','startDate','endDate']){
   const v=draft.fields?.[k]
   if(typeof v==='string'&&v.trim()&&(!k.endsWith('Date')||/^\d{4}-\d{2}-\d{2}$/.test(v))){form.value[k]=v;baseline[k]=v}
  }
  for(const [name,id,options,label] of [['varietyName','varietyId',varieties.value,'品种'],['siteName','siteId',sites.value,'基地']] as const){
   const v=draft.fields?.[name]
   if(typeof v!=='string'||!v.trim()){notes.push('请核实'+label);continue}
   const matches=options.filter(x=>String(x.name)===v.trim()||String(x.code)===v.trim())
   if(matches.length===1){form.value[id]=String(matches[0].id);baseline[id]=form.value[id]}
   else{form.value[id]='';notes.push(label+'未唯一匹配，请手动选择')}
  }
  if(Object.keys(baseline).length){usedAI=true;assistantExecutionId.value=draft.draftExecutionId||'';}usage.capture(draft.executionId,baseline);aiApplied.value=true;aiConfirmed.value=false
  const labels:Record<string,string>={planNo:'计划编号',quantity:'计划产量',startDate:'开始日期',endDate:'结束日期',varietyName:'品种',siteName:'基地'}
  aiNotice.value=['请核实生成结果',...notes,...(draft.missing||[]).map(k=>'待补充：'+(labels[k]||k)),...(draft.issues||[])].join('；')
}
const dateText=(v:unknown)=>{if(v==null)return '';const s=String(v);if(/^\d{4}-\d{2}-\d{2}/.test(s))return s.slice(0,10);const d=new Date(Number(v));return Number.isFinite(d.getTime())?new Intl.DateTimeFormat('sv-SE',{timeZone:'Asia/Shanghai'}).format(d):s}
function displayValue(k:string,v:unknown){return k==='status'?displayBusinessValue(k,v):k.endsWith('_date')?dateText(v):v}
const key=()=>crypto.randomUUID()
const masterPage=(r:'varieties'|'sites',before?:string)=>request.get<BusinessRow[]>({url:'/seed/'+r+'/page',params:{before,limit:20}})
async function load(append=false){
 const token=++generation, r=resource.value
 loading.value=true;error.value=''
 try{
  const before=append?cursor.value||undefined:undefined
  const result=r==='plans'?await businessPage(r,before):await masterPage(r,before).then(items=>({items,nextCursor:items.length===20?String(items[items.length-1].id):null}))
  if(token!==generation)return
  rows.value=append?[...rows.value,...result.items]:result.items;cursor.value=result.nextCursor
 }catch{if(token===generation)error.value='查询失败，请确认业务角色权限后重试。'}
 finally{if(token===generation)loading.value=false}
}
function reload(){rows.value=[];cursor.value=null;void load()}
async function open(row?:BusinessRow){
 if(!canCreate.value)return
 resetAI()
 editing.value=row||null
 form.value=Object.fromEntries(fields[resource.value].map(f=>[f.key,'']))
 if(resource.value==='plans'){
  try{
   const [v,s]=await Promise.all([request.get<BusinessRow[]>({url:'/seed/varieties/page',params:{limit:100}}),request.get<BusinessRow[]>({url:'/seed/sites/page',params:{limit:100}})])
   varieties.value=v.filter(x=>x.status==='ACTIVE');sites.value=s.filter(x=>x.status==='ACTIVE')
  }catch{ElMessage.error('无法读取品种或基地');return}
  if(row)form.value={planNo:String(row.plan_no),varietyId:String(row.variety_id),siteId:String(row.site_id),quantity:String(row.planned_qty),startDate:dateText(row.start_date),endDate:dateText(row.end_date)}
 }
 openedAt=performance.now();usedAI=false;pendingPayload='';pendingKey='';visible.value=true
}
async function save(){
 if(saving.value||aiLoading.value||(aiApplied.value&&!aiConfirmed.value))return
 const r=resource.value, data={...form.value}
 if(fields[r].some(f=>!data[f.key]?.trim())){ElMessage.warning('请填写完整信息');return}
 if(r==='plans'&&(!/^\d{1,15}(\.\d{1,3})?$/.test(data.quantity)||Number(data.quantity)<=0||data.endDate<data.startDate)){ElMessage.warning('请检查产量与日期');return}
 saving.value=true
 try{
  const writeData=r==='plans'&&!editing.value&&assistantExecutionId.value?{...data,draftExecutionId:assistantExecutionId.value}:data
  const payload=JSON.stringify([r,editing.value?.id,editing.value?.version,writeData])
  if(payload!==pendingPayload){pendingPayload=payload;pendingKey=key()}
  if(editing.value)await businessWrite('plans/'+editing.value.id,{expectedVersion:editing.value.version,plan:data},pendingKey,'put')
  else {
   const planId=await businessWrite(r,writeData,pendingKey)
   const elapsedMs=Math.round(performance.now()-openedAt)
   if(r==='plans'&&openedAt>0&&elapsedMs>0&&elapsedMs<=3600000){
    try{await request.post({url:'/seed/operation-timing/plan',data:{planId,mode:usedAI?'AI_ASSISTED':'MANUAL',elapsedMs}})}catch{ElMessage.warning('业务已保存，但耗时样本未记录')}
   }
  }
  if(r==='plans'){try{await usage.report('CONFIRMED',data)}catch{ElMessage.warning('业务已保存，但AI反馈未记录')}}visible.value=false;ElMessage.success('保存成功');reload()
 }catch{ElMessage.error('保存失败，请检查数据及权限')}
 finally{saving.value=false}
}
async function activate(row:BusinessRow){
 try{await ElMessageBox.confirm('确认启用该品种？','启用品种');await businessWrite('varieties/'+row.id+'/activate',{expectedVersion:row.version},key());reload()}catch{}
}
const submitVisible=ref(false),reviewDept=ref(''),submitting=ref(false),submitRow=ref<BusinessRow>(),submitKey=ref('')
function submit(row:BusinessRow){submitRow.value=row;reviewDept.value='';submitKey.value=key();submitVisible.value=true}
async function confirmSubmit(){
 const row=submitRow.value
 if(!row||!reviewDept.value||submitting.value)return
 submitting.value=true
 try{await businessWrite('plans/'+row.id+'/submit',{expectedVersion:row.version,reviewerDeptId:reviewDept.value},submitKey.value);ElMessage.success('已提交审批');submitVisible.value=false;reload()}
 catch{ElMessage.error('提交失败，请检查部门规则及计划状态')}
 finally{submitting.value=false}
}
const detailVisible=ref(false),detail=ref<BusinessRow|null>(null)
let detailGeneration=0
async function locatePlan(){
 const token=++detailGeneration,id=route.query.planId
 detailVisible.value=false;detail.value=null
 if(typeof id!=='string'||!/^[1-9]\d{0,18}$/.test(id))return
 resource.value='plans';reload()
 try{
  const result=await businessDetail('plans',id)
  if(token!==detailGeneration||route.query.planId!==id)return
  detail.value=result;detailVisible.value=true
 }catch{if(token===detailGeneration)ElMessage.warning('计划不可查看，请确认当前业务权限。')}
}
function editDetail(){const row=detail.value;if(!row||!canCreate.value)return;detailVisible.value=false;void open(row)}
watch(()=>route.query.planId,()=>void locatePlan())
onMounted(async()=>{if(route.query.planId){await locatePlan();return;}if(!tabs.value.some(t=>t.key===resource.value))resource.value=tabs.value[0]?.key||'plans';reload();if(route.query.assistant==='1'){const draft=takeDraft('production');if(draft&&resource.value==='plans'){await open();if(visible.value)applyDraft(draft)}}})
onBeforeUnmount(()=>{generation++;aiToken++;detailGeneration++})
</script>
