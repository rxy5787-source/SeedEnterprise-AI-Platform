<template>
 <ContentWrap>
    <StatisticsPanel :allowed-kinds="['quality']" class="mb-4"/>
  <h2>质量管理</h2>
  <el-tabs v-model="tab" @tab-change="reload"><el-tab-pane v-for="t in tabs" :key="t.key" :name="t.key" :label="t.label"/></el-tabs>
  <el-button @click="reload">刷新</el-button>
  <el-button v-if="tab==='standards'&&can('seed_quality_reviewer','standard:write')" type="primary" @click="openStandard">新增检验标准</el-button>
  <el-alert v-if="error" :title="error" type="error" :closable="false"/>
  <el-table v-loading="loading" :data="rows" row-key="id">
   <el-table-column prop="id" label="ID" width="100"/>
   <el-table-column v-for="c in columns[tab]" :key="c[0]" :prop="c[0]" :label="c[1]" min-width="120"><template #default="{row}">{{displayBusinessValue(c[0],row[c[0]]??row[relatedIds[c[0]]])}}</template></el-table-column>
   <el-table-column label="操作" width="160"><template #default="{row}">
    <el-button link type="primary" @click="inspect(row)">详情</el-button>
    <el-button v-if="tab==='standards'&&row.status==='DRAFT'&&can('seed_quality_reviewer','standard:activate')" link type="primary" :disabled="saving" @click="activate(row)">启用</el-button>
   </template></el-table-column>
  </el-table>
  <el-button v-if="cursor" :loading="loading" @click="load(true)">加载更多</el-button>
  <el-drawer v-model="drawer" title="质量业务详情" size="min(760px,95%)">
   <el-alert v-if="detailError" :title="detailError" type="error" :closable="false"/>
   <el-descriptions v-loading="detailLoading" :column="1" border>
    <el-descriptions-item v-for="(v,k) in detailFields" :key="k" :label="businessFieldLabel(String(k))">{{displayBusinessValue(String(k),v)}}</el-descriptions-item>
   </el-descriptions>
   <el-table v-if="items.length" :data="items">
    <el-table-column v-for="k in itemKeys" :key="k" :prop="k" :label="itemLabels[k]||k"/>
   </el-table>
   <AnalysisPanel v-if="drawer&&tab==='reports'&&!detailLoading&&!detailError&&detail.id" :key="String(detail.id)" :report-id="String(detail.id)"/>
  </el-drawer>
  <el-dialog v-model="visible" title="新增检验标准" width="min(850px,95%)" :close-on-click-modal="false" :close-on-press-escape="!saving" :show-close="!saving">
   <el-form label-position="top" :disabled="saving" @submit.prevent>
    <el-form-item label="标准编码" required><el-input v-model="form.code" maxlength="64"/></el-form-item>
    <el-form-item label="标准名称" required><el-input v-model="form.name" maxlength="128"/></el-form-item>
    <el-form-item label="适用作物" required><el-input v-model="form.crop" maxlength="64"/></el-form-item>
    <el-form-item label="版本" required><el-input-number v-model="form.revision" :min="1" :max="2147483647"/></el-form-item>
    <el-form-item label="标准来源（真实文件或编号）" required><el-input v-model="form.sourceRef" maxlength="255"/></el-form-item>
    <el-form-item label="生效日期" required><el-date-picker v-model="form.effectiveDate" value-format="YYYY-MM-DD"/></el-form-item>
    <el-form-item label="失效日期"><el-date-picker v-model="form.expiryDate" value-format="YYYY-MM-DD"/></el-form-item>
    <h3>检测指标</h3>
    <div v-for="(item,i) in form.items" :key="i" class="mb-4">
     <el-row :gutter="8">
      <el-col :span="6"><el-input v-model="item.code" placeholder="指标编码"/></el-col>
      <el-col :span="6"><el-input v-model="item.name" placeholder="指标名称"/></el-col>
      <el-col :span="4"><el-input v-model="item.unit" placeholder="单位"/></el-col>
      <el-col :span="4"><el-input v-model="item.min" placeholder="下限"/></el-col>
      <el-col :span="4"><el-input v-model="item.max" placeholder="上限"/></el-col>
     </el-row>
     <el-checkbox v-model="item.required">必检</el-checkbox><el-button link type="danger" @click="form.items.splice(i,1)">移除</el-button>
    </div>
    <el-button :disabled="form.items.length>=100" @click="form.items.push(newItem())">添加指标</el-button>
   </el-form>
   <el-alert v-if="formError" :title="formError" type="warning" :closable="false"/>
   <template #footer><el-button :disabled="saving" @click="visible=false">取消</el-button><el-button type="primary" :loading="saving" @click="save">保存草稿</el-button></template>
  </el-dialog>
 </ContentWrap>
</template>
<script setup lang="ts">
import {useUserStore} from '@/store/modules/user'
const user=useUserStore()
const can=(role:string,action:string)=>user.getRoles.includes(role)&&user.getPermissions.has('seed:'+action)
import {displayBusinessValue,businessFieldLabel} from '../businessDisplay'
import AnalysisPanel from './AnalysisPanel.vue'
import StatisticsPanel from '../StatisticsPanel.vue'
import {ref,computed,onMounted,onBeforeUnmount,watch} from 'vue'
import {useRoute} from 'vue-router'
const route=useRoute()
import {ElMessage,ElMessageBox} from 'element-plus'
import {businessPage,businessDetail,businessWrite} from '@/api/seed/business'
import type {BusinessRow} from '@/api/seed/business'
defineOptions({name:'SeedQualityManagement'})
const tabs=[{key:'standards',label:'检验标准'},{key:'reports',label:'检验报告'},{key:'exceptions',label:'质量异常'},{key:'releases',label:'质量放行'}]
const relatedIds:Record<string,string>={batch_no:'batch_id',warehouse_name:'warehouse_id',processing_batch_no:'processing_batch_id'}
const columns:Record<string,string[][]>={
 standards:[['code','编码'],['name','标准名称'],['crop','作物'],['revision','版本'],['effective_date','生效日期'],['status','状态']],
 reports:[['report_no','报告编号'],['batch_no','加工批次编号'],['sample_no','样品编号'],['rule_result','规则判定'],['revision','版本'],['status','状态']],
 exceptions:[['batch_no','加工批次编号'],['reason','异常原因'],['disposition','处置方案'],['status','状态']],
 releases:[['batch_no','加工批次编号'],['released_qty','放行数量'],['unit','单位'],['released_at','放行时间'],['status','状态']]
}
const tab=ref('standards'),rows=ref<BusinessRow[]>([]),cursor=ref<string|null>(null),loading=ref(false),error=ref('')
const drawer=ref(false),detail=ref<BusinessRow>({}),detailLoading=ref(false),detailError=ref('')
const detailFields=computed(()=>Object.fromEntries(Object.entries(detail.value).filter(([k])=>k!=='items')))
const items=computed(()=>Array.isArray(detail.value.items)?detail.value.items as BusinessRow[]:[])
const itemKeys=computed(()=>items.value.length?Object.keys(items.value[0]):[])
const itemLabels:Record<string,string>={id:'ID',metric_code:'指标编码',metric_name:'指标名称',unit:'单位',min_value:'下限',max_value:'上限',required:'必检',standard_item_id:'指标ID',measured_value:'实测值',rule_result:'判定'}
const newItem=()=>({code:'',name:'',unit:'',min:'',max:'',required:true})
const blank=()=>({code:'',name:'',crop:'',revision:1,sourceRef:'',effectiveDate:'',expiryDate:'',items:[newItem()]})
const form=ref(blank()),visible=ref(false),saving=ref(false),formError=ref('')
let generation=0,detailGeneration=0,pendingPayload='',pendingKey=''
async function load(append=false){
 const token=++generation;loading.value=true;error.value=''
 try{const p=await businessPage(tab.value,append?cursor.value||undefined:undefined);if(token!==generation)return;rows.value=append?[...rows.value,...p.items]:p.items;cursor.value=p.nextCursor}
 catch{if(token===generation)error.value='查询失败，请检查权限。'}
 finally{if(token===generation)loading.value=false}
}
function reload(){rows.value=[];cursor.value=null;void load()}
async function inspect(row:BusinessRow){
 const token=++detailGeneration;drawer.value=true;detail.value={};detailLoading.value=true;detailError.value=''
 try{const d=await businessDetail(tab.value,String(row.id));if(token===detailGeneration)detail.value=d}
 catch{if(token===detailGeneration)detailError.value='详情读取失败'}
 finally{if(token===detailGeneration)detailLoading.value=false}
}
function openStandard(){if(!can('seed_quality_reviewer','standard:write'))return;if(saving.value)return;form.value=blank();formError.value='';pendingPayload='';pendingKey='';visible.value=true}
async function save(){
 if(!can('seed_quality_reviewer','standard:write'))return
 if(saving.value)return
 const f=form.value;formError.value=''
 const codes=new Set(f.items.map(i=>i.code.trim().toLowerCase()))
 const decimal=/^-?\d{1,12}(\.\d{1,6})?$/
 if(!f.code.trim()||!f.name.trim()||!f.crop.trim()||!f.sourceRef.trim()||!f.effectiveDate||(f.expiryDate&&f.expiryDate<f.effectiveDate)||f.items.length>100||!Number.isInteger(f.revision)||f.revision<1||!f.items.some(i=>i.required)||codes.size!==f.items.length||f.items.some(i=>!i.code.trim()||!i.name.trim()||!i.unit.trim()||(!i.min&&!i.max)||(i.min&&!decimal.test(i.min))||(i.max&&!decimal.test(i.max))||(i.min&&i.max&&Number(i.min)>Number(i.max)))){
  formError.value='请检查标准信息、日期、唯一指标编码、必检项及数值范围。';return
 }
 const data={...f,expiryDate:f.expiryDate||null,items:f.items.map(i=>({...i,min:i.min||null,max:i.max||null}))}
 const payload=JSON.stringify(data)
 if(payload!==pendingPayload){pendingPayload=payload;pendingKey=crypto.randomUUID()}
 saving.value=true
 try{await businessWrite('standards',data,pendingKey);visible.value=false;ElMessage.success('标准草稿已保存');reload()}
 catch{formError.value='保存失败，请检查标准内容和权限。'}
 finally{saving.value=false}
}
async function activate(row:BusinessRow){
 if(!can('seed_quality_reviewer','standard:activate'))return
 if(saving.value)return
 saving.value=true
 try{await ElMessageBox.confirm('确认启用该版本标准？','启用标准')}catch{saving.value=false;return}
 try{await businessWrite('standards/'+row.id+'/activate',{expectedVersion:row.version},crypto.randomUUID());reload()}
 catch{ElMessage.error('启用失败，请刷新后重试')}
 finally{saving.value=false}
}
function locateReport(){
 const id=route.query.exceptionId ?? route.query.reportId
 if(typeof id!=='string'||!/^[1-9]\d{0,18}$/.test(id))return false
 tab.value=route.query.exceptionId?'exceptions':'reports';reload();void inspect({id});return true
}
watch(()=>[route.query.reportId,route.query.exceptionId],()=>{detailGeneration++;drawer.value=false;detail.value={};locateReport()})
onMounted(()=>{if(!locateReport())reload()})
onBeforeUnmount(()=>{generation++;detailGeneration++})
</script>
