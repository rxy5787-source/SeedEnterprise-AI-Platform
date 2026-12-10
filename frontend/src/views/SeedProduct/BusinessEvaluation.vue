<template>
 <SeedPanel title="质检AI执行评估" description="本人已记录的质检分析，不含其他智能填表场景">
  <el-button :loading="busy" @click="load">刷新质检统计</el-button>
  <el-alert v-if="error" :title="error" type="warning" :closable="false"/>
  <div v-if="data" class="metrics">
   <SeedMetric label="已记录执行" :value="n('attempts')"/>
   <SeedMetric label="成功比例（已终结）" :value="rate(n('succeeded'),n('attempts')-n('running'))"/>
   <SeedMetric label="失败 / 失效 / 运行中" :value="n('failed')+' / '+n('stale')+' / '+n('running')"/>
   <SeedMetric label="平均执行耗时" :value="data.avg_ms==null?'暂无数据':(Number(data.avg_ms)/1000).toFixed(2)+' s'"/>
   <SeedMetric label="检索证据覆盖率" :value="rate(n('retrieved'),n('succeeded'))"/>
   <SeedMetric label="引用覆盖率" :value="rate(n('cited'),n('succeeded'))"/>
   <SeedMetric label="反馈覆盖率" :value="rate(n('rated'),n('succeeded'))"/>
   <SeedMetric label="有帮助比例（已反馈）" :value="rate(n('helpful'),n('rated'))"/>
   <SeedMetric label="错误反馈比例（已反馈）" :value="rate(n('incorrect'),n('rated'))"/>
  </div>
  <p>每次执行仅统计最新反馈。错误反馈比例不是模型真实错误率；未记录的请求、人工节省工时及其他Skill暂不统计。</p>
 </SeedPanel>
</template>
<script setup lang="ts">
import {ref,onMounted} from 'vue'
import request from '@/config/axios'
import SeedPanel from './components/SeedPanel.vue'
import SeedMetric from './components/SeedMetric.vue'
const data=ref<Record<string,number|null>>(),busy=ref(false),error=ref('')
function n(k:string){return Number(data.value?.[k]??0)}
function rate(a:number,b:number){return b>0?(100*a/b).toFixed(1)+'%':'暂无数据'}
async function load(){if(busy.value)return;busy.value=true;error.value='';data.value=undefined;try{const r=await request.get<{totals:Record<string,number|null>}>({url:'/seed/evaluation'});data.value=r.totals}catch{error.value='质检统计不可用，请检查权限及V003迁移。'}finally{busy.value=false}}
onMounted(load)
</script>
<style scoped>.metrics{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:16px}</style>
