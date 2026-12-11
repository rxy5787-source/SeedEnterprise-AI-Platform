<template>
  <ContentWrap>
    <StatisticsPanel v-if="canReadProcessed" :allowed-kinds="['processing']" class="mb-4"/>
    <h2>加工管理</h2>
    <el-tabs v-model="tab" @tab-change="reload">
      <el-tab-pane v-if="canReadRaw" label="原料批次" name="production-batches"/>
      <el-tab-pane v-if="canReadProcessed" label="加工批次" name="processing-batches"/>
    </el-tabs>
    <el-alert v-if="!canReadProcessed && canReadRaw" title="当前岗位可查看原料批次；加工批次由加工或质检岗位查看。" type="info" :closable="false"/>
    <el-button v-if="canReadRaw || canReadProcessed" @click="reload">刷新</el-button>
    <el-alert v-if="error" :title="error" :type="denied ? 'warning' : 'error'" :closable="false"/>
    <el-alert v-if="completion" :title="completion" type="success" show-icon @close="completion=''"/>
    <el-table v-if="!denied" v-loading="loading" :data="rows" row-key="id">
      <el-table-column prop="batch_no" label="批次编号" min-width="140"/>
      <template v-if="tab==='production-batches'">
        <el-table-column prop="harvest_qty" label="收获量（kg）"/>
        <el-table-column prop="remaining_qty" label="剩余原料（kg）"/>
        <el-table-column prop="harvest_date" label="收获日期"><template #default="{row}">{{displayBusinessValue("harvest_date",row.harvest_date)}}</template></el-table-column>
      </template>
      <template v-else>
        <el-table-column prop="input_qty" label="投入（kg）"/>
        <el-table-column prop="output_qty" label="产出（kg）"/>
        <el-table-column prop="loss_qty" label="损耗（kg）"/>
        <el-table-column prop="loss_reason" label="损耗原因"/>
      </template>
      <el-table-column prop="status" label="状态"><template #default="{row}">{{displayBusinessValue("status",row.status)}}</template></el-table-column>
      <el-table-column label="操作" width="140">
        <template #default="{row}">
          <el-button v-if="tab==='production-batches' && row.status==='AVAILABLE' && can('seed_processing_operator','processing:complete')" link type="primary" @click="open(row)">加工登记</el-button>
        </template>
      </el-table-column>
    </el-table>
    <el-button v-if="cursor" :loading="loading" @click="load(true)">加载更多</el-button>
    <el-dialog v-model="visible" title="加工登记" width="min(600px,95%)" :close-on-click-modal="false" :close-on-press-escape="!saving" :show-close="!saving">
      <p>原料批次：{{ source?.batch_no }}；可用原料：{{ source?.remaining_qty }} kg</p>
      <el-card shadow="never" class="mb-4">
        <h3>AI智能填表</h3>
        <el-input v-model="aiText" type="textarea" :rows="4" maxlength="8000" show-word-limit placeholder="当前原料批次已关联。请描述加工批次编号、实际投入、产出、损耗原因及包装规格"/>
        <el-button type="primary" :loading="aiLoading" :disabled="!aiText.trim()||!taskId||saving" @click="generate">生成表单草稿</el-button>
        <el-alert v-if="aiNotice" :title="aiNotice" type="info" :closable="false"/>
        <p>AI生成内容仅供参考，请逐项核实后提交。</p>
        <el-checkbox v-if="aiApplied" v-model="aiConfirmed">我已核实AI填入的字段</el-checkbox>
        <el-button v-if="usageId||assistantExecutionId" :disabled="aiLoading||saving" @click="discardDraft">放弃本次AI草稿（恢复原填写内容）</el-button>
      </el-card>
      <el-form label-position="top" :disabled="saving" @submit.prevent>
        <el-form-item label="加工任务" required>
          <el-select v-model="taskId"><el-option v-for="t in tasks" :key="t.id" :label="'待办 '+t.id" :value="t.id"/></el-select>
        </el-form-item>
        <el-form-item label="加工批次编号" required><el-input v-model="form.batchNo" maxlength="64"/></el-form-item>
        <el-form-item label="投入量（kg）" required><el-input v-model="form.input"/></el-form-item>
        <el-form-item label="产出量（kg）" required><el-input v-model="form.output"/></el-form-item>
        <el-form-item label="损耗量（kg）" required><el-input v-model="form.loss"/></el-form-item>
        <el-form-item label="损耗原因"><el-input v-model="form.lossReason" type="textarea"/></el-form-item>
        <el-form-item label="包装规格"><el-input v-model="form.packageSpec" maxlength="128"/></el-form-item>
        <el-form-item label="质检部门（有产出时必填）"><DepartmentSelect v-model="form.qualityDeptId" initiating-action="processing:complete" target-action="report:submit"/></el-form-item>
      </el-form>
      <el-alert v-if="formError" :title="formError" type="warning" :closable="false"/>
      <template #footer><el-button :disabled="saving" @click="visible=false">取消</el-button><el-button type="primary" :loading="saving" :disabled="aiLoading||(aiApplied&&!aiConfirmed)" @click="save">确认加工</el-button></template>
    </el-dialog>
  </ContentWrap>
</template>
<script setup lang="ts">
import {useUserStore} from '@/store/modules/user'
const user=useUserStore()
const can=(role:string,action:string)=>user.getRoles.includes(role)&&user.getPermissions.has('seed:'+action)
import {displayBusinessValue} from '../businessDisplay'
import DepartmentSelect from '../DepartmentSelect.vue'
import {useDraftUsage} from '../draftUsage'
import {takeDraft,type AssistantDraft} from '../assistantHandoff'
import {useRoute} from 'vue-router'
import StatisticsPanel from '../StatisticsPanel.vue'
import request from '@/config/axios'
import { ref,computed,onMounted,onBeforeUnmount,watch } from 'vue'
import { ElMessage } from 'element-plus'
import { businessPage,businessDetail,businessWrite,taskPage } from '@/api/seed/business'
import type { BusinessRow,SeedTask } from '@/api/seed/business'
defineOptions({name:'SeedProcessingManagement'})
const demoRead=computed(()=>can('seed_demo_viewer','demo:read'))
const canReadRaw=computed(()=>demoRead.value||can('seed_production_operator','harvest:complete')||can('seed_processing_operator','processing:complete'))
const canReadProcessed=computed(()=>demoRead.value||can('seed_processing_operator','processing:complete')||can('seed_quality_operator','report:submit'))
const tab=ref(canReadRaw.value?'production-batches':'processing-batches'),rows=ref<BusinessRow[]>([]),cursor=ref<string|null>(null)
const denied=ref(false)
const completion=ref('')
const loading=ref(false),error=ref(''),visible=ref(false),saving=ref(false),formError=ref('')
const source=ref<BusinessRow|null>(null),tasks=ref<SeedTask[]>([]),taskId=ref('')
const blank=()=>({batchNo:'',input:'',output:'',loss:'',lossReason:'',packageSpec:'',qualityDeptId:''})
const form=ref(blank())
let beforeDraft:Partial<ReturnType<typeof blank>>={}
function restoreDraft(){form.value={...form.value,...beforeDraft};beforeDraft={}}
const usage=useDraftUsage()
const usageId=usage.executionId
const assistantExecutionId=ref('')
async function discardDraft(){try{if(usageId.value)await usage.report('DISCARDED');assistantExecutionId.value='';restoreDraft();aiApplied.value=false;aiConfirmed.value=false;aiNotice.value='已放弃草稿，恢复原填写内容。'}catch{aiNotice.value='反馈记录失败，请重试。'}}
const aiText=ref(''),aiNotice=ref(''),aiLoading=ref(false),aiApplied=ref(false),aiConfirmed=ref(false)
let aiGeneration=0
let openedAt=0,usedAI=false
watch(form,()=>{if(aiApplied.value)aiConfirmed.value=false},{deep:true})
watch(taskId,()=>{beforeDraft={};if(aiApplied.value){const department=form.value.qualityDeptId;form.value={...blank(),qualityDeptId:department};aiNotice.value='任务已切换，请重新填写或生成草稿。';aiApplied.value=false}usage.reset();assistantExecutionId.value='';aiGeneration++;aiLoading.value=false;aiConfirmed.value=false})
async function generate(){
 if(saving.value||aiLoading.value||!source.value||!taskId.value)return
 const token=++aiGeneration
 const initial=JSON.stringify(form.value)
 aiLoading.value=true;aiNotice.value=''
 try{
  const draft=await request.post<{executionId:string;fields:Record<string,unknown>;missing:string[];issues:string[]}>({url:'/seed/production-batches/'+source.value.id+'/ai-draft',data:{taskId:taskId.value,text:aiText.value}})
  if(token!==aiGeneration||!visible.value)return
  if(initial!==JSON.stringify(form.value)){aiNotice.value='表单已被修改，请重新生成以避免覆盖。';return}
  applyDraft(draft)
 }catch{if(token===aiGeneration)aiNotice.value='AI服务暂不可用，可继续手动填写。'}
 finally{if(token===aiGeneration)aiLoading.value=false}
}
function applyDraft(draft:AssistantDraft){
 assistantExecutionId.value=''
  const allowed=['batchNo','input','output','loss','lossReason','packageSpec'] as const
  const changed:string[]=[];const baseline:Record<string,string>={}
  for(const field of allowed){const value=draft.fields?.[field];if(typeof value==='string'&&value.trim()){if(!(field in beforeDraft))beforeDraft[field]=form.value[field];form.value[field]=value;changed.push(field);baseline[field]=value}}
  if(changed.length){usedAI=true;assistantExecutionId.value=draft.draftExecutionId||'';}usage.capture(draft.executionId,baseline);aiApplied.value=changed.length>0;aiConfirmed.value=false
  const labels:Record<string,string>={batchNo:'加工批次编号',input:'投入量',output:'产出量',loss:'损耗量',lossReason:'损耗原因',packageSpec:'包装规格'}
  aiNotice.value=['已填充 '+changed.length+' 项，请核实原始描述。',...(draft.missing||[]).map(x=>'待补充：'+(labels[x]||x)),...(draft.issues||[])].join('；')
}
watch(visible,v=>{if(!v){aiGeneration++;aiLoading.value=false}})
let generation=0,opening=0
let pendingKey='',pendingPayload=''
async function load(append=false){
 const token=++generation
 if(!(tab.value==='production-batches'?canReadRaw.value:canReadProcessed.value)){
  rows.value=[];cursor.value=null;loading.value=false;denied.value=true;error.value='当前岗位没有此类批次查询权限。';return
 }
 loading.value=true;error.value='';denied.value=false
 try{
  const result=await businessPage(tab.value,append?cursor.value||undefined:undefined)
  if(token!==generation)return
  rows.value=append?[...rows.value,...result.items]:result.items;cursor.value=result.nextCursor
 }catch(e){if(token===generation){const message=typeof e==='string'?e:e instanceof Error?e.message:String((e as {msg?:string})?.msg||'');denied.value=/权限|403|Forbidden/i.test(message);error.value=denied.value?'当前账号没有此批次的查询权限，请联系管理员核对加工岗位授权。':'批次查询失败，请检查服务状态后刷新。';if(!append){rows.value=[];cursor.value=null}}}
 finally{if(token===generation)loading.value=false}
}
function reload(){rows.value=[];cursor.value=null;void load()}
watch([canReadRaw,canReadProcessed],()=>{if(tab.value==='production-batches'&&!canReadRaw.value&&canReadProcessed.value)tab.value='processing-batches';else if(tab.value==='processing-batches'&&!canReadProcessed.value&&canReadRaw.value)tab.value='production-batches';reload()})
async function open(row:BusinessRow){
 if(!can('seed_processing_operator','processing:complete'))return
 if(saving.value)return
 const token=++opening
 try{
  const detail=await businessDetail('production-batches',String(row.id))
  const found:SeedTask[]=[];let before:string|undefined
  for(let i=0;i<50;i++){
   const page=await taskPage('mine',before)
   found.push(...page.items.filter(t=>t.biz_type==='production_batch'&&t.biz_id===String(row.id)&&t.action==='processing:complete'&&t.status==='CLAIMED'))
   if(!page.nextCursor||found.length)break
   before=page.nextCursor
  }
  if(token!==opening)return
  if(!found.length){ElMessage.warning('请先在待办工作台领取对应加工任务');return}
  usage.reset();assistantExecutionId.value='';aiGeneration++;aiText.value='';aiNotice.value='';aiApplied.value=false;aiConfirmed.value=false;aiLoading.value=false;source.value=detail;tasks.value=found;taskId.value=found[0].id;beforeDraft={};form.value=blank();formError.value='';pendingKey='';pendingPayload='';openedAt=performance.now();usedAI=false;visible.value=true
 }catch{ElMessage.error('无法读取加工任务或原料详情')}
}
// Exact thousandths using string arithmetic via BigInt; no floating point quantity comparisons.
function grams(s:string):bigint|null{
 if(!/^\d{1,15}(\.\d{1,3})?$/.test(s))return null
 const [whole,fraction='']=s.split('.')
 return BigInt(whole)*BigInt(1000)+BigInt(fraction.padEnd(3,'0'))
}
async function save(){
 if(!can('seed_processing_operator','processing:complete'))return
 if(saving.value||aiLoading.value||(aiApplied.value&&!aiConfirmed.value)||!source.value)return
 const f=form.value,t=tasks.value.find(x=>x.id===taskId.value)
 const input=grams(f.input),output=grams(f.output),loss=grams(f.loss),remaining=grams(String(source.value.remaining_qty))
 formError.value=''
 if(!t||t.status!=='CLAIMED'||source.value.version===undefined||!f.batchNo.trim()||f.batchNo.trim().length>64||input===null||output===null||loss===null||remaining===null||input<=BigInt(0)||input!==output+loss||input>remaining){formError.value='请检查任务、批次编号、原料余额及投入=产出+损耗。';return}
 if(loss>BigInt(0)&&!f.lossReason.trim()){formError.value='存在损耗时必须填写原因。';return}
 if(output>BigInt(0)&&!(/^[1-9]\d*$/.test(f.qualityDeptId))){formError.value='请选择有效质检部门。';return}
 const data={...f,batchNo:f.batchNo.trim(),draftExecutionId:assistantExecutionId.value||undefined,qualityDeptId:f.qualityDeptId||'0',expectedVersion:source.value.version,taskId:t.id,taskVersion:t.version}
 const payload=JSON.stringify(data)
 if(payload!==pendingPayload){pendingPayload=payload;pendingKey=crypto.randomUUID()}
 saving.value=true
 try{const batchId=await businessWrite('production-batches/'+source.value.id+'/process',data,pendingKey);const elapsedMs=Math.round(performance.now()-openedAt);if(openedAt>0&&elapsedMs>0&&elapsedMs<=3600000){try{await request.post({url:'/seed/operation-timing',data:{processingBatchId:batchId,mode:usedAI?'AI_ASSISTED':'MANUAL',elapsedMs}})}catch{ElMessage.warning('业务已保存，但耗时样本未记录')}}try{await usage.report('CONFIRMED',f)}catch{ElMessage.warning('业务已保存，但AI反馈未记录')}visible.value=false;completion.value='加工登记已保存：'+f.batchNo+'。'+(output>BigInt(0)?'下一步由授权质检人员核对待办并办理质量检验。':'本次无净产出，请核对批次记录。');ElMessage.success('加工登记成功');reload()}
 catch{formError.value='登记失败，请检查权限、数据或任务版本；相同内容重试将沿用请求编号。'}
 finally{saving.value=false}
}
const route=useRoute()
onMounted(async()=>{reload();const id=route.query.bizId,task=route.query.taskId;if(typeof id!=='string'||typeof task!=='string'||!/^\d+$/.test(id)||!/^\d+$/.test(task))return;const draft=route.query.assistant==='1'?takeDraft('processing',id,task):undefined;await open({id});if(visible.value&&String(source.value?.id)===id&&tasks.value.some(t=>t.id===task)){taskId.value=task;await import('vue').then(v=>v.nextTick());if(draft)applyDraft(draft)}else {visible.value=false;ElMessage.warning('指定任务不可用，请核对待办状态')}})
onBeforeUnmount(()=>{generation++;opening++;aiGeneration++})
</script>
