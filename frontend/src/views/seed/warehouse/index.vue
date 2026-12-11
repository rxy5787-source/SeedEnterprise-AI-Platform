<template>
 <ContentWrap>
    <StatisticsPanel :allowed-kinds="['receipt']" class="mb-4"/>
  <h2>仓储与库存管理</h2>
  <el-tabs v-model="tab" @tab-change="reload"><el-tab-pane v-for="t in tabs" :key="t.key" :name="t.key" :label="t.label"/></el-tabs>
  <el-button @click="reload">刷新</el-button>
  <el-button v-if="tab==='warehouses'&&can('seed_warehouse_manager','warehouse:write')" type="primary" @click="openWarehouse">新增仓库</el-button>
  <el-alert v-if="error" :title="error" type="error" :closable="false"/>
    <el-alert v-if="completion" :title="completion" type="success" show-icon @close="completion=''"/>
  <p v-if="tab==='stock-transactions'">流水为只读历史记录，变化后余额不代表当前库存；当前数量请查看库存批次。</p>
  <el-table v-loading="loading" :data="rows" row-key="id">
   <el-table-column prop="id" label="ID" width="100"/>
   <el-table-column v-for="c in columns[tab]" :key="c[0]" :prop="c[0]" :label="c[1]" min-width="120"><template #default="{row}">{{displayBusinessValue(c[0],row[c[0]]??row[relatedIds[c[0]]])}}</template></el-table-column>
   <el-table-column v-if="tab==='releases'" label="操作" width="120"><template #default="{row}">
    <el-button v-if="['ACTIVE','PARTIAL'].includes(row.status)&&can('seed_warehouse_operator','receipt:confirm')" link type="primary" @click="openReceipt(row)">入库登记</el-button>
   </template></el-table-column>
   <el-table-column v-if="tab==='warehouses'&&can('seed_warehouse_manager','warehouse:write')" label="预警管理" width="130"><template #default="{row}"><el-button link type="primary" @click="openAlertRule(row)">预警设置</el-button></template></el-table-column>
  </el-table>
  <el-button v-if="cursor" :loading="loading" @click="load(true)">加载更多</el-button>
  <el-dialog v-model="visible" :title="mode==='warehouse'?'新增仓库':'入库登记'" width="min(600px,95%)" :close-on-click-modal="false" :close-on-press-escape="!saving" :show-close="!saving">
   <el-form label-position="top" :disabled="saving" @submit.prevent>
    <template v-if="mode==='warehouse'">
     <el-form-item label="仓库编码" required><el-input v-model="warehouse.code" maxlength="64"/></el-form-item>
     <el-form-item label="仓库名称" required><el-input v-model="warehouse.name" maxlength="128"/></el-form-item>
     <el-form-item label="仓库地址" required><el-input v-model="warehouse.address" maxlength="255"/></el-form-item>
    </template>
    <template v-else>
     <p>放行记录：{{source?.id}}；剩余可入库：{{source?.remaining_qty}} kg</p>
     <el-form-item label="入库任务" required><el-select v-model="receipt.taskId"><el-option v-for="t in tasks" :key="t.id" :label="'任务 '+t.id" :value="t.id"/></el-select></el-form-item>
     <el-card shadow="never" class="mb-4">
      <h3>AI智能入库填表</h3>
      <el-input v-model="aiText" type="textarea" :rows="3" maxlength="8000" placeholder="当前放行批次已关联。请描述实际入库单号、数量及目标仓库名称或编码"/>
      <el-button :loading="aiLoading" :disabled="!aiText.trim()||!receipt.taskId||saving" @click="generateReceipt">生成入库草稿</el-button>
      <el-alert v-if="aiNotice" :title="aiNotice" type="info" :closable="false"/>
      <el-checkbox v-if="aiApplied" v-model="aiConfirmed">已核实AI生成的全部字段</el-checkbox>
      <el-button v-if="usageId||assistantExecutionId" :disabled="aiLoading||saving" @click="discardDraft">放弃本次AI草稿</el-button>
     </el-card>
     <el-form-item label="目标仓库" required><el-select v-model="receipt.warehouseId" filterable><el-option v-for="w in warehouses" :key="String(w.id)" :label="String(w.name)" :value="String(w.id)"/></el-select></el-form-item>
     <el-form-item label="入库单号" required><el-input v-model="receipt.receiptNo" maxlength="64"/></el-form-item>
     <el-form-item label="入库数量（kg）" required><el-input v-model="receipt.qty"/></el-form-item>
    </template>
   </el-form>
   <el-alert v-if="formError" :title="formError" type="warning" :closable="false"/>
   <template #footer><el-button :disabled="saving" @click="visible=false">取消</el-button><el-button type="primary" :loading="saving" :disabled="aiLoading||(aiApplied&&!aiConfirmed)" @click="save">确认保存</el-button></template>
  </el-dialog>
  <el-dialog v-model="alertVisible" title="库存预警设置" width="min(520px,95%)" :close-on-click-modal="false" :show-close="!alertSaving" :close-on-press-escape="!alertSaving">
   <p>{{alertWarehouseName}}：以下阈值按库存批次判断，单位 kg，留空表示不限制。</p>
   <el-form label-position="top" :disabled="alertLoading||alertSaving||!alertLoaded" @submit.prevent>
    <el-form-item label="启用数量预警"><el-switch v-model="alertForm.enabled"/></el-form-item>
    <el-form-item label="最低可用库存"><el-input v-model="alertForm.minAvailable" maxlength="19" placeholder="留空不限制"/></el-form-item>
    <el-form-item label="最高在库数量"><el-input v-model="alertForm.maxOnHand" maxlength="19" placeholder="留空不限制"/></el-form-item>
   </el-form>
   <el-alert v-if="alertError" :title="alertError" type="warning" :closable="false"/>
   <template #footer><el-button :disabled="alertSaving" @click="alertVisible=false">取消</el-button><el-button type="primary" :loading="alertSaving" :disabled="alertLoading||!alertLoaded" @click="saveAlertRule">保存规则</el-button></template>
  </el-dialog>
  <el-dialog v-model="lotVisible" title="库存批次详情" width="min(600px,95%)">
   <el-alert v-if="lotError" :title="lotError" type="warning" :closable="false"/>
   <div v-loading="lotLoading">
    <el-descriptions v-if="lotDetail" :column="1" border>
     <el-descriptions-item label="库存批次ID">{{lotDetail.id}}</el-descriptions-item>
     <el-descriptions-item v-for="c in columns.inventory" :key="c[0]" :label="c[1]">{{displayBusinessValue(c[0],lotDetail[c[0]]??lotDetail[relatedIds[c[0]]])}}</el-descriptions-item>
    </el-descriptions>
    <p>这里显示当前库存，历史预警不代表异常仍然存在。</p>
   </div>
  </el-dialog>
 </ContentWrap>
</template>
<script setup lang="ts">
import {useUserStore} from '@/store/modules/user'
const user=useUserStore()
const can=(role:string,action:string)=>user.getRoles.includes(role)&&user.getPermissions.has('seed:'+action)
import {displayBusinessValue} from '../businessDisplay'
import {takeDraft,type AssistantDraft} from '../assistantHandoff'
import {useRoute} from 'vue-router'
import StatisticsPanel from '../StatisticsPanel.vue'
import request from '@/config/axios'
import {ref,onMounted,onBeforeUnmount,watch} from 'vue'
import {ElMessage} from 'element-plus'
import {businessPage,businessDetail,businessWrite,taskPage} from '@/api/seed/business'
import type {BusinessRow,SeedTask} from '@/api/seed/business'
defineOptions({name:'SeedWarehouseManagement'})
const tabs=[{key:'releases',label:'放行及待入库'},{key:'warehouses',label:'仓库档案'},{key:'receipts',label:'入库记录'},{key:'inventory',label:'库存批次'},{key:'stock-transactions',label:'库存流水'}]
const relatedIds:Record<string,string>={batch_no:'batch_id',warehouse_name:'warehouse_id',processing_batch_no:'processing_batch_id'}
const columns:Record<string,string[][]>={
 releases:[['batch_no','加工批次编号'],['released_qty','放行量（kg）'],['remaining_qty','剩余待入库（kg）'],['status','状态']],
 warehouses:[['code','仓库编码'],['name','名称'],['address','地址'],['status','状态']],
 receipts:[['receipt_no','入库单号'],['release_id','放行ID'],['warehouse_name','仓库名称'],['qty','入库量（kg）'],['received_at','入库时间']],
 'stock-transactions':[['lot_id','库存批次ID'],['warehouse_name','仓库名称'],['processing_batch_no','加工批次编号'],['source_type','来源类型'],['source_id','来源单据ID'],['delta_qty','变化量（kg）'],['balance_after','变化后余额（kg）'],['operator_id','操作人员ID'],['occurred_at','操作时间']],
 inventory:[['warehouse_name','仓库名称'],['processing_batch_no','加工批次编号'],['on_hand','在库量（kg）'],['reserved','预留量（kg）'],['status','状态']]
}
const tab=ref('releases'),rows=ref<BusinessRow[]>([]),cursor=ref<string|null>(null),loading=ref(false),error=ref('')
const completion=ref('')
const visible=ref(false),saving=ref(false),formError=ref(''),mode=ref<'warehouse'|'receipt'>('warehouse')
const warehouse=ref({code:'',name:'',address:''}),receipt=ref({taskId:'',warehouseId:'',receiptNo:'',qty:''})
const source=ref<BusinessRow|null>(null),tasks=ref<SeedTask[]>([]),warehouses=ref<BusinessRow[]>([])
let generation=0,opening=0,pendingPayload='',pendingKey=''
const aiText=ref(''),aiNotice=ref(''),aiLoading=ref(false),aiApplied=ref(false),aiConfirmed=ref(false)
let aiToken=0
let openedAt=0,usedAI=false
const usageId=ref('')
const assistantExecutionId=ref(''),assistantTaskId=ref('')
let applied:Record<string,string>={}
let beforeDraft:Partial<{warehouseId:string;receiptNo:string;qty:string}>={}
function restoreDraft(){receipt.value={...receipt.value,...beforeDraft};beforeDraft={}}
async function recordUsage(decision:'CONFIRMED'|'DISCARDED'){
 if(!usageId.value)return
 const fields=Object.keys(applied),id=usageId.value
 await request.post({url:'/seed/skill-executions/'+id+'/usage',data:{decision,appliedFields:decision==='CONFIRMED'?fields.length:0,modifiedFields:decision==='CONFIRMED'?fields.filter(k=>String(receipt.value[k as keyof typeof receipt.value])!==applied[k]).length:0}})
 usageId.value='';applied={}
}
async function discardDraft(){try{await recordUsage('DISCARDED');assistantExecutionId.value='';assistantTaskId.value='';aiApplied.value=false;aiConfirmed.value=false;restoreDraft();aiNotice.value='已放弃草稿，恢复原填写内容。'}catch{aiNotice.value='反馈记录失败，请重试。'}}
watch(receipt,()=>{if(aiApplied.value)aiConfirmed.value=false},{deep:true})
watch(()=>receipt.value.taskId,()=>{if(visible.value&&mode.value==='receipt'&&(aiApplied.value||aiLoading.value||usageId.value||assistantExecutionId.value)){resetAI();receipt.value={...receipt.value,warehouseId:'',receiptNo:'',qty:''};aiNotice.value='任务已切换，请重新填写或生成草稿。'}})
watch(visible,v=>{if(!v){aiToken++;aiLoading.value=false}})
function resetAI(){beforeDraft={};assistantExecutionId.value='';assistantTaskId.value='';usageId.value='';applied={};aiToken++;aiText.value='';aiNotice.value='';aiLoading.value=false;aiApplied.value=false;aiConfirmed.value=false}
async function generateReceipt(){
 if(saving.value||aiLoading.value||!source.value||!receipt.value.taskId||mode.value!=='receipt')return
 const token=++aiToken,initial=JSON.stringify(receipt.value)
 aiLoading.value=true;aiNotice.value=''
 try{
  const draft=await request.post<{executionId:string;fields:Record<string,unknown>;missing:string[];issues:string[]}>({url:'/seed/releases/'+source.value.id+'/ai-draft',data:{taskId:receipt.value.taskId,text:aiText.value}})
  if(token!==aiToken||!visible.value)return
  if(initial!==JSON.stringify(receipt.value)){aiNotice.value='表单已修改，请重新生成。';return}
  applyDraft(draft)
 }catch{if(token===aiToken)aiNotice.value='AI暂不可用，可手动填写。'}
 finally{if(token===aiToken)aiLoading.value=false}
}
function applyDraft(draft:AssistantDraft){
 assistantExecutionId.value='';assistantTaskId.value='';
  const notes:string[]=[];usageId.value=draft.executionId;applied={}
  for(const k of ['receiptNo','qty'] as const){const v=draft.fields?.[k];if(typeof v==='string'&&v.trim()){if(!(k in beforeDraft))beforeDraft[k]=receipt.value[k];receipt.value[k]=v;applied[k]=v}}
  const name=draft.fields?.warehouseName
  if(typeof name==='string'&&name.trim()){
   const matches=warehouses.value.filter(w=>String(w.name)===name.trim()||String(w.code)===name.trim())
   if(matches.length===1){if(!('warehouseId' in beforeDraft))beforeDraft.warehouseId=receipt.value.warehouseId;receipt.value.warehouseId=String(matches[0].id);applied.warehouseId=receipt.value.warehouseId}
   else{notes.push('仓库未唯一匹配，请手动选择')}
  }else notes.push('请核实目标仓库')
  const q=grams(receipt.value.qty),remaining=grams(String(source.value?.remaining_qty))
  if(q===null||remaining===null||q<=BigInt(0)||q>remaining)notes.push('入库数量无效或超过剩余可入库量')
  if(Object.keys(applied).length){usedAI=true;assistantExecutionId.value=draft.draftExecutionId||'';assistantTaskId.value=receipt.value.taskId;}
  aiApplied.value=Object.keys(applied).length>0;aiConfirmed.value=false
  const labels:Record<string,string>={receiptNo:'入库单号',qty:'入库数量',warehouseName:'仓库'}
  aiNotice.value=['请核实生成结果',...notes,...(draft.missing||[]).map(k=>'待补充：'+(labels[k]||k)),...(draft.issues||[])].join('；')
}
async function load(append=false){
 const token=++generation;loading.value=true;error.value=''
 try{const p=await businessPage(tab.value,append?cursor.value||undefined:undefined);if(token!==generation)return;rows.value=append?[...rows.value,...p.items]:p.items;cursor.value=p.nextCursor}
 catch{if(token===generation)error.value='查询失败，请检查业务权限。'}
 finally{if(token===generation)loading.value=false}
}
function reload(){rows.value=[];cursor.value=null;void load()}
function reset(){openedAt=performance.now();usedAI=false;resetAI();formError.value='';pendingPayload='';pendingKey='';visible.value=true}
function openWarehouse(){if(!can('seed_warehouse_manager','warehouse:write'))return;if(saving.value)return;opening++;mode.value='warehouse';warehouse.value={code:'',name:'',address:''};reset()}
async function openReceipt(row:BusinessRow){
 if(!can('seed_warehouse_operator','receipt:confirm'))return
 if(saving.value)return
 const token=++opening
 try{
  const d=await businessDetail('releases',String(row.id))
  const found:SeedTask[]=[];let before:string|undefined
  for(let i=0;i<50;i++){const p=await taskPage('mine',before);found.push(...p.items.filter(t=>t.biz_type==='release'&&t.biz_id===String(row.id)&&t.action==='receipt:confirm'&&t.status==='CLAIMED'));if(found.length||!p.nextCursor)break;before=p.nextCursor}
  if(token!==opening)return
  if(!found.length){ElMessage.warning('请先领取对应入库任务');return}
  const list:BusinessRow[]=[];before=undefined
  for(let i=0;i<50;i++){const p=await businessPage('warehouses',before);list.push(...p.items.filter(w=>w.status==='ACTIVE'));if(!p.nextCursor)break;before=p.nextCursor}
  if(token!==opening)return
  source.value=d;tasks.value=found;warehouses.value=list;receipt.value={taskId:found[0].id,warehouseId:'',receiptNo:'',qty:''};mode.value='receipt';reset()
 }catch{ElMessage.error('无法读取入库任务或仓库')}
}
type AlertRule={minAvailable:string|null;maxOnHand:string|null;enabled:boolean;version:number}
const alertVisible=ref(false),alertLoading=ref(false),alertSaving=ref(false),alertLoaded=ref(false),alertError=ref('')
const alertWarehouseId=ref(''),alertWarehouseName=ref('')
const alertForm=ref({minAvailable:'',maxOnHand:'',enabled:false,version:0})
let alertGeneration=0
watch(alertVisible,v=>{if(!v){alertGeneration++;alertLoaded.value=false;alertLoading.value=false;alertSaving.value=false}})
async function openAlertRule(row:BusinessRow){
 if(!can('seed_warehouse_manager','warehouse:write')||alertSaving.value)return
 const id=String(row.id)
 if(!/^[1-9]\d{0,18}$/.test(id))return
 const token=++alertGeneration
 alertWarehouseId.value=id;alertWarehouseName.value=String(row.name??id)
 alertVisible.value=true;alertLoading.value=true;alertLoaded.value=false;alertError.value=''
 try{
  const rule=await request.get<AlertRule>({url:'/seed/warehouses/'+id+'/alert-rule'})
  if(token!==alertGeneration)return
  alertForm.value={minAvailable:rule.minAvailable??'',maxOnHand:rule.maxOnHand??'',enabled:rule.enabled,version:rule.version}
  alertLoaded.value=true
 }catch{if(token===alertGeneration)alertError.value='规则读取失败，请关闭后重新打开。'}
 finally{if(token===alertGeneration)alertLoading.value=false}
}
async function saveAlertRule(){
 if(!can('seed_warehouse_manager','warehouse:write')||!alertLoaded.value||alertSaving.value||alertLoading.value)return
 const f=alertForm.value,min=f.minAvailable.trim(),max=f.maxOnHand.trim()
 const low=min?grams(min):null,high=max?grams(max):null
 if((min&&low===null)||(max&&high===null)||(low!==null&&high!==null&&low>high)||(f.enabled&&!min&&!max)){
  alertError.value='请输入有效的非负数量，下限不得超过上限；启用时至少填写一项。';return
 }
 const token=alertGeneration
 alertSaving.value=true;alertError.value=''
 try{
  await request.put<AlertRule>({url:'/seed/warehouses/'+alertWarehouseId.value+'/alert-rule',data:{minAvailable:min||null,maxOnHand:max||null,enabled:f.enabled,expectedVersion:f.version}})
  if(token===alertGeneration){alertVisible.value=false;ElMessage.success('预警规则已保存')}
 }catch{if(token===alertGeneration){alertError.value='保存失败，请关闭后重新读取规则，确认权限和版本。';alertLoaded.value=false}}
 finally{if(token===alertGeneration)alertSaving.value=false}
}
function grams(s:string):bigint|null{if(!/^\d{1,15}(\.\d{1,3})?$/.test(s))return null;const [a,b='']=s.split('.');return BigInt(a)*BigInt(1000)+BigInt(b.padEnd(3,'0'))}
async function save(){
 if(mode.value==='warehouse'?!can('seed_warehouse_manager','warehouse:write'):!can('seed_warehouse_operator','receipt:confirm'))return
 if(saving.value||aiLoading.value||(aiApplied.value&&!aiConfirmed.value))return
 formError.value=''
 let path='warehouses',data:Record<string,unknown>={...warehouse.value}
 if(mode.value==='warehouse'){
  if(Object.values(warehouse.value).some(v=>!v.trim())){formError.value='请填写完整仓库信息';return}
 }else{
  const f=receipt.value,t=tasks.value.find(x=>x.id===f.taskId),q=grams(f.qty),remaining=grams(String(source.value?.remaining_qty))
  if(!source.value||source.value.version===undefined||!t||t.status!=='CLAIMED'||!warehouses.value.some(w=>String(w.id)===f.warehouseId)||!f.receiptNo.trim()||f.receiptNo.trim().length>64||q===null||remaining===null||q<=BigInt(0)||q>remaining){formError.value='请检查任务、仓库、单号及剩余可入库数量';return}
  path='releases/'+source.value.id+'/receipts';data={...f,receiptNo:f.receiptNo.trim(),expectedVersion:source.value.version,taskVersion:t.version,...(assistantExecutionId.value&&assistantTaskId.value===f.taskId?{draftExecutionId:assistantExecutionId.value}:{})}
 }
 const payload=JSON.stringify([path,data]);if(payload!==pendingPayload){pendingPayload=payload;pendingKey=crypto.randomUUID()}
 saving.value=true
 try{const receiptId=await businessWrite(path,data,pendingKey);const elapsedMs=Math.round(performance.now()-openedAt);if(mode.value==='receipt'&&openedAt>0&&elapsedMs>0&&elapsedMs<=3600000){try{await request.post({url:'/seed/operation-timing/receipt',data:{receiptId,mode:usedAI?'AI_ASSISTED':'MANUAL',elapsedMs}})}catch{ElMessage.warning('业务已保存，但耗时样本未记录')}}if(mode.value==='receipt'&&usageId.value&&Object.keys(applied).length){try{await recordUsage('CONFIRMED')}catch{ElMessage.warning('业务已保存，但AI使用反馈未记录')}}visible.value=false;completion.value=mode.value==='receipt'?'入库登记已保存，请在库存或入库记录中核对实际数量及剩余待入库量。':'仓库信息已保存，请在仓库列表核对。';ElMessage.success('保存成功');reload()}
 catch{formError.value='保存失败，请检查权限及业务版本；相同内容重试沿用请求编号。'}
 finally{saving.value=false}
}
const route=useRoute()
const lotVisible=ref(false),lotLoading=ref(false),lotError=ref(''),lotDetail=ref<BusinessRow|null>(null)
let lotGeneration=0
async function locateLot(){
 const token=++lotGeneration,id=route.query.lotId
 lotDetail.value=null;lotError.value='';lotLoading.value=false;lotVisible.value=false
 if(typeof id!=='string'||! /^[1-9]\d{0,18}$/.test(id)||!user.getPermissions.has('seed:inventory:read'))return
 tab.value='inventory';reload();lotVisible.value=true;lotLoading.value=true
 try{const data=await businessDetail('inventory',id);if(token===lotGeneration)lotDetail.value=data}
 catch{if(token===lotGeneration)lotError.value='库存记录不可用，请核对当前权限或记录状态。'}
 finally{if(token===lotGeneration)lotLoading.value=false}
}
watch(()=>route.query.lotId,()=>void locateLot())
watch(lotVisible,v=>{if(!v){lotGeneration++;lotLoading.value=false;lotDetail.value=null}})

onMounted(async()=>{if(route.query.lotId){await locateLot();return}reload();const id=route.query.bizId,task=route.query.taskId;if(typeof id!=='string'||typeof task!=='string'||!/^\d+$/.test(id)||!/^\d+$/.test(task))return;const draft=route.query.assistant==='1'?takeDraft('receipt',id,task):undefined;await openReceipt({id});if(visible.value&&String(source.value?.id)===id&&tasks.value.some(t=>t.id===task)){receipt.value.taskId=task;await import('vue').then(v=>v.nextTick());if(draft)applyDraft(draft)}else {visible.value=false;ElMessage.warning('指定任务不可用，请核对待办状态')}})
onBeforeUnmount(()=>{generation++;opening++;aiToken++;alertGeneration++;lotGeneration++})
</script>
