<template>
 <ContentWrap>
  <h2>AI工作助手</h2>
  <p>描述工作需求，选择实际业务任务，再进入已有智能表单。助手不会自动提交业务。</p>
  <el-input v-model="question" type="textarea" :rows="4" maxlength="8000" placeholder="例如：我要录入质检报告，或者统计本月加工损耗"/>
  <el-button type="primary" @click="routeIntent">识别工作需求</el-button>
  <el-alert v-if="notice" :title="notice" type="info" :closable="false"/>
  <el-select v-model="intent" placeholder="选择工作类型">
   <el-option v-for="item in options" :key="item.id" :label="item.label" :value="item.id"/>
  </el-select>
  <el-button v-if="intent==='plan'" @click="go('/seed/production')">打开生产计划</el-button>
  <template v-else-if="intent==='stats'">
   <StatisticsPanel :allowed-kinds="['production','processing','quality','receipt']"/>
  </template>
  <template v-else-if="intent">
   <el-button :loading="loading" @click="load">查询我的对应待办</el-button>
   <el-table :data="tasks" empty-text="暂无已领取的匹配任务">
    <el-table-column prop="biz_id" label="业务编号"/>
    <el-table-column prop="create_time" label="创建时间"/>
    <el-table-column label="操作"><template #default="{row}"><el-button link type="primary" @click="openTask(row)">办理</el-button></template></el-table-column>
   </el-table>
   <el-button v-if="cursor" :loading="loading" @click="loadMore">加载更多</el-button>
   <el-button @click="go('/seed/tasks')">查看或领取其他任务</el-button>
  </template>
 </ContentWrap>
</template>
<script setup lang="ts">
import {ref,watch,onBeforeUnmount} from 'vue'
import {useRouter} from 'vue-router'
import {taskPage} from '@/api/seed/business'
import type {SeedTask} from '@/api/seed/business'
import StatisticsPanel from './StatisticsPanel.vue'
const router=useRouter()
const options=[
 {id:'plan',label:'生成生产计划',pattern:/生产计划|种植计划/},
 {id:'harvest:complete',label:'田间记录及收获',pattern:/田间|收获|播种|灌溉/},
 {id:'processing:complete',label:'加工登记',pattern:/加工|损耗/},
 {id:'report:submit',label:'质量检测录入',pattern:/质检|检测|检验/},
 {id:'receipt:confirm',label:'仓储入库',pattern:/入库|仓储/},
 {id:'stats',label:'业务统计',pattern:/统计|汇总|图表|报表|多少/}
]
const question=ref(''),intent=ref(''),notice=ref(''),loading=ref(false),tasks=ref<SeedTask[]>([]),cursor=ref<string|null>(null)
let generation=0
watch(intent,()=>{generation++;tasks.value=[];cursor.value=null;loading.value=false})
function routeIntent(){
 const matches=options.filter(x=>x.pattern.test(question.value))
 if(matches.some(x=>x.id==='stats'))intent.value='stats'
 else if(matches.length===1)intent.value=matches[0].id
 else{intent.value='';notice.value='无法唯一识别，请选择工作类型。';return}
 notice.value='已识别工作类型，请核对并选择实际任务。'
}
async function query(append:boolean){
 if(loading.value||!intent.value)return
 const token=++generation,action=intent.value;loading.value=true
 try{
  const page=await taskPage('mine',append?cursor.value||undefined:undefined)
  if(token!==generation)return
  const matched=page.items.filter(t=>t.status==='CLAIMED'&&t.action===action)
  tasks.value=append?[...tasks.value,...matched]:matched;cursor.value=page.nextCursor
  notice.value='仅展示已领取且匹配的任务；可继续加载或前往待办领取。'
 }catch{if(token===generation)notice.value='任务查询失败，请检查权限。'}
 finally{if(token===generation)loading.value=false}
}
function load(){void query(false)}
function loadMore(){void query(true)}
function go(path:string){void router.push(path)}
function openTask(row:SeedTask){
 const path=row.action==='processing:complete'?'/seed/processing':row.action==='receipt:confirm'?'/seed/warehouse':'/seed/tasks'
 void router.push({path,query:{taskId:row.id,bizId:row.biz_id}})
}
onBeforeUnmount(()=>{generation++})
</script>
