<template>
 <el-form label-position="top" v-loading="loading">
  <h3>质量检测录入</h3>
  <el-form-item label="检验标准"><el-select v-model="standardId" filterable @change="selectStandard"><el-option v-for="s in standards" :key="String(s.id)" :value="String(s.id)" :label="String(s.name)+' / '+String(s.crop)+' / V'+String(s.revision)"/></el-select></el-form-item>
  <el-form-item label="报告编号"><el-input v-model="reportNo" maxlength="64"/></el-form-item>
  <el-form-item label="样品编号"><el-input v-model="sampleNo" maxlength="64"/></el-form-item>
  <el-form-item label="检测时间"><el-date-picker v-model="testedAt" type="datetime" value-format="YYYY-MM-DDTHH:mm:ss"/></el-form-item>
  <el-table :data="metrics">
   <el-table-column prop="name" label="检测指标"/>
   <el-table-column prop="unit" label="单位"/>
   <el-table-column prop="range" label="标准范围"/>
   <el-table-column label="实测值"><template #default="{row}"><el-input v-model="row.value" :placeholder="row.required?'必填':'选填'"/></template></el-table-column>
  </el-table>
  <el-form-item label="审核部门ID"><el-input v-model="department"/></el-form-item>
  <el-alert v-if="error" :title="error" type="warning" :closable="false"/>
  <el-button type="primary" :loading="saving" :disabled="loading||!metrics.length" @click="save">提交检验报告</el-button>
 </el-form>
</template>
<script setup lang="ts">
import {ref,onMounted,onBeforeUnmount} from 'vue'
import {businessPage,businessDetail,businessWrite} from '@/api/seed/business'
import type {SeedTask,BusinessRow} from '@/api/seed/business'
const props=defineProps<{task:SeedTask;detail:BusinessRow}>()
const emit=defineEmits<{(e:'completed'):void}>()
const standards=ref<BusinessRow[]>([]),standardId=ref(''),reportNo=ref(''),sampleNo=ref(''),testedAt=ref(''),department=ref('')
const metrics=ref<{id:string;name:string;unit:string;range:string;required:boolean;value:string}[]>([])
const loading=ref(false),saving=ref(false),error=ref('')
let generation=0,previous='',key=''
async function load(){
 loading.value=true
 try{let before:string|undefined;const all:BusinessRow[]=[];for(let i=0;i<50;i++){const p=await businessPage('standards',before);all.push(...p.items.filter(s=>s.status==='ACTIVE'));if(!p.nextCursor)break;before=p.nextCursor}standards.value=all}
 catch{error.value='无法读取检验标准'}finally{loading.value=false}
}
async function selectStandard(){
 const token=++generation;metrics.value=[];error.value='';loading.value=true
 try{const d=await businessDetail('standards',standardId.value);if(token!==generation)return;if(d.status!=='ACTIVE'||!Array.isArray(d.items))throw new Error('invalid standard');metrics.value=(d.items as BusinessRow[]).map(i=>({id:String(i.id),name:String(i.metric_name),unit:String(i.unit),range:String(i.min_value??'不限')+' ～ '+String(i.max_value??'不限'),required:i.required===true||String(i.required)==='1',value:''}))}
 catch{if(token===generation)error.value='标准指标读取失败'}finally{if(token===generation)loading.value=false}
}
async function save(){
 if(saving.value||loading.value)return
 error.value=''
 const decimal=/^-?\d{1,12}(\.\d{1,6})?$/
 if(props.task.status!=='CLAIMED'||props.detail.version===undefined||!standardId.value||!reportNo.value.trim()||!sampleNo.value.trim()||!testedAt.value||!(/^[1-9]\d*$/.test(department.value))||!metrics.value.length||metrics.value.some(m=>(m.required&&!m.value.trim())||(m.value.trim()&&!decimal.test(m.value.trim())))){error.value='请检查报告信息、必检指标、实测值及审核部门';return}
 const data={expectedVersion:props.detail.version,taskId:props.task.id,taskVersion:props.task.version,standardId:standardId.value,reportNo:reportNo.value,sampleNo:sampleNo.value,testedAt:testedAt.value,reviewerDeptId:department.value,items:metrics.value.filter(m=>m.value.trim()).map(m=>({standardItemId:m.id,value:m.value.trim(),unit:m.unit}))}
 const payload=JSON.stringify(data);if(payload!==previous){previous=payload;key=crypto.randomUUID()}
 saving.value=true
 try{await businessWrite('processing-batches/'+props.task.biz_id+'/reports',data,key);emit('completed')}catch{error.value='提交失败，请检查标准适用性、检测数据及任务版本。'}finally{saving.value=false}
}
onMounted(load)
onBeforeUnmount(()=>{generation++})
</script>
