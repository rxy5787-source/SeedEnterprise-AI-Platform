<template>
 <ContentWrap>
  <h2>批次全链路追溯</h2>
  <p>按生产或加工批次查询已授权的业务来源及去向。</p>
  <el-form inline @submit.prevent="search">
   <el-form-item label="批次类型"><el-select v-model="type" style="width:160px" :disabled="!types.length" placeholder="无授权类型" @change="loadBatches(false)"><el-option v-for="t in types" :key="t.value" :label="t.label" :value="t.value"/></el-select></el-form-item>
   <el-form-item label="批次"><el-select v-model="id" filterable style="width:260px" :loading="listLoading" :disabled="!types.length" :no-data-text="error ? '查询失败' : '暂无授权范围内的批次'"><el-option v-for="b in batches" :key="String(b.id)" :value="String(b.id)" :label="String(b.batch_no)+' / '+String(b.id)"/></el-select></el-form-item>
   <el-button v-if="cursor" @click="loadBatches(true)">更多批次</el-button>
   <el-button type="primary" native-type="submit" :loading="loading" :disabled="!id">查询追溯</el-button>
  </el-form>
  <el-alert v-if="error" :title="error" type="error" :closable="false"/>
  <el-alert v-if="result" title="仅展示当前账号有权查看的记录；缺少节点不代表业务记录不存在。" type="info" :closable="false"/>
  <el-alert v-if="result?.limited" title="查询达到数量上限，当前结果并非完整链路。" type="warning" :closable="false"/>
  <div v-if="result" v-loading="loading" class="trace-grid">
   <section v-for="stage in stages" :key="stage.key" class="trace-stage">
    <h3>{{stage.label}}</h3>
    <el-empty v-if="!nodes(stage.key).length" description="无可见记录" :image-size="36"/>
    <el-card v-for="n in nodes(stage.key)" :key="n.id" shadow="never" class="mb-2">
     <strong>{{name(n)}}</strong><p>ID：{{n.id}}</p><el-tag v-if="n.data.status">{{n.data.status}}</el-tag>
     <div v-for="e in incoming(n)" :key="e.fromResource+e.fromId+e.relation" class="trace-link">← {{stageName(e.fromResource)}} {{e.fromId}} · {{relationLabels[e.relation]||e.relation}}</div>
     <el-button link type="primary" @click="selected=n;drawer=true">查看详情</el-button>
    </el-card>
   </section>
  </div>
  <el-drawer v-model="drawer" title="追溯节点详情" size="min(680px,95%)">
   <el-descriptions v-if="selected" :column="1" border><el-descriptions-item v-for="(v,k) in selected.data" :key="k" :label="String(k)">{{typeof v==='object'?JSON.stringify(v):v}}</el-descriptions-item></el-descriptions>
  </el-drawer>
 </ContentWrap>
</template>
<script setup lang="ts">
import {ref,computed,watch,onBeforeUnmount} from 'vue'
import {useUserStore} from '@/store/modules/user'
import request from '@/config/axios'
import {businessPage} from '@/api/seed/business'
import type {BusinessRow} from '@/api/seed/business'
defineOptions({name:'SeedBatchTrace'})
interface Node {resource:string;id:string;data:BusinessRow}
interface Edge {fromResource:string;fromId:string;toResource:string;toId:string;relation:string}
interface Trace {nodes:Node[];edges:Edge[];limited:boolean}
const stages=[{key:'plans',label:'生产计划'},{key:'production-batches',label:'生产批次'},{key:'processing-batches',label:'加工批次'},{key:'reports',label:'质量检验'},{key:'exceptions',label:'质量异常'},{key:'releases',label:'质量放行'},{key:'receipts',label:'仓储入库'},{key:'inventory',label:'库存批次'}]
const relationLabels:Record<string,string>={harvest:'收获',processing:'加工',inspection:'检验',exception:'异常',release:'放行',receipt:'入库',stock:'库存'}
const user=useUserStore()
const can=(role:string,action:string)=>user.getRoles.includes(role)&&user.getPermissions.has('seed:'+action)
const demo=()=>can('seed_demo_viewer','demo:read')
const types=computed(()=>[
 {value:'production',label:'生产批次',allowed:demo()||can('seed_production_operator','harvest:complete')||can('seed_processing_operator','processing:complete')},
 {value:'processing',label:'加工批次',allowed:demo()||can('seed_processing_operator','processing:complete')||can('seed_quality_operator','report:submit')}
].filter(t=>t.allowed))
const listLoading=ref(false)
const type=ref(''),id=ref(''),batches=ref<BusinessRow[]>([]),cursor=ref<string|null>(null)
const result=ref<Trace|null>(null),loading=ref(false),error=ref(''),drawer=ref(false),selected=ref<Node|null>(null)
let listToken=0,traceToken=0
const nodes=(key:string)=>result.value?.nodes.filter(n=>n.resource===key)||[]
const incoming=(n:Node)=>result.value?.edges.filter(e=>e.toResource===n.resource&&e.toId===n.id)||[]
const stageName=(key:string)=>stages.find(s=>s.key===key)?.label||key
const name=(n:Node)=>String(n.data.batch_no||n.data.plan_no||n.data.report_no||n.data.receipt_no||stageName(n.resource))
async function loadBatches(append=false){
 const token=++listToken
 if(!append){id.value='';result.value=null;batches.value=[];cursor.value=null;traceToken++;loading.value=false}
 error.value=''
 if(!types.value.some(t=>t.value===type.value)){listLoading.value=false;error.value='当前账号没有生产或加工批次查询权限，请联系管理员。';return}
 listLoading.value=true
 try{const p=await businessPage(type.value==='production'?'production-batches':'processing-batches',append?cursor.value||undefined:undefined);if(token!==listToken)return;batches.value=append?[...batches.value,...p.items]:p.items;cursor.value=p.nextCursor}
 catch{if(token===listToken)error.value='批次列表请求失败，请检查接口响应及角色权限。'}
 finally{if(token===listToken)listLoading.value=false}
}
async function search(){
 if(!id.value)return
 const token=++traceToken;loading.value=true;error.value='';result.value=null
 try{const r=await request.get<Trace>({url:'/seed/trace/'+id.value,params:{type:type.value}});if(token===traceToken)result.value=r}
 catch{if(token===traceToken)error.value='追溯查询失败，请检查批次及权限'}
 finally{if(token===traceToken)loading.value=false}
}
watch(()=>types.value.map(t=>t.value).join(','),()=>{
 if(!types.value.some(t=>t.value===type.value))type.value=types.value[0]?.value||''
 void loadBatches(false)
},{immediate:true})
onBeforeUnmount(()=>{listToken++;traceToken++})
</script>
<style scoped>
.trace-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:16px;margin-top:16px}
.trace-stage{min-width:0;border:1px solid var(--el-border-color);border-radius:8px;padding:12px}
.trace-link{font-size:12px;color:var(--el-text-color-secondary);overflow-wrap:anywhere;margin:8px 0}
</style>
