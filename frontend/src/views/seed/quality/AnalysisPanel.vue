<template>
 <el-card shadow="never" class="mt-4">
  <h3>AI质检辅助解读</h3>
  <p>基于当前报告及关联标准，不能代替规则判定或人工审核。仅检索本人有权访问的质量检测及制度培训知识库。</p>
  <el-button type="primary" :loading="busy" @click="generate">生成分析</el-button>
  <el-button :disabled="busy" @click="history">刷新历史</el-button>
  <el-alert v-if="notice" :title="notice" type="info" :closable="false"/>
  <el-table :data="rows"><el-table-column prop="create_time" label="分析时间"/><el-table-column prop="report_version" label="报告版本"/><el-table-column prop="status" label="执行状态"/><el-table-column label="操作"><template #default="{row}"><el-button link :disabled="busy" @click="inspect(row.id)">查看</el-button></template></el-table-column></el-table>
  <template v-if="selected">
   <p>状态：{{selected.status}} · 模型：{{selected.model}}</p>
   <template v-if="output">
    <h4>分析摘要</h4><p>{{output.summary}}</p>
    <el-table :data="output.findings||[]"><el-table-column prop="metricId" label="实测记录ID"/><el-table-column prop="explanation" label="指标解释"/><el-table-column label="引用依据"><template #default="{row}"><el-button v-for="id in row.evidenceIds||[]" :key="id" link @click="activeEvidence=id">{{id}}</el-button><span v-if="!row.evidenceIds?.length">无知识引用</span></template></el-table-column></el-table>
    <h4>检索证据</h4>
    <p v-if="!evidence.length">没有可展示的知识库证据；请勿将分析视为制度依据。</p>
    <el-collapse v-model="activeEvidence" accordion>
     <el-collapse-item v-for="e in evidence" :key="e.evidenceId" :name="e.evidenceId" :title="e.name+' · '+e.evidenceId">
      <p>文档 {{e.documentId}} · 字符位置 {{e.startChar}}–{{e.endChar}}（起点含、终点不含）</p>
      <p style="white-space:pre-wrap">{{e.excerpt}}</p>
      <p>内容指纹：{{e.contentHash}}</p>
     </el-collapse-item>
    </el-collapse>
    <h4>复核建议</h4><p v-for="(s,i) in output.reviewSuggestions||[]" :key="i">{{s}}</p>
    <h4>局限</h4><p v-for="(s,i) in output.limitations||[]" :key="i">{{s}}</p>
    <el-radio-group v-model="rating"><el-radio value="HELPFUL">有帮助</el-radio><el-radio value="UNHELPFUL">无帮助</el-radio><el-radio value="INCORRECT">存在错误</el-radio></el-radio-group>
    <el-input v-model="comment" type="textarea" maxlength="2000" placeholder="补充反馈"/>
    <el-button :disabled="!rating||busy||sent" @click="feedback">提交反馈</el-button>
   </template>
  </template>
 </el-card>
</template>
<script setup lang="ts">
import {ref,computed,onMounted,onBeforeUnmount} from 'vue'
import request from '@/config/axios'
const props=defineProps<{reportId:string}>()
type Execution={id:string;status:string;model:string;output_json?:unknown;evidence_json?:unknown}
type Output={summary?:string;findings?:{metricId:string;explanation:string;evidenceIds?:string[]}[];reviewSuggestions?:string[];limitations?:string[]}
const rows=ref<Execution[]>([]),selected=ref<Execution|null>(null),busy=ref(false),notice=ref(''),rating=ref(''),comment=ref(''),sent=ref(false)
const activeEvidence=ref('')
type Evidence={evidenceId:string;name:string;documentId:string;startChar:number;endChar:number;excerpt:string;contentHash:string}
const evidence=computed<Evidence[]>(()=>{if(selected.value?.status!=='SUCCEEDED')return [];try{const raw=selected.value.evidence_json;const v=typeof raw==='string'?JSON.parse(raw):raw;return Array.isArray(v)?v.filter(e=>e&&typeof e.evidenceId==='string'&&typeof e.excerpt==='string'):[]}catch{return []}})
let alive=true,key=''
const url=()=>'/seed/reports/'+props.reportId+'/ai-analyses'
const output=computed<Output|null>(()=>{if(selected.value?.status!=='SUCCEEDED')return null;try{const v=selected.value.output_json;const o=typeof v==='string'?JSON.parse(v):v;return o&&typeof o==='object'?o as Output:null}catch{return null}})
function select(v:Execution){selected.value=v;activeEvidence.value='';rating.value='';comment.value='';sent.value=false}
async function history(){try{const data=await request.get<Execution[]>({url:url()});if(alive)rows.value=data}catch{if(alive)notice.value='分析历史读取失败，请检查权限或数据库迁移。'}}
async function generate(){if(busy.value)return;busy.value=true;notice.value='';if(!key)key=crypto.randomUUID();try{const data=await request.post<Execution>({url:url(),headers:{'Idempotency-Key':key},data:{},timeout:130000});if(!alive)return;select(data);key='';await history()}catch{if(alive)notice.value='分析请求失败，可重试同一请求或刷新历史。'}finally{if(alive)busy.value=false}}
async function inspect(id:string){if(busy.value)return;busy.value=true;try{const data=await request.get<Execution>({url:url()+'/'+id});if(alive)select(data)}catch{if(alive)notice.value='分析详情不可用。'}finally{if(alive)busy.value=false}}
async function feedback(){if(busy.value||sent.value||!selected.value||!rating.value)return;busy.value=true;try{await request.post({url:url()+'/'+selected.value.id+'/feedback',data:{rating:rating.value,comment:comment.value}});if(alive){sent.value=true;notice.value='反馈已记录'}}catch{if(alive)notice.value='反馈提交失败'}finally{if(alive)busy.value=false}}
onMounted(history)
onBeforeUnmount(()=>{alive=false})
</script>
