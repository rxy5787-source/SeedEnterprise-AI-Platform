<template>
 <ContentWrap>
  <div class="work-assistant">
  <h2>AI工作助手</h2>
  <p>描述业务需求，选择真实任务，生成待人工确认的草稿。不会自动提交业务。</p>
  <div class="work-flow"><span>01 描述需求</span><span>02 确认业务与任务</span><span>03 生成并核对草稿</span></div>
  <section class="work-input">
  <h3>今天需要办理什么业务？</h3>
  <p>选择常用场景，或直接输入自己的工作需求。示例仅填入文本，不会自动办理业务。</p>
  <div class="work-examples">
   <el-button v-for="example in workExamples" :key="example.label" :disabled="busy" @click="fillExample(example.text)">{{example.label}}</el-button>
  </div>
  <p class="work-hint">业务查询读取授权记录；业务办理需要对应岗位权限；制度规范问题可使用企业知识检索。</p>
  <el-input v-model="question" type="textarea" :rows="4" maxlength="8000" :disabled="busy" placeholder="例如：登记加工记录，投入500公斤，产出480公斤"/>
  <div>
   <label>导入业务资料（单文件，最大8MB） <input type="file" accept=".xlsx,.docx,.pdf,.png,.jpg,.jpeg,.txt,.csv,.tsv" :disabled="busy" @change="importDocument"/></label>
   <p v-if="documentName">已导入：{{documentName}}。请核对提取文本，再识别需求。</p>
  </div>
  <el-button type="primary" :loading="busy" :disabled="!question.trim()" @click="identify">识别工作需求</el-button>
  <el-button :loading="busy" :disabled="!question.trim()||question.length>500" @click="searchKnowledge">检索企业知识</el-button>
  <el-button :disabled="busy" @click="router.push('/seed/tasks')">查看业务待办</el-button>
  </section>
  <section v-if="taskResultsVisible" class="work-result">
   <h3>真实业务待办</h3>
   <p>以下为当前账号可访问的待办任务；本人待办与可领取任务各最多读取5页，每页20条。</p>
   <el-alert v-if="taskQueryError" :title="taskQueryError" type="warning" :closable="false"/>
   <el-table :data="taskResults" v-loading="busy" empty-text="本次未读取到待办记录">
    <el-table-column prop="id" label="任务编号"/>
    <el-table-column label="业务编号 / 关联记录"><template #default="{row}">{{ row.business_no || ('关联记录 ' + row.biz_id) }}</template></el-table-column>
    <el-table-column label="计划 / 批次详情"><template #default="{row}"><el-button link type="primary" :disabled="busy" @click="inspectPendingTask(row)">查看详情</el-button></template></el-table-column>
    <el-table-column label="业务类型"><template #default="{row}">{{taskTypeLabels[row.biz_type]||row.biz_type}}</template></el-table-column>
    <el-table-column label="下一步操作"><template #default="{row}">{{taskActionLabels[row.action]||row.action}}</template></el-table-column>
    <el-table-column label="状态"><template #default="{row}">{{row.status==='CLAIMED'?'已领取':row.status==='OPEN'?'待领取':row.status}}</template></el-table-column>
   </el-table>
   <el-dialog v-model="pendingDetailVisible" title="授权业务详情" width="min(680px, 95vw)">
    <el-alert v-if="pendingDetailError" :title="pendingDetailError" type="warning" :closable="false"/>
    <el-descriptions v-loading="pendingDetailBusy" :column="1" border>
     <el-descriptions-item v-for="(value,key) in pendingDetail" :key="key" :label="pendingFieldLabels[String(key)]||String(key)">{{value}}</el-descriptions-item>
    </el-descriptions>
    <p v-if="!pendingDetailBusy&&!pendingDetailError&&!Object.keys(pendingDetail).length">未返回可展示的业务字段。</p>
    <el-button v-if="pendingTask?.status==='CLAIMED'" :disabled="pendingDetailBusy" @click="router.push({path:'/seed/tasks',query:{taskId:pendingTask?.id}})">前往办理该任务</el-button>
    <el-button v-else :disabled="pendingDetailBusy" @click="router.push({path:'/seed/tasks',query:{taskId:pendingTask?.id,scope:'available'}})">前往待办领取</el-button>
   </el-dialog>
   <p v-if="taskResultsMore">查询可能尚未覆盖全部记录，请前往业务待办继续分页查看。</p>
   <el-button :disabled="busy" @click="router.push('/seed/tasks')">前往业务待办办理</el-button>
  </section>
  <section v-if="knowledge" class="work-result">
   <h3>企业知识回答</h3>
   <p style="white-space:pre-wrap">{{knowledge.answer}}</p>
   <p v-if="!knowledge.evidence.length">未找到相关证据，请调整关键词或联系知识库管理员。</p>
   <el-card v-for="item in knowledge.evidence" :key="item.evidenceId" shadow="never">
    <strong>{{item.name}} {{knowledge.citationIds.includes(item.evidenceId)?'（已引用）':''}}</strong>
    <p>原文位置：{{item.startChar}}–{{item.endChar}} · 相关度 {{item.score}}</p>
    <p style="white-space:pre-wrap">{{item.excerpt}}</p>
   </el-card>
   <p>知识参考不自动填入业务实测值，请核对原文。</p>
   <div v-if="knowledge.knowledgeExecutionId">
    <el-select v-model="knowledgeVerdict" placeholder="评价回答" :disabled="knowledgeRated||knowledgeRatingBusy">
     <el-option label="有帮助" value="HELPFUL"/><el-option label="无帮助" value="UNHELPFUL"/><el-option label="回答错误" value="INCORRECT"/>
    </el-select>
    <el-select v-model="citationVerdict" :disabled="knowledgeRated||knowledgeRatingBusy">
     <el-option label="尚未核查" value="NOT_CHECKED"/>
     <el-option label="引用支持回答" value="SUPPORTED" :disabled="!knowledge.citationIds.length"/>
     <el-option label="引用不支持回答" value="UNSUPPORTED" :disabled="!knowledge.citationIds.length"/>
    </el-select>
    <el-button :disabled="busy||knowledgeRated||knowledgeRatingBusy||!knowledgeVerdict" @click="rateKnowledge">提交评价</el-button>
    <p v-if="knowledgeRated">评价已记录</p><p v-if="knowledgeRatingError">{{knowledgeRatingError}}</p>
   </div>
  </section>
  <details class="work-tools"><summary>历史工作、运行统计与辅助工具</summary><div class="work-tool-buttons">
  <el-button :disabled="busy" @click="loadKnowledgeMetrics">知识回答评价统计</el-button>
  <el-dialog v-model="knowledgeMetricsVisible" title="最近7天知识回答评价">
   <el-alert v-if="knowledgeMetricsError" :title="knowledgeMetricsError" type="warning" :closable="false"/>
   <el-table :data="knowledgeMetrics" v-loading="knowledgeMetricsBusy" empty-text="暂无真实评价">
    <el-table-column prop="verdict" label="回答评价"/><el-table-column prop="citation_verdict" label="引用评价"/><el-table-column prop="sample_count" label="样本数"/>
   </el-table>
   <p>仅统计员工主动反馈，不代表总体回答或引用准确率。</p>
  </el-dialog>
  <el-button :disabled="busy" @click="loadMetrics">我的运行统计</el-button>
  <el-button :disabled="busy" @click="loadRouteMetrics">意图识别反馈统计</el-button>
  <el-dialog v-model="routeMetricsVisible" title="最近7天意图识别反馈">
   <el-alert v-if="routeMetricsError" :title="routeMetricsError" type="warning" :closable="false"/>
   <div v-loading="routeMetricsBusy">
    <template v-if="routeMetrics">
     <p>反馈样本 {{routeMetrics.feedbackCount}} · 一致 {{routeMetrics.matchedCount}} · 纠正 {{routeMetrics.correctedCount}} · 待澄清 {{routeMetrics.clarifiedCount}}</p>
     <p>已分类反馈一致率：{{routeMetrics.agreementRate==null?'暂无样本':(routeMetrics.agreementRate*100).toFixed(1)+'%'}}</p>
     <el-table :data="routeMetrics.pairs" empty-text="暂无真实反馈">
      <el-table-column prop="predicted_skill" label="AI预测技能"/>
      <el-table-column prop="selected_skill" label="人工确认技能"/>
      <el-table-column prop="sample_count" label="样本数"/>
     </el-table>
    </template>
   </div>
   <p>仅统计主动确认的样本；澄清请求不计入已分类一致率，不代表总体准确率。</p>
  </el-dialog>
  <el-dialog v-model="metricsVisible" title="最近7天助手运行统计">
   <el-alert v-if="metricsError" :title="metricsError" type="warning" :closable="false"/>
   <el-table :data="metrics" v-loading="metricsBusy" empty-text="暂无真实执行记录">
    <el-table-column label="操作"><template #default="{row}">{{operationLabels[row.operation]||row.operation}}</template></el-table-column>
    <el-table-column prop="total" label="调用"/>
    <el-table-column prop="returned_count" label="正常返回"/>
    <el-table-column prop="failed_count" label="失败"/>
    <el-table-column prop="unknown_count" label="未知"/>
    <el-table-column prop="running_count" label="执行中"/>
    <el-table-column label="平均返回耗时"><template #default="{row}">{{row.avg_return_ms==null?'—':(Number(row.avg_return_ms)/1000).toFixed(2)+' 秒'}}</template></el-table-column>
   </el-table>
   <p>统计来自本人服务端执行记录，不代表意图准确率、业务保存成功率或实际提效。</p>
  </el-dialog>
  <el-button :disabled="busy" @click="loadSnapshots()">历史业务草稿</el-button>
  <el-button v-if="session" :disabled="busy||sessionBusy" @click="loadSnapshots(session.id)">当前会话草稿</el-button>
  <el-dialog v-model="snapshotVisible"  :title="snapshotSessionId ? '当前会话草稿（只读）' : '历史业务草稿（只读）'" @closed="snapshotDetail=undefined;snapshotRows=[];snapshotEpoch++">
   <el-alert v-if="snapshotError" :title="snapshotError" type="warning" :closable="false"/>
   <el-table :data="snapshotRows" v-loading="snapshotBusy">
    <el-table-column label="业务类型"><template #default="{row}">{{labels[row.skill]||row.skill}}</template></el-table-column>
    <el-table-column prop="created_at" label="生成时间"/>
    <el-table-column label="操作"><template #default="{row}"><el-button :disabled="snapshotBusy" @click="readSnapshot(row.id)">查看</el-button></template></el-table-column>
   </el-table>
   <el-table v-if="snapshotDetail" :data="Object.entries(snapshotDetail.fields||{}).map(([field,value])=>({field,value:JSON.stringify(value)}))">
    <el-table-column prop="field" label="字段"/><el-table-column prop="value" label="历史提取值"/>
   </el-table>
   <p>仅显示当前仍有权限的草稿。历史结果不能直接提交，请重新生成并核对业务表单。</p>
  </el-dialog>
  <el-button :disabled="busy" @click="loadHistory">我的执行历史</el-button>
  <el-dialog v-model="historyVisible" title="我的最近执行记录" width="min(850px, 95vw)">
   <el-alert v-if="historyError" :title="historyError" type="warning" :closable="false"/>
   <el-button :loading="historyBusy" @click="loadHistory">刷新</el-button>
   <el-table :data="history" v-loading="historyBusy" empty-text="暂无执行记录">
    <el-table-column label="操作"><template #default="{row}">{{operationLabels[row.operation]||row.operation}}</template></el-table-column>
    <el-table-column label="状态"><template #default="{row}">{{statusLabels[row.status]||row.status}}</template></el-table-column>
    <el-table-column prop="started_at" label="开始时间"/>
    <el-table-column label="耗时"><template #default="{row}">{{row.duration_ms==null?'—':(row.duration_ms/1000).toFixed(2)+' 秒'}}</template></el-table-column>
   </el-table>
   <p>正常返回仅表示接口执行结束，不代表业务已保存。结果未知的操作请重新核对，不会自动重放。</p>
  </el-dialog>
  <el-button :disabled="busy||sessionBusy||!question.trim()" @click="saveSession">保存工作上下文</el-button>
  <el-button :disabled="busy||sessionBusy" @click="listSessions">历史工作</el-button>
  <el-button v-if="session" :disabled="busy||sessionBusy" @click="loadRevisions">上下文版本</el-button>
  <el-dialog v-model="revisionVisible" title="历史上下文版本">
   <el-alert v-if="revisionError" :title="revisionError" type="warning" :closable="false"/>
   <el-table :data="revisions" v-loading="sessionBusy">
    <el-table-column prop="version" label="版本"/>
    <el-table-column prop="created_at" label="保存时间"/>
    <el-table-column label="操作"><template #default="{row}">
     <el-popconfirm title="将历史文本载入编辑区？未保存的当前文本会被替换。" @confirm="restoreRevision(row.version)">
      <template #reference><el-button :disabled="busy||sessionBusy">载入文本</el-button></template>
     </el-popconfirm>
    </template></el-table-column>
   </el-table>
   <p>载入不会覆盖数据库版本；核对后主动保存才会创建新版本。</p>
  </el-dialog>
  <el-dialog v-model="sessionVisible" title="历史工作（仅本人）">
   <el-alert v-if="sessionError" :title="sessionError" type="warning" :closable="false"/>
   <el-table :data="sessions" v-loading="sessionBusy">
    <el-table-column prop="id" label="会话编号"/>
    <el-table-column prop="updated_at" label="更新时间"/>
    <el-table-column label="操作"><template #default="{row}">
     <el-button :disabled="busy||sessionBusy" @click="restoreSession(row.id)">恢复</el-button>
     <el-popconfirm title="确认删除此工作上下文？" @confirm="deleteSession(row)"><template #reference><el-button :disabled="busy||sessionBusy">删除</el-button></template></el-popconfirm>
    </template></el-table-column>
   </el-table>
   <p>恢复后须重新识别需求和校验任务权限，不恢复旧模型回答或授权证据。</p>
  </el-dialog>
  <el-button :disabled="busy||sessionBusy" @click="reset">重新开始</el-button>
  <el-button :disabled="busy" @click="showStats=!showStats">业务统计</el-button>
  </div>
  <StatisticsPanel v-if="showStats" :allowed-kinds="['production','processing','quality','receipt']"/>
  </details>
  <el-alert v-if="phase!=='idle'" :title="phaseLabels[phase]+' · 本次工作已调用 '+calls+' / 20 次接口'" type="info" :closable="false"/>
  <el-button v-if="failed && !busy && calls<20 && retryAction" @click="retry">重试失败步骤</el-button>
  <el-alert v-if="notice" :title="notice" type="info" :closable="false"/>
  <el-alert v-if="error" :title="error" type="error" :closable="false"/>
  <template v-if="options.length">
   <el-select v-model="skill" :disabled="busy" placeholder="确认业务类型" @change="choose">
    <el-option v-for="item in options" :key="item" :label="labels[item]||item" :value="item"/>
   </el-select>
  </template>
  <el-button v-if="routeExecutionId && skill && !routeConfirmed" :disabled="busy||feedbackBusy" @click="confirmRoute">确认当前业务类型正确</el-button>
  <p v-if="routeConfirmed">本次意图反馈已记录。</p>
  <p v-if="feedbackError">{{feedbackError}}</p>
  <template v-if="plan?.requiresTask">
   <el-table :data="candidates" highlight-current-row @current-change="selectTask" empty-text="暂无匹配的已领取任务">
    <el-table-column prop="businessId" label="关联记录编号"/>
    <el-table-column prop="taskId" label="任务编号"/>
   </el-table>
   <el-button v-if="plan.nextCursor" :disabled="busy" @click="loadTasks(true)">加载更多</el-button>
   <el-button :disabled="busy" @click="router.push('/seed/tasks')">前往待办</el-button>
  </template>
  <el-button v-if="skill && skill!=='knowledge' && plan" type="primary" :loading="busy" :disabled="plan.requiresTask&&!selected" @click="generate">生成业务草稿</el-button>
  <section v-if="skill && skill!=='knowledge' && plan">
   <el-button :disabled="busy" @click="run(fetchGuidance)">刷新业务规范参考</el-button>
   <el-alert v-if="guidanceError" :title="guidanceError" type="warning" :closable="false"/>
   <template v-if="guidance">
    <h3>当前业务的企业规范参考</h3>
    <p style="white-space:pre-wrap">{{guidance.answer}}</p>
    <el-collapse>
     <el-collapse-item v-for="item in guidance.evidence" :key="item.evidenceId" :title="item.name">
      <p style="white-space:pre-wrap">{{item.excerpt}}</p>
     </el-collapse-item>
    </el-collapse>
    <p>仅供人工核对，不会将制度中的示例数值或阈值写入业务草稿。</p>
   </template>
  </section>
  <template v-if="draft">
   <h3>03 · 待确认草稿</h3>
   <el-button :disabled="busy" @click="showDraftVersions=!showDraftVersions">本次工作草稿版本（{{draftVersions.length}}）</el-button>
   <section v-if="showDraftVersions">
    <el-select v-model="compareVersion" placeholder="选择历史版本">
     <el-option v-for="v in draftVersions" :key="v.version" :label="'版本 '+v.version" :value="v.version"/>
    </el-select>
    <el-table :data="draftDiff()" empty-text="请选择历史版本">
     <el-table-column prop="field" label="字段"/>
     <el-table-column prop="before" label="历史提取值"/>
     <el-table-column prop="after" label="当前提取值"/>
    </el-table>
    <p>仅比较模型输出变化，不代表人工确认准确率。历史草稿不可直接提交。</p>
   </section>
   <el-alert title="以下为AI提取结果，不代表业务数据已保存。" type="warning" :closable="false"/>
   <el-table :data="Object.entries(draft.fields).map(([field,value])=>({field,value}))">
    <el-table-column prop="field" label="字段"/>
    <el-table-column label="提取内容"><template #default="{row}"><pre style="white-space:pre-wrap">{{typeof row.value==='string'?row.value:JSON.stringify(row.value,null,2)}}</pre></template></el-table-column>
    <el-table-column v-if="draft.draftExecutionId" label="人工核对" min-width="240"><template #default="{row}">
     <el-button v-for="v in fieldVerdicts" :key="v.value" size="small" :disabled="busy||fieldReviewBusy||!!fieldReviews[row.field]" @click="reviewField(row.field,v.value)">{{v.label}}</el-button>
     <span v-if="fieldReviews[row.field]">已记录</span>
    </template></el-table-column>
   </el-table>
   <p v-if="fieldReviewError">{{fieldReviewError}}</p>
   <p>字段评价仅表示人工核对意见，不代表业务已保存。</p>
   <p v-for="issue in draft.issues" :key="issue">{{issue}}</p>
   <p v-for="item in draft.clarification?.questions||[]" :key="item.field">{{item.question}}</p>
   <el-input v-model="supplement" type="textarea" :disabled="busy" maxlength="8000" placeholder="补充缺失信息或明确更正原始描述"/>
   <el-button :loading="busy" :disabled="!supplement.trim()" @click="refine">补充并重新生成</el-button>
   <el-button :disabled="busy" @click="openBusiness">前往业务表单核对</el-button>
  </template>
 </div>
 </ContentWrap>
</template>
<script setup lang="ts">
import {ref,onBeforeUnmount,watch} from 'vue'
import {useRouter} from 'vue-router'
import request from '@/config/axios'
import {stageDraft,type AssistantDraft} from './assistantHandoff'
import StatisticsPanel from './StatisticsPanel.vue'
import {taskPage,businessDetail,type SeedTask,type BusinessRow} from '@/api/seed/business'
type Candidate={taskId:string;businessId:string;businessType:string;taskVersion:number}
type Plan={routeExecutionId?:string;status:string;skill?:string;options:string[];requiresTask?:boolean;candidates?:Candidate[];nextCursor?:string|null}
type Draft=AssistantDraft & {draftExecutionId?:string;clarification?:{questions:{field:string;question:string}[]}}
const router=useRouter()
const labels:Record<string,string>={production:'生产计划',processing:'加工登记',field_records:'田间记录',inspection:'质量检测',receipt:'仓储入库',knowledge:'企业知识问答'}
const question=ref(''),supplement=ref(''),skill=ref(''),notice=ref(''),error=ref(''),busy=ref(false),showStats=ref(false)
const workExamples=[
 {label:'我的待办',text:'查询我的待处理业务任务'},
 {label:'生产任务',text:'查询待处理的生产任务'},
 {label:'加工任务',text:'查询待处理的加工任务'},
 {label:'质量任务',text:'查询待处理的质量任务'},
 {label:'仓储任务',text:'查询待处理的仓储任务'},
 {label:'加工登记草稿',text:'请帮我生成加工登记草稿，我将补充实际投入、产出、损耗和批次信息。'},
 {label:'检测报告草稿',text:'请帮我生成检测报告录入草稿，我将补充真实样品编号和实测指标。'},
 {label:'企业质量规范',text:'企业质量管理制度有哪些要求？'}
]
function fillExample(text:string){
 if(busy.value)return
 question.value=text
 documentName.value=''
 notice.value='已填入示例，请补充实际业务信息后点击识别工作需求。'
 error.value=''
}
const options=ref<string[]>([]),plan=ref<Plan>(),candidates=ref<Candidate[]>([]),selected=ref<Candidate>(),draft=ref<Draft>()
const draftVersions=ref<{version:number;fields:Record<string,unknown>}[]>([])
const showDraftVersions=ref(false),compareVersion=ref<number>()
let draftSequence=0
function clearDraftVersions(){draftVersions.value=[];compareVersion.value=undefined;showDraftVersions.value=false;draftSequence=0}
const fieldVerdicts=[{value:'CORRECT',label:'正确'},{value:'INCORRECT',label:'错误'},{value:'UNSURE',label:'待核实'}]
const fieldReviews=ref<Record<string,string>>({}),fieldReviewBusy=ref(false),fieldReviewError=ref('')
async function reviewField(field:string,verdict:string){
 const id=draft.value?.draftExecutionId
 if(!id||fieldReviewBusy.value||fieldReviews.value[field])return
 fieldReviewBusy.value=true;fieldReviewError.value=''
 try{await request.post({url:'/seed/assistant/snapshots/'+id+'/field-feedback',data:{field,verdict}});if(draft.value?.draftExecutionId===id)fieldReviews.value={...fieldReviews.value,[field]:verdict}}
 catch{if(draft.value?.draftExecutionId===id)fieldReviewError.value='评价保存失败或字段已评价'}
 finally{fieldReviewBusy.value=false}
}
function recordDraft(value:Draft){
 fieldReviews.value={};fieldReviewError.value=''
 draftVersions.value=[...draftVersions.value,{version:++draftSequence,fields:JSON.parse(JSON.stringify(value.fields))}].slice(-10)
 draft.value=value
}
function draftDiff(){
 const old=draftVersions.value.find(v=>v.version===compareVersion.value)
 if(!old||!draft.value)return []
 const current=draft.value.fields as Record<string,unknown>
 const display=(v:unknown)=>v===undefined?'（缺失）':JSON.stringify(v)
 return [...new Set([...Object.keys(old.fields),...Object.keys(current)])].filter(k=>display(old.fields[k])!==display(current[k])).map(k=>({field:k,before:display(old.fields[k]),after:display(current[k])}))
}
type Evidence={evidenceId:string;name:string;startChar:number;endChar:number;score:number;excerpt:string}
type Knowledge={knowledgeExecutionId?:string;status:string;evidence:Evidence[];answer:string;citationIds:string[]}
const knowledge=ref<Knowledge>()
const knowledgeVerdict=ref(''),citationVerdict=ref('NOT_CHECKED'),knowledgeRated=ref(false),knowledgeRatingBusy=ref(false),knowledgeRatingError=ref('')
watch(knowledge,()=>{knowledgeVerdict.value='';citationVerdict.value='NOT_CHECKED';knowledgeRated.value=false;knowledgeRatingError.value=''})
async function rateKnowledge(){
 const id=knowledge.value?.knowledgeExecutionId
 if(!id||knowledgeRatingBusy.value||knowledgeRated.value||!knowledgeVerdict.value)return
 knowledgeRatingBusy.value=true;knowledgeRatingError.value=''
 try{await request.post({url:'/seed/assistant/knowledge-feedback',data:{executionId:id,verdict:knowledgeVerdict.value,citationVerdict:citationVerdict.value}});if(knowledge.value?.knowledgeExecutionId===id)knowledgeRated.value=true}
 catch{if(knowledge.value?.knowledgeExecutionId===id)knowledgeRatingError.value='评价保存失败'}
 finally{knowledgeRatingBusy.value=false}
}
const knowledgeMetricsVisible=ref(false),knowledgeMetricsBusy=ref(false),knowledgeMetricsError=ref(''),knowledgeMetrics=ref<{verdict:string;citation_verdict:string;sample_count:number}[]>([])
async function loadKnowledgeMetrics(){
 if(knowledgeMetricsBusy.value)return
 knowledgeMetricsVisible.value=true;knowledgeMetricsBusy.value=true;knowledgeMetricsError.value='';knowledgeMetrics.value=[]
 try{knowledgeMetrics.value=await request.get<{verdict:string;citation_verdict:string;sample_count:number}[]>({url:'/seed/assistant/knowledge-metrics'})}
 catch{knowledgeMetricsError.value='评价统计暂不可用'}
 finally{knowledgeMetricsBusy.value=false}
}
function searchKnowledge(){return run(fetchKnowledge)}
async function fetchKnowledge(token:number){if(question.value.length>500){notice.value='知识问题请精简至500字以内';return;}knowledge.value=undefined;budget('knowledge');const result=await request.post<Knowledge>({url:'/seed/assistant/knowledge',data:{text:question.value}});if(token===epoch)knowledge.value=result}
const guidance=ref<Knowledge>(),guidanceError=ref('')
async function fetchGuidance(token:number){
 const current=skill.value
 guidance.value=undefined;guidanceError.value=''
 try{
  budget('guidance');const result=await request.get<Knowledge>({url:'/seed/assistant/skills/'+current+'/guidance'})
  if(token===epoch&&skill.value===current)guidance.value=result
 }catch{if(token===epoch)guidanceError.value='业务规范暂不可用，可继续人工核对草稿。'}
}
const documentName=ref('')
function importDocument(event:Event){
 const input=event.target as HTMLInputElement
 const file=input.files?.[0];input.value=''
 if(!file||busy.value)return
 if(!/\.(xlsx|docx|pdf|png|jpg|jpeg|txt|csv|tsv)$/i.test(file.name)||file.size>8*1024*1024||!file.size){error.value='文件格式或大小不符合要求';return}
 return run(async token=>{
  const data=new FormData();data.append('file',file)
  budget('document');const result=await request.post<{text:string}>({url:'/seed/assistant/document',data,headers:{'Content-Type':'multipart/form-data'}})
  if(token!==epoch)return
  if(typeof result.text!=='string'||!result.text.trim())throw Error('未提取到有效文本')
  const combined=[question.value,result.text].filter(Boolean).join('\n')
  if(combined.length>8000)throw Error('累计文本超过8000字符，请分段导入')
  question.value=combined;documentName.value=file.name
  clearDraft();plan.value=undefined;skill.value='';options.value=[];selected.value=undefined;candidates.value=[];knowledge.value=undefined;guidance.value=undefined;guidanceError.value=''
  notice.value='资料已提取，请核对原件并补充办理需求，再识别工作意图。'
 },'document')
}
type Phase='idle'|'routing'|'planning'|'knowledge'|'guidance'|'document'|'draft'|'ready'|'failed'
const phase=ref<Phase>('idle'),calls=ref(0),failed=ref(false)
const phaseLabels:Record<Phase,string>={idle:'待输入',routing:'识别意图',planning:'匹配任务',knowledge:'检索并回答',guidance:'检索规范',document:'解析文件',draft:'生成草稿',ready:'等待人工操作',failed:'执行失败'}
type Execution={id:string;operation:string;status:string;started_at:string;duration_ms:number|null}
const historyVisible=ref(false),historyBusy=ref(false),historyError=ref(''),history=ref<Execution[]>([])
const operationLabels:Record<string,string>={plan:'意图识别',draft:'草稿生成',knowledge:'知识检索与回答',document:'文件解析'}
const statusLabels:Record<string,string>={RUNNING:'执行中',SUCCEEDED:'正常返回',FAILED:'执行失败',UNKNOWN:'结果未知'}
type Metric={operation:string;total:number;returned_count:number;failed_count:number;unknown_count:number;running_count:number;avg_return_ms:number|null}
const metricsVisible=ref(false),metricsBusy=ref(false),metricsError=ref(''),metrics=ref<Metric[]>([])
async function loadMetrics(){
 if(metricsBusy.value)return
 metricsVisible.value=true;metricsBusy.value=true;metricsError.value='';metrics.value=[]
 try{metrics.value=await request.get<Metric[]>({url:'/seed/assistant/metrics'})}
 catch{metricsError.value='运行统计暂不可用'}
 finally{metricsBusy.value=false}
}
type RouteMetrics={feedbackCount:number;matchedCount:number;correctedCount:number;clarifiedCount:number;agreementRate:number|null;pairs:{predicted_skill:string;selected_skill:string;sample_count:number}[]}
const routeMetricsVisible=ref(false),routeMetricsBusy=ref(false),routeMetricsError=ref(''),routeMetrics=ref<RouteMetrics>()
async function loadRouteMetrics(){
 if(routeMetricsBusy.value)return
 routeMetricsVisible.value=true;routeMetricsBusy.value=true;routeMetricsError.value='';routeMetrics.value=undefined
 try{routeMetrics.value=await request.get<RouteMetrics>({url:'/seed/assistant/route-metrics'})}
 catch{routeMetricsError.value='意图反馈统计暂不可用'}
 finally{routeMetricsBusy.value=false}
}
type Snapshot={id:string;skill:string;created_at:string;fields?:Record<string,unknown>}
const snapshotVisible=ref(false),snapshotBusy=ref(false),snapshotError=ref(''),snapshotRows=ref<Snapshot[]>([]),snapshotDetail=ref<Snapshot>()
const snapshotSessionId=ref<string>()
let snapshotEpoch=0
async function loadSnapshots(sessionId?:string){
 if(snapshotBusy.value)return
 const token=++snapshotEpoch
 snapshotSessionId.value=sessionId;snapshotVisible.value=true;snapshotBusy.value=true;snapshotError.value='';snapshotRows.value=[];snapshotDetail.value=undefined
 try{const rows=await request.get<Snapshot[]>({url:'/seed/assistant/snapshots',params:sessionId?{sessionId}:undefined});if(token===snapshotEpoch&&snapshotVisible.value)snapshotRows.value=rows}
 catch{if(token===snapshotEpoch)snapshotError.value='历史草稿暂不可用'}
 finally{snapshotBusy.value=false}
}
async function readSnapshot(id:string){
 if(snapshotBusy.value)return
 const token=++snapshotEpoch
 snapshotBusy.value=true;snapshotDetail.value=undefined;snapshotError.value=''
 try{const row=await request.get<Snapshot>({url:'/seed/assistant/snapshots/'+id});if(token===snapshotEpoch&&snapshotVisible.value)snapshotDetail.value=row}
 catch{if(token===snapshotEpoch)snapshotError.value='草稿不可用或权限已变化'}
 finally{snapshotBusy.value=false}
}
let historyEpoch=0
async function loadHistory(){
 if(historyBusy.value)return
 historyVisible.value=true;historyBusy.value=true;historyError.value='';history.value=[]
 const token=++historyEpoch
 try{const rows=await request.get<Execution[]>({url:'/seed/assistant/executions'});if(token===historyEpoch&&historyVisible.value)history.value=rows}
 catch{if(token===historyEpoch)historyError.value='执行记录暂不可用'}
 finally{if(token===historyEpoch)historyBusy.value=false}
}
type SavedSession={id:string;version:number;updated_at?:string;input_text?:string}
const session=ref<SavedSession>(),sessions=ref<SavedSession[]>([]),sessionBusy=ref(false),sessionVisible=ref(false),sessionError=ref('')
const revisionVisible=ref(false),revisionError=ref(''),revisions=ref<{version:number;created_at:string}[]>([])
async function loadRevisions(){
 const current=session.value
 if(!current||busy.value||sessionBusy.value)return
 sessionBusy.value=true;revisionVisible.value=true;revisionError.value='';revisions.value=[]
 try{const rows=await request.get<{version:number;created_at:string}[]>({url:'/seed/assistant/sessions/'+current.id+'/revisions'});if(session.value===current&&revisionVisible.value)revisions.value=rows}
 catch{revisionError.value='历史版本暂不可用'}
 finally{sessionBusy.value=false}
}
async function restoreRevision(version:number){
 const current=session.value
 if(!current||busy.value||sessionBusy.value)return
 sessionBusy.value=true;revisionError.value=''
 try{
  const row=await request.get<{input_text:string}>({url:'/seed/assistant/sessions/'+current.id+'/revisions/'+version})
  if(session.value!==current||!revisionVisible.value||typeof row.input_text!=='string')return
  question.value=row.input_text;clearDraft();plan.value=undefined;selected.value=undefined;candidates.value=[];options.value=[];skill.value='';knowledge.value=undefined;guidance.value=undefined;revisionVisible.value=false;notice.value='历史文本已载入，请重新识别需求；尚未保存'
 }catch{revisionError.value='历史版本不可用'}
 finally{sessionBusy.value=false}
}
async function saveSession(){
 if(busy.value||sessionBusy.value||!question.value.trim())return
 sessionBusy.value=true;error.value=''
 const current=session.value,text=question.value
 try{
  const data={text,version:current?.version}
  const result=current?await request.put<SavedSession>({url:'/seed/assistant/sessions/'+current.id,data}):await request.post<SavedSession>({url:'/seed/assistant/sessions',data})
  if(question.value===text&&session.value===current){session.value=result;notice.value='工作上下文已保存'}
 }catch{error.value='保存失败，请检查会话版本或重新打开'}
 finally{sessionBusy.value=false}
}
async function listSessions(){
 if(sessionBusy.value)return
 sessionVisible.value=true;sessionBusy.value=true;sessionError.value='';sessions.value=[]
 try{sessions.value=await request.get<SavedSession[]>({url:'/seed/assistant/sessions'})}
 catch{sessionError.value='历史工作暂不可用'}
 finally{sessionBusy.value=false}
}
async function restoreSession(id:string){
 if(busy.value||sessionBusy.value)return
 sessionBusy.value=true;sessionError.value=''
 try{
  const row=await request.get<SavedSession>({url:'/seed/assistant/sessions/'+id})
  if(!sessionVisible.value||typeof row.input_text!=='string')return
  reset();question.value=row.input_text;session.value=row;sessionVisible.value=false;notice.value='上下文已恢复，请重新识别工作需求'
 }catch{sessionError.value='会话不可用'}
 finally{sessionBusy.value=false}
}
async function deleteSession(row:SavedSession){
 if(busy.value||sessionBusy.value)return
 sessionBusy.value=true;sessionError.value=''
 try{await request.delete({url:'/seed/assistant/sessions/'+row.id,params:{version:row.version}});sessions.value=sessions.value.filter(s=>s.id!==row.id);if(session.value?.id===row.id)session.value=undefined}
 catch{sessionError.value='删除失败，请刷新历史记录'}
 finally{sessionBusy.value=false}
}
const routeExecutionId=ref(''),routeConfirmed=ref(false),feedbackBusy=ref(false),feedbackError=ref('')
function clearRouteFeedback(){routeExecutionId.value='';routeConfirmed.value=false;feedbackError.value=''}
async function confirmRoute(){
 if(!routeExecutionId.value||!skill.value||busy.value||feedbackBusy.value||routeConfirmed.value)return
 const id=routeExecutionId.value,chosen=skill.value
 feedbackBusy.value=true;feedbackError.value=''
 try{await request.post({url:'/seed/assistant/route-feedback',data:{executionId:id,selectedSkill:chosen}});if(routeExecutionId.value===id)routeConfirmed.value=true}
 catch{if(routeExecutionId.value===id)feedbackError.value='反馈保存失败，请重试'}
 finally{feedbackBusy.value=false}
}
let epoch=0
let retryAction:((token:number)=>Promise<void>)|undefined
let retryPhase:Phase='idle'
function budget(next:Phase){if(calls.value>=20)throw Error('本次工作已达到20次接口调用上限，请重新开始');calls.value++;phase.value=next}
async function run(action:(token:number)=>Promise<void>,kind:Phase='planning'){
 if(busy.value)return
 const token=++epoch;busy.value=true;error.value='';failed.value=false;retryAction=undefined;phase.value=kind
 try{await action(token);if(token===epoch)phase.value='ready'}
 catch(e){if(token===epoch){phase.value='failed';failed.value=true;retryAction=kind==='document'?undefined:action;retryPhase=kind;error.value=e instanceof Error?e.message:'请求失败，请重试'}}
 finally{if(token===epoch)busy.value=false}
}
function retry(){if(retryAction)void run(retryAction,retryPhase)}
watch(question,()=>{if(!busy.value){taskResultsVisible.value=false;taskResults.value=[];clearDraftVersions();clearRouteFeedback();clearDraft();knowledge.value=undefined;guidance.value=undefined;plan.value=undefined;selected.value=undefined;candidates.value=[];options.value=[];skill.value='';failed.value=false;retryAction=undefined;phase.value='idle'}},{flush:'sync'})
function clearDraft(){draft.value=undefined;supplement.value=''}
function reset(){taskResultsVisible.value=false;taskResults.value=[];clearDraftVersions();clearRouteFeedback();session.value=undefined;calls.value=0;phase.value='idle';failed.value=false;retryAction=undefined;documentName.value='';guidance.value=undefined;guidanceError.value='';knowledge.value=undefined;epoch++;busy.value=false;question.value='';skill.value='';options.value=[];plan.value=undefined;candidates.value=[];selected.value=undefined;notice.value='';error.value='';clearDraft()}
const taskTypeLabels:Record<string,string>={plan:'生产计划',production_batch:'生产批次',processing_batch:'加工批次',report:'检测报告',exception:'质量异常',release:'放行记录'}
const taskActionLabels:Record<string,string>={'plan:review':'审批生产计划','harvest:complete':'登记收获','processing:complete':'登记加工','report:submit':'提交质量检验','report:review':'审核检测报告','exception:handle':'处置质量异常','exception:decide':'确认处置决策','receipt:confirm':'确认仓储入库'}
const pendingFieldLabels:Record<string,string>={plan_no:'生产计划编号',batch_no:'批次编号',variety_name:'种子品种',site_name:'生产基地',planned_qty:'计划产量',harvest_qty:'收获数量',unit:'单位',report_no:'检测报告编号',sample_no:'样品编号',status:'业务状态'}
const pendingResources:Record<string,string>={plan:'plans',production_batch:'production-batches',processing_batch:'processing-batches',report:'reports',exception:'exceptions',release:'releases'}
const pendingDetailVisible=ref(false),pendingDetailBusy=ref(false),pendingDetailError=ref(''),pendingDetail=ref<BusinessRow>({}),pendingTask=ref<SeedTask>()
let pendingDetailEpoch=0
async function inspectPendingTask(row:SeedTask){
 if(busy.value||pendingDetailBusy.value)return
 const token=++pendingDetailEpoch
 pendingTask.value=row;pendingDetail.value={};pendingDetailError.value='';pendingDetailVisible.value=true;pendingDetailBusy.value=true
 try{
  const resource=pendingResources[row.biz_type]
  if(!resource)throw Error('unsupported')
  const result=await businessDetail(resource,row.biz_id)
  if(token!==pendingDetailEpoch||!pendingDetailVisible.value)return
  pendingDetail.value=Object.fromEntries(Object.entries(result).filter(([key,value])=>Object.prototype.hasOwnProperty.call(pendingFieldLabels,key)&&value!=null&&['string','number','boolean'].includes(typeof value)))
 }catch{if(token===pendingDetailEpoch)pendingDetailError.value='无法读取该业务详情，可能尚未领取任务或当前账号无详情权限。'}
 finally{if(token===pendingDetailEpoch)pendingDetailBusy.value=false}
}
const taskResultsVisible=ref(false),taskResults=ref<SeedTask[]>([]),taskQueryError=ref(''),taskResultsMore=ref(false)
function isTaskQuery(text:string){return /查询|查看|列出|整理|有哪些/.test(text)&&/待办|待处理|任务状态|任务/.test(text)&&!/生成.*草稿|办理.*草稿/.test(text)}
async function queryTasks(token:number){
 taskResultsVisible.value=true;taskResults.value=[];taskQueryError.value='';taskResultsMore.value=false
 const rows=new Map<string,SeedTask>()
 // Alternate scopes so a long queue cannot consume the entire request budget.
 const scopes=['mine','available'] as const
 const cursors:Record<string,string|undefined>={mine:undefined,available:undefined}
 const finished=new Set<string>()
 const seen:Record<string,Set<string>>={mine:new Set(),available:new Set()}
 for(let round=0;round<5;round++){
  for(const scope of scopes){
   if(token!==epoch)return
   if(finished.has(scope))continue
   if(calls.value>=20){taskResultsMore.value=true;continue}
   try{
    budget('planning')
    const page=await taskPage(scope,cursors[scope])
    if(token!==epoch)return
    for(const row of page.items)if(row.status==='OPEN'||row.status==='CLAIMED')rows.set(row.id,row)
    const next=page.nextCursor
    if(!next){finished.add(scope);continue}
    if(seen[scope].has(next)){finished.add(scope);taskResultsMore.value=true;taskQueryError.value='分页游标重复，已停止该范围查询。';continue}
    seen[scope].add(next);cursors[scope]=next
   }catch{
    if(token!==epoch)return
    finished.add(scope);taskResultsMore.value=true
    taskQueryError.value='部分任务接口未能读取，请核对权限或前往业务待办重试。'
   }
  }
  if(finished.size===scopes.length||calls.value>=20)break
 }
 taskResultsMore.value ||= finished.size<scopes.length
 const groups:Record<string,string[]>={production:['plan:review','harvest:complete'],processing:['processing:complete'],quality:['report:submit','report:review','exception:handle','exception:decide'],warehouse:['receipt:confirm']}
 const query=question.value
 const selectedGroups=[...(/生产|收获/.test(query)?['production']:[]),...(/加工/.test(query)?['processing']:[]),...(/质量|质检|检测/.test(query)?['quality']:[]),...(/仓储|入库|库存/.test(query)?['warehouse']:[])]
 const actions=new Set(selectedGroups.flatMap(k=>groups[k]))
 taskResults.value=[...rows.values()].filter(row=>!actions.size||actions.has(row.action))
 notice.value=taskQueryError.value?'任务查询存在失败，请核对下方提示。':selectedGroups.length?'已按业务关键词筛选本次读取的授权待办。':'已查询本次读取范围内的授权待办。'
}
function clarificationNotice(p:Plan){
 const text=question.value
 const aliases:Record<string,string[]>={processing:['加工业务','加工登记','加工草稿'],receipt:['入库登记','入库业务','入库草稿'],inspection:['检测报告','质检报告'],production:['生产计划'],field_records:['田间记录']}
 const matches=Object.keys(aliases).filter(k=>aliases[k].some(word=>text.includes(word)))
 if(/查询|待办|待处理|任务状态/.test(text)&&/任务|批次|生产计划|库存/.test(text))return '已识别业务查询需求。请前往业务待办或业务管理查看授权记录；当前助手尚不支持直接汇总此类查询。'
 if(/办理|录入|生成|填写|登记|草稿/.test(text)&&matches.length===1&&!p.options.includes(matches[0]))return '已识别'+labels[matches[0]]+'需求，但当前账号没有该办理技能。请切换对应授权岗位，不会自动提交业务。'
 return '请确认业务类型，或补充具体办理需求。'
}
function apply(p:Plan,append=false){plan.value=p;candidates.value=append?[...candidates.value,...(p.candidates||[])]:p.candidates||[];if(!append)selected.value=undefined;notice.value=p.status==='READY_FOR_KNOWLEDGE'?'已识别企业知识问答':p.status==='CLARIFY'?clarificationNotice(p):p.status==='NO_AVAILABLE_SKILL'?'当前没有授权技能':p.requiresTask?'请选择本人已领取的业务任务':'可以生成草稿'}
function identify(){return run(async token=>{clearDraftVersions();clearRouteFeedback();guidance.value=undefined;guidanceError.value='';knowledge.value=undefined;clearDraft();plan.value=undefined;skill.value='';options.value=[];candidates.value=[];selected.value=undefined;taskResultsVisible.value=false;taskResults.value=[];if(isTaskQuery(question.value)){await queryTasks(token);return}budget('routing');const p=await request.post<Plan>({url:'/seed/assistant/plan',data:{text:question.value}});if(token!==epoch)return;routeExecutionId.value=p.routeExecutionId||'';options.value=p.options;skill.value=p.skill||'';apply(p);if(p.skill==='knowledge')await fetchKnowledge(token);else if(p.skill)await fetchGuidance(token)})}
function choose(){guidance.value=undefined;guidanceError.value='';clearDraft();plan.value=undefined;candidates.value=[];selected.value=undefined;if(skill.value==='knowledge')return searchKnowledge();return loadTasks(false)}
function loadTasks(append:boolean){return run(async token=>{budget('planning');const p=await request.get<Plan>({url:'/seed/assistant/skills/'+skill.value+'/tasks',params:{before:append?plan.value?.nextCursor:undefined}});if(token===epoch){apply(p,append);if(!append)await fetchGuidance(token)}})}
function selectTask(row:Candidate|null){if(busy.value)return;selected.value=row||undefined;clearDraft()}
function generate(){return run(async token=>{draft.value=undefined;budget('draft');const result=await request.post<Draft>({url:'/seed/assistant/draft',data:{skill:skill.value,text:question.value,businessId:selected.value?.businessId,taskId:selected.value?.taskId,sessionId:session.value?.id}});if(token===epoch)recordDraft(result)})}
function refine(){const combined=question.value+'\n补充或更正：'+supplement.value;if(combined.length>8000){error.value='累计内容超过8000字，请精简原始描述';return}return run(async token=>{question.value=combined;supplement.value='';draft.value=undefined;budget('draft');const result=await request.post<Draft>({url:'/seed/assistant/draft',data:{skill:skill.value,text:question.value,businessId:selected.value?.businessId,taskId:selected.value?.taskId,sessionId:session.value?.id}});if(token===epoch)recordDraft(result)},'draft')}
function openBusiness(){if(draft.value&&['production','processing','receipt','field_records','inspection'].includes(skill.value))stageDraft(skill.value,draft.value,selected.value?.businessId,selected.value?.taskId);const path=skill.value==='production'?'/seed/production':skill.value==='processing'?'/seed/processing':skill.value==='receipt'?'/seed/warehouse':'/seed/tasks';void router.push({path,query:{taskId:selected.value?.taskId,bizId:selected.value?.businessId,assistant:'1'}})}
onBeforeUnmount(()=>{pendingDetailEpoch++;snapshotEpoch++;snapshotDetail.value=undefined;snapshotRows.value=[];epoch++;historyEpoch++;history.value=[]})
</script>

<style scoped>
.work-assistant { max-width: 1200px; margin: 0 auto; }
.work-flow { display:flex; flex-wrap:wrap; gap:12px; margin:20px 0; }
.work-flow span { flex:1; min-width:150px; padding:14px; border-radius:8px; background:var(--el-fill-color-light); color:var(--el-text-color-primary); }
.work-input,.work-result,.work-tools { border:1px solid var(--el-border-color-light); border-radius:12px; padding:20px; margin:16px 0; }
.work-input > div { margin:12px 0; }
.work-tools summary { cursor:pointer; font-weight:600; }
.work-tool-buttons { display:flex; flex-wrap:wrap; gap:8px; margin-top:16px; }
.work-tool-buttons :deep(.el-button) { margin-left:0; }
.work-examples { display:flex; flex-wrap:wrap; gap:8px; }
.work-examples :deep(.el-button) { margin-left:0; }
.work-hint { color:var(--el-text-color-secondary); font-size:13px; }
</style>
