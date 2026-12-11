<template>
 <el-card shadow="never">
  <h3>业务智能统计</h3>
  <el-input v-model="question" placeholder="例如：本月加工损耗率是多少？"/>
  <el-button @click="interpret">识别统计需求</el-button>
  <el-form inline>
   <el-form-item label="统计主题"><el-select v-model="kind"><el-option v-for="k in allowedKinds" :key="k" :value="k" :label="titles[k]"/></el-select></el-form-item>
   <el-form-item label="开始日期"><el-date-picker v-model="start" value-format="YYYY-MM-DD"/></el-form-item>
   <el-form-item label="结束日期"><el-date-picker v-model="end" value-format="YYYY-MM-DD"/></el-form-item>
   <el-button type="primary" :loading="loading" :disabled="!kind||!start||!end" @click="run">确认并查询</el-button>
  </el-form>
  <el-alert v-if="notice" :title="notice" type="info" :closable="false"/>
  <template v-if="result">
   <p>{{result.scope}} · {{result.start}} 至 {{result.end}}</p>
   <el-table :data="result.rows">
    <el-table-column v-for="k in columns" :key="k" :prop="k" :label="labels[k]||k"/>
   </el-table>
   <h4>记录数量分布</h4>
   <div v-for="row in result.rows" :key="String(row.label)" class="stat-row">
    <span>{{row.label}}</span><el-progress :percentage="percentage(row.count)" :format="()=>String(row.count)"/>
   </div>
   <el-empty v-if="!result.rows.length" description="授权范围内没有符合条件的记录"/>
   <p v-for="line in result.limitations" :key="line">{{line}}</p>
   <el-button v-if="result.rows.length" @click="download">导出CSV</el-button>
  </template>
 </el-card>
</template>
<script setup lang="ts">
import {ref,computed,watch,onBeforeUnmount} from 'vue'
import request from '@/config/axios'
const props=defineProps<{allowedKinds:string[]}>()
const titles:Record<string,string>={production:'生产计划状态',processing:'加工损耗',quality:'质检报告结果',receipt:'质量放行状态'}
const labels:Record<string,string>={label:'状态/结果',count:'记录数',planned_qty:'计划产量(kg)',input_qty:'投入量(kg)',output_qty:'产出量(kg)',loss_qty:'损耗量(kg)',loss_rate:'损耗率(%)',released_qty:'放行量(kg)'}
type Result={rows:Record<string,unknown>[];scope:string;start:string;end:string;limitations:string[]}
const question=ref(''),kind=ref(props.allowedKinds[0]||''),start=ref(''),end=ref(''),notice=ref(''),loading=ref(false),result=ref<Result|null>(null)
let token=0
watch([kind,start,end],()=>{token++;result.value=null;loading.value=false})
const columns=computed(()=>Object.keys(result.value?.rows[0]||{}))
function date(d:Date){return [d.getFullYear(),String(d.getMonth()+1).padStart(2,'0'),String(d.getDate()).padStart(2,'0')].join('-')}
function interpret(){
 const q=question.value
 const patterns:Record<string,RegExp>={production:/生产计划|计划产量/,processing:/加工|损耗/,quality:/质检|检测|检验/,receipt:/放行|入库/}
 const matches=props.allowedKinds.filter(k=>patterns[k]?.test(q))
 if(matches.length===1)kind.value=matches[0]
 const now=new Date()
 if(q.includes('本月')){start.value=date(new Date(now.getFullYear(),now.getMonth(),1));end.value=date(now)}
 else if(q.includes('上月')){start.value=date(new Date(now.getFullYear(),now.getMonth()-1,1));end.value=date(new Date(now.getFullYear(),now.getMonth(),0))}
 notice.value=matches.length===1?'已识别预设统计主题，请核对日期及统计口径。':'无法唯一识别主题，请手动选择。'
}
async function run(){
 if(!props.allowedKinds.includes(kind.value)||!start.value||!end.value||start.value>end.value)return
 const current=++token;loading.value=true;result.value=null
 try{const data=await request.get<Result>({url:'/seed/statistics',params:{kind:kind.value,start:start.value,end:end.value}});if(current===token)result.value=data}
 catch{if(current===token)notice.value='查询失败，请检查日期范围及业务权限。'}
 finally{if(current===token)loading.value=false}
}
function percentage(v:unknown){const total=result.value?.rows.reduce((s,r)=>s+Number(r.count||0),0)||0;return total?Math.round(Number(v||0)*100/total):0}
function download(){
 if(!result.value)return
 const quote=(v:unknown)=>{let s=String(v??'');if(/^[=+\-@\t\r]/.test(s))s="'"+s;return '"'+s.replace(/"/g,'""')+'"'}
 const csv=[columns.value.map(k=>quote(labels[k]||k)).join(','),...result.value.rows.map(r=>columns.value.map(k=>quote(r[k])).join(','))].join('\r\n')
 const url=URL.createObjectURL(new Blob(['\uFEFF'+csv],{type:'text/csv;charset=utf-8'}))
 const a=document.createElement('a');a.href=url;a.download='seed-statistics.csv';a.click();URL.revokeObjectURL(url)
}
onBeforeUnmount(()=>{token++})
</script>
<style scoped>.stat-row{display:grid;grid-template-columns:120px 1fr;gap:12px;margin:12px 0}</style>
