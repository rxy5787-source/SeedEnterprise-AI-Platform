<template>
 <el-card shadow="never">
  <h3>AI辅助质量分析</h3>
  <p>基于当前授权报告及关联检验标准生成说明，不替代人工审核。</p>
  <el-button type="primary" :loading="busy" @click="generate">生成分析</el-button>
  <el-button :disabled="busy" @click="load">刷新历史</el-button>
  <el-alert v-if="notice" :title="notice" type="info" :closable="false"/>
  <el-table :data="history">
   <el-table-column prop="create_time" label="分析时间"/>
   <el-table-column prop="report_version" label="报告版本"/>
   <el-table-column prop="status" label="状态"/>
   <el-table-column label="操作"><template #default="{row}"><el-button link @click="read(String(row.id))">查看</el-button></template></el-table-column>
  </el-table>
  <template v-if="current">
   <p>状态：{{current.status}} · {{current.model}}</p>
   <template v-if="output">
    <h4>分析摘要</h4><p>{{output.summary}}</p>
    <h4>指标说明</h4>
    <el-table :data="output.findings"><el-table-column prop="metricId" label="指标记录ID"/><el-table-column prop="explanation" label="说明"/></el-table>
    <h4>复核建议</h4><p v-for="(s,i) in output.reviewSuggestions" :key="i">{{s}}</p>
    <h4>局限</h4><p v-for="(s,i) in output.limitations" :key="i">{{s}}</p>
    <el-input v-model="comment" maxlength="2000" placeholder="补充反馈"/>
    <el-button v-for="r in ratings" :key="r.value" :disabled="feedbackBusy" @click="feedback(r.value)">{{r.label}}</el-button>
   </template>
  </template>
 </el-card>
</template>
<script setup lang="ts">
import {ref,computed,onMounted,onBeforeUnmount} from 'vue'
import request from '@/config/axios'
const props=defineProps<{reportId:string}>()
type Row=Record<string,unknown>
type Output={summary:string;findings:Row[];reviewSuggestions:string[];limitations:string[]}
const history=ref<Row[]>([]),current=ref<Row|null>(null),busy=ref(false),feedbackBusy=ref(false),notice=ref(''),comment=ref('')
const ratings=[{value:'HELPFUL',label:'有帮助'},{value:'UNHELPFUL',label:'无帮助'},{value:'INCORRECT',label:'存在错误'}]
let generation=0,key=''
const url=()=>'/seed/reports/'+props.reportId+'/ai-analyses'
const output=computed<Output|null>(()=>{if(current.value?.status!=='SUCCEEDED')return null;try{const raw=current.value.output_json;return (typeof raw==='string'?JSON.parse(raw):raw) as Output}catch{return null}})
async function load(){const token=generation;try{const rows=await request.get<Row[]>({url:url()});if(token===generation)history.value=rows}catch{if(token===generation)notice.value='无法读取分析历史'}}
async function generate(){if(busy.value)return;const token=++generation;busy.value=true;notice.value='';current.value=null;key=key||crypto.randomUUID();try{const row=await request.post<Row>({url:url(),data:{},headers:{'Idempotency-Key':key}});if(token!==generation)return;current.value=row;key='';await load()}catch{if(token===generation)notice.value='分析失败，请检查本地模型、权限及数据库迁移。'}finally{if(token===generation)busy.value=false}}
async function read(id:string){if(busy.value)return;const token=++generation;try{const row=await request.get<Row>({url:url()+'/'+id});if(token===generation)current.value=row}catch{if(token===generation)notice.value='分析记录不可用'}}
async function feedback(rating:string){if(feedbackBusy.value||!current.value||!output.value)return;feedbackBusy.value=true;try{await request.post({url:url()+'/'+current.value.id+'/feedback',data:{rating,comment:comment.value}});notice.value='反馈已提交';comment.value=''}catch{notice.value='反馈提交失败'}finally{feedbackBusy.value=false}}
onMounted(load)
onBeforeUnmount(()=>{generation++})
</script>
