<template>
 <SeedPanel title="AI业务效果评估" description="本人已记录的质检、智能填表及统一助手反馈">
  <h3>质检AI执行评估</h3>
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
  <h3>智能填表Skill使用统计</h3>
  <el-button :loading="skillBusy" @click="loadSkills">刷新Skill统计</el-button>
  <el-alert v-if="skillError" :title="skillError" type="warning" :closable="false"/>
  <el-table :data="skills" :empty-text="skillError ? '统计读取失败或部分不可用' : '暂无已记录执行'">
   <el-table-column label="业务场景"><template #default="{row}">{{names[row.skill]||row.skill}}</template></el-table-column>
   <el-table-column prop="attempts" label="执行次数"/>
   <el-table-column prop="succeeded" label="成功"/>
   <el-table-column prop="failed" label="失败"/>
   <el-table-column prop="running" label="运行中"/>
   <el-table-column prop="confirmed" label="确认采用"/>
   <el-table-column prop="discarded" label="主动放弃"/>
   <el-table-column prop="unknown_usage" label="使用结果未知"/>
   <el-table-column label="反馈采纳率"><template #default="{row}">{{rate(Number(row.confirmed),Number(row.confirmed)+Number(row.discarded))}}</template></el-table-column>
   <el-table-column label="使用反馈覆盖率"><template #default="{row}">{{rate(Number(row.confirmed)+Number(row.discarded),Number(row.succeeded))}}</template></el-table-column>
   <el-table-column label="字段修改率"><template #default="{row}">{{rate(Number(row.modified_fields),Number(row.applied_fields))}}</template></el-table-column>
   <el-table-column label="成功率"><template #default="{row}">{{rate(Number(row.succeeded),Number(row.attempts)-Number(row.running))}}</template></el-table-column>
   <el-table-column label="平均耗时"><template #default="{row}">{{row.avg_ms==null?'暂无数据':(Number(row.avg_ms)/1000).toFixed(2)+' s'}}</template></el-table-column>
  </el-table>
  <p>仅统计本人已记录的草稿生成请求；成功不代表员工采纳或业务提交成功。反馈采纳率=确认采用/已反馈；字段修改率=已确认草稿的修改字段数/实际填入字段数。未知结果不计入采纳率，字段数为客户端上报。</p>
  <h3>业务操作耗时对照</h3>
  <el-button :loading="timingBusy" @click="loadTiming">刷新耗时样本</el-button>
  <el-alert v-if="timingError" :title="timingError" type="warning" :closable="false"/>
  <el-table :data="timings" :empty-text="timingError ? '统计读取失败或部分不可用' : '暂无成功登记的耗时样本'">
   <el-table-column label="业务场景"><template #default="{row}">{{timingNames[row.scene]||row.scene}}</template></el-table-column>
   <el-table-column label="操作方式"><template #default="{row}">{{row.mode==='MANUAL'?'纯人工':'AI辅助'}}</template></el-table-column>
   <el-table-column prop="samples" label="样本数"/>
   <el-table-column label="平均耗时（秒）"><template #default="{row}">{{(Number(row.avg_ms)/1000).toFixed(2)}}</template></el-table-column>
  </el-table>
  <p>从打开表单至保存成功的客户端上报耗时，包含等待及停顿；仅本人五类业务成功样本（田间记录包含整个收获表单），非随机对照实验，不代表因果节省工时。</p>
  <h3>统一助手运行与模型反馈（最近7天）</h3>
  <el-button :loading="assistantBusy" @click="loadAssistant">刷新助手统计</el-button>
  <el-alert v-if="assistantError" :title="assistantError" type="warning" :closable="false"/>
  <el-table :data="runtimeRows" :empty-text="assistantError ? '统计读取失败或部分不可用' : '暂无执行记录'">
   <el-table-column prop="operation" label="操作"/>
   <el-table-column prop="total" label="调用次数"/>
   <el-table-column prop="returned_count" label="正常返回"/>
   <el-table-column prop="failed_count" label="失败"/>
   <el-table-column prop="unknown_count" label="结果未知"/>
   <el-table-column prop="running_count" label="执行中"/>
  </el-table>
  <p v-if="routeSummary">意图反馈 {{routeSummary.feedbackCount}} 条；一致 {{routeSummary.matchedCount}} 条；纠正 {{routeSummary.correctedCount}} 条；澄清 {{routeSummary.clarifiedCount}} 条。</p>
  <el-table :data="knowledgeRows" :empty-text="assistantError ? '统计读取失败或部分不可用' : '暂无知识评价'">
   <el-table-column prop="verdict" label="回答评价"/>
   <el-table-column prop="citation_verdict" label="引用评价"/>
   <el-table-column prop="sample_count" label="样本数"/>
  </el-table>
  <p>正常返回不代表业务成功；意图与知识评价仅反映主动反馈样本。</p>
  <h3>统一助手字段提取评价（最近7天）</h3>
  <el-button :loading="fieldBusy" @click="loadFields">刷新字段评价</el-button>
  <el-alert v-if="fieldError" :title="fieldError" type="warning" :closable="false"/>
  <el-table :data="fieldRows" :empty-text="fieldError ? '统计读取失败或部分不可用' : '暂无真实字段评价'">
   <el-table-column label="业务场景"><template #default="{row}">{{names[row.skill]||row.skill}}</template></el-table-column>
   <el-table-column prop="field" label="字段"/>
   <el-table-column prop="correct" label="正确"/>
   <el-table-column prop="incorrect" label="错误" sortable/>
   <el-table-column prop="unsure" label="待核实"/>
   <el-table-column label="已核实一致率"><template #default="{row}">{{rate(row.correct,row.correct+row.incorrect)}}</template></el-table-column>
  </el-table>
  <p>仅统计本人主动评价的字段；待核实不计入一致率，未评价字段不计入样本。不代表总体准确率或最终业务保存结果。</p>
  <h3>正式业务保存结果对照（最近7天）</h3>
  <el-button :loading="outcomeBusy" @click="loadOutcomes">刷新业务结果</el-button>
  <el-alert v-if="outcomeError" :title="outcomeError" type="warning" :closable="false"/>
  <div v-for="scene in outcomes" :key="scene.skill">
   <h4>{{names[scene.skill]||scene.skill}}：{{scene.samples}} 份关联业务记录</h4>
   <p v-if="scene.truncated||scene.invalidSamples">统计最多最近1000份；{{scene.truncated?'存在截断；':''}}无法解析样本 {{scene.invalidSamples}} 份。</p>
   <el-table :data="outcomeRows(scene)" empty-text="暂无实际保存结果">
    <el-table-column prop="field" label="字段或记录类型"/>
    <el-table-column v-for="status in outcomeStates" :key="status.key" :label="status.label"><template #default="{row}">{{row.counts[status.key]??0}}</template></el-table-column>
   </el-table>
  </div>
  <p>仅统计本人已关联统一助手草稿的正式业务保存结果；一致不等于正确，修改不等于错误。多行记录按行或字段计数，不与业务记录份数混用。未映射项不一定由人工新增。</p>
 </SeedPanel>
</template>
<script setup lang="ts">
import {ref,onMounted} from 'vue'
import request from '@/config/axios'
import SeedPanel from './components/SeedPanel.vue'
import SeedMetric from './components/SeedMetric.vue'
const data=ref<Record<string,number|null>>(),busy=ref(false),error=ref('')
function diagnostic(label:string,e:unknown){const detail=e instanceof Error?e.message:typeof e==='string'?e:'未知错误';return label+'读取失败：'+detail+'。当前统计不可用，不代表零样本。'}
function n(k:string){return Number(data.value?.[k]??0)}
function rate(a:number,b:number){return b>0?(100*a/b).toFixed(1)+'%':'暂无数据'}
async function load(){if(busy.value)return;busy.value=true;error.value='';data.value=undefined;try{const r=await request.get<{totals:Record<string,number|null>}>({silent:true,url:'/seed/evaluation'});data.value=r.totals}catch(e){error.value=diagnostic('质检统计',e)}finally{busy.value=false}}
const names:Record<string,string>={production:'生产计划',processing:'加工登记',field_records:'田间记录',inspection:'质检填表',receipt:'仓储入库'}
const skills=ref<Record<string,unknown>[]>([]),skillBusy=ref(false),skillError=ref('')
async function loadSkills(){if(skillBusy.value)return;skillBusy.value=true;skillError.value='';skills.value=[];try{const r=await request.get<{rows:Record<string,unknown>[]}>({silent:true,url:'/seed/evaluation/skills'});skills.value=r.rows}catch(e){skillError.value=diagnostic('Skill统计',e)}finally{skillBusy.value=false}}
const timingNames:Record<string,string>={receipt:'仓储入库',production:'新建生产计划',processing:'加工登记',harvest:'收获及田间记录',inspection:'质量检测'}
const timings=ref<Record<string,unknown>[]>([]),timingBusy=ref(false),timingError=ref('')
async function loadTiming(){if(timingBusy.value)return;timingBusy.value=true;timingError.value='';timings.value=[];try{const r=await request.get<{rows:Record<string,unknown>[]}>({silent:true,url:'/seed/evaluation/timing'});timings.value=r.rows}catch(e){timingError.value=diagnostic('耗时统计',e)}finally{timingBusy.value=false}}
type FieldCount={skill:string;field_name:string;verdict:string;sample_count:number}
type FieldRow={skill:string;field:string;correct:number;incorrect:number;unsure:number}
const fieldRows=ref<FieldRow[]>([]),fieldBusy=ref(false),fieldError=ref('')
async function loadFields(){
 if(fieldBusy.value)return
 fieldBusy.value=true;fieldError.value='';fieldRows.value=[]
 try{
  const rows=await request.get<FieldCount[]>({silent:true,url:'/seed/assistant/snapshots/field-metrics'})
  const groups=new Map<string,FieldRow>()
  for(const r of rows){
   const key=JSON.stringify([r.skill,r.field_name])
   const row=groups.get(key)||{skill:r.skill,field:r.field_name,correct:0,incorrect:0,unsure:0}
   const count=Number(r.sample_count)
   if(r.verdict==='CORRECT')row.correct+=count
   else if(r.verdict==='INCORRECT')row.incorrect+=count
   else if(r.verdict==='UNSURE')row.unsure+=count
   groups.set(key,row)
  }
  fieldRows.value=[...groups.values()].sort((a,b)=>b.incorrect-a.incorrect||a.skill.localeCompare(b.skill)||a.field.localeCompare(b.field))
 }catch(e){fieldError.value=diagnostic('字段评价',e)}
 finally{fieldBusy.value=false}
}
const assistantBusy=ref(false),assistantError=ref('')
const runtimeRows=ref<Record<string,unknown>[]>([]),knowledgeRows=ref<Record<string,unknown>[]>([])
const routeSummary=ref<{feedbackCount:number;matchedCount:number;correctedCount:number;clarifiedCount:number}>()
async function loadAssistant(){
 if(assistantBusy.value)return
 assistantBusy.value=true;assistantError.value='';runtimeRows.value=[];knowledgeRows.value=[];routeSummary.value=undefined
 try{
  const results=await Promise.allSettled([
   request.get<Record<string,unknown>[]>({silent:true,url:'/seed/assistant/metrics'}),
   request.get<{feedbackCount:number;matchedCount:number;correctedCount:number;clarifiedCount:number}>({silent:true,url:'/seed/assistant/route-metrics'}),
   request.get<Record<string,unknown>[]>({silent:true,url:'/seed/assistant/knowledge-metrics'})
  ] as const)
  if(results[0].status==='fulfilled')runtimeRows.value=results[0].value
  if(results[1].status==='fulfilled')routeSummary.value=results[1].value
  if(results[2].status==='fulfilled')knowledgeRows.value=results[2].value
  assistantError.value=results.flatMap((r,i)=>r.status==='rejected'?[diagnostic(['运行统计','意图统计','知识统计'][i],r.reason)]:[]).join('；')
 }finally{assistantBusy.value=false}
}
type OutcomeScene={skill:string;samples:number;truncated:boolean;invalidSamples:number;fields:Record<string,Record<string,number>>}
const outcomes=ref<OutcomeScene[]>([]),outcomeBusy=ref(false),outcomeError=ref('')
const outcomeStates=[{key:'UNCHANGED',label:'一致'},{key:'CHANGED',label:'修改'},{key:'NOT_EXTRACTED',label:'未提取'},{key:'REMOVED',label:'移除'},{key:'RETAINED',label:'保留'},{key:'UNMATCHED',label:'未匹配'},{key:'DUPLICATE',label:'重复指标'},{key:'UNMAPPED_FINAL',label:'最终未映射'}]
function outcomeRows(scene:OutcomeScene){return Object.entries(scene.fields).map(([field,counts])=>({field,counts}))}
async function loadOutcomes(){
 if(outcomeBusy.value)return
 outcomeBusy.value=true;outcomeError.value='';outcomes.value=[]
 try{outcomes.value=await request.get<OutcomeScene[]>({silent:true,url:'/seed/assistant/outcomes/metrics'})}
 catch(e){outcomeError.value=diagnostic('业务结果统计',e)}
 finally{outcomeBusy.value=false}
}
onMounted(()=>{void load();void loadSkills();void loadTiming();void loadFields();void loadAssistant();void loadOutcomes()})
</script>
<style scoped>.metrics{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:16px}</style>
