<template>
  <SeedPage title="业务智能助手" description="按专业场景查询授权业务数据，并可选检索企业知识" :error="error">
    <template v-if="!selectedAssistant">
      <SeedPanel title="选择工作场景" description="业务数据与知识资料独立查询，缺少知识库不影响业务数据查看">
        <div class="assistant-grid">
          <el-card v-for="item in assistants" :key="item.key" shadow="hover" class="assistant-card">
            <div class="assistant-icon"><Icon :icon="item.icon" :size="28" /></div>
            <h2>{{ item.title }}</h2><p>{{ item.description }}</p>
            <el-tag effect="plain" type="info">只读业务分析与资料查询</el-tag>
            <div class="example"><strong>示例任务</strong><p>{{ item.example }}</p></div>
            <el-button type="primary" :disabled="busy" @click="choose(item.key)">开始使用 <Icon icon="ep:arrow-right" /></el-button>
          </el-card>
        </div>
      </SeedPanel>
      <el-alert title="助手不会执行审批、修改业务数据或自动作出业务决策。" type="info" :closable="false" />
    </template>
    <template v-else>
      <SeedPanel :title="current?.title" :description="profiles[active].purpose">
        <template #actions><el-button :disabled="busy || dataBusy || analysisBusy" @click="back">返回助手列表</el-button></template>
        <div class="specialty-actions">
          <el-button v-for="task in profiles[active].tasks" :key="task.label" :disabled="analysisBusy" @click="runSpecialty(task.question)">{{task.label}}</el-button>
        </div>
        <p class="text-gray-500">专项分析使用实际授权记录，不执行写入或审批。</p>
      </SeedPanel>
      <SeedPanel  :title="profiles[active].dashboard" description="按当前账号权限读取最近20条记录，不代表全企业统计">
        <el-alert v-if="dataBusy" title="正在读取授权业务记录…" type="info" :closable="false"/>
        <el-button :loading="dataBusy" :disabled="dataBusy" @click="loadData">刷新业务数据</el-button>
        <el-alert v-if="dataError" :title="dataError" type="warning" :closable="false" class="mt-3"/>
        <div v-if="!dataBusy" class="metric-grid">
          <div v-for="m in overview" :key="m.label" class="metric"><span>{{m.label}}</span><strong>{{m.value}}</strong></div>
        </div>
        <p v-if="!dataBusy" class="text-gray-500">{{ profiles[active].scope }}</p>
        <div v-if="!dataBusy && snapshots.length" class="diagnostic">
          <h3>业务记录核查</h3>
          <p class="text-gray-500">规则自动检查已读取记录，不依赖模型；未发现问题不代表全量数据正常。</p>
          <el-empty v-if="!findings.length" description="已读取记录未触发当前核查规则" :image-size="60"/>
          <el-table v-else :data="findings" row-key="key">
            <el-table-column prop="resource" label="来源" min-width="100"/>
            <el-table-column prop="record" label="记录编号" min-width="130"/>
            <el-table-column prop="reason" label="待核对事项" min-width="220"/>
            <el-table-column label="操作" width="200"><template #default="{row}"><el-button link type="primary" :disabled="analysisBusy" @click="runSpecialty('请核对'+row.resource+'记录 '+row.record+'：'+row.reason+'。仅依据实际授权记录回答。',{resource:row.resourceKey,id:row.id})">AI分析</el-button><el-button link type="primary" @click="inspectFinding(row)">处理指引</el-button></template></el-table-column>
          </el-table>
        </div>
        <template v-for="section in snapshots" :key="section.resource">
          <h3>{{section.label}}（本页 {{section.rows.length}} 条{{section.more ? "，还有更多" : ""}}）</h3>
          <div v-if="section.rows.length" class="metric-grid"><div v-for="m in metrics(section.resource,section.rows)" :key="m.label" class="metric"><span>{{m.label}}</span><strong>{{m.value}}</strong></div></div>
          <el-alert v-for="note in observations(section.resource,section.rows)" :key="note" :title="note" type="warning" :closable="false" class="mb-2"/>
          <el-table :data="section.rows" empty-text="授权范围内暂无记录"><el-table-column v-for="field in section.fields" :key="field.key" :label="field.label" min-width="120"><template #default="{row}">{{row[field.key] ?? "—"}}</template></el-table-column></el-table>
        </template>
        <p class="text-gray-500">来源：业务数据库授权查询接口。以上为结构化查询与计算，不是模型推断。</p>
      </SeedPanel>
      <el-dialog v-model="handlingVisible" title="业务处理指引" width="min(720px,95%)">
        <template v-if="handling">
          <p>{{handling.resource}} · {{handling.record}}</p>
          <el-alert :title="handling.reason" type="warning" :closable="false"/>
          <p>请核对原始记录；已提交的业务记录不得绕过正式流程修改。</p>
          <RouterLink v-if="handlingRoute" :to="handlingRoute">前往对应业务模块</RouterLink>
          <h3>本人相关待办</h3>
          <p v-if="!taskAccess">当前岗位没有业务待办入口。</p>
          <template v-else>
            <el-alert v-if="taskError" :title="taskError" type="warning" :closable="false"/>
            <el-table v-loading="taskBusy" :data="relatedTasks" empty-text="本次查询未发现本人相关待办">
              <el-table-column prop="id" label="任务编号" min-width="130"/>
              <el-table-column label="任务操作"><template #default="{row}">{{ taskLabels[row.action] || row.action }}</template></el-table-column>
              <el-table-column label="状态"><template #default="{row}">{{ row.status==='CLAIMED'?'已领取':row.status }}</template></el-table-column>
            </el-table>
            <p>仅匹配当前记录的本人任务，最多检查100条；未发现不代表没有其他人员或未领取任务。</p>
            <RouterLink to="/seed/tasks">前往业务待办</RouterLink>
          </template>
        </template>
      </el-dialog>
      <div ref="analysisAnchor" class="analysis-anchor"></div>
      <SeedPanel title="AI 专项分析与业务问答" description="独立于知识库，使用当前账号授权的业务记录；模型结论需人工核实">
        <el-form label-position="top" @submit.prevent="analyzeBusiness()">
          <el-form-item label="业务问题"><el-input v-model.trim="businessQuestion" type="textarea" :rows="3" maxlength="500" show-word-limit :disabled="analysisBusy" placeholder="例如：当前记录中有哪些需要关注的问题？" /></el-form-item>
          <el-button :disabled="analysisBusy" @click="businessQuestion = businessExamples[active] || ''">填入业务示例</el-button>
          <el-button type="primary" native-type="submit" :loading="analysisBusy" :disabled="analysisBusy || !businessQuestion">分析业务数据</el-button>
        </el-form>
        <div v-if="analysisBusy" role="status"><el-skeleton :rows="3" animated/><p>正在读取授权记录并调用本地模型，请等待分析完成。</p></div>
        <el-alert v-if="analysisError" :title="analysisError" type="error" :closable="false" class="mt-3"/>
        <template v-if="analysisResult">
          <p class="text-gray-500">{{ analysisResult.model ? '本地模型：' + analysisResult.model : '未调用模型' }}；仅依据授权记录，不代表全量统计。</p>
          <el-alert v-if="analysisResult.unavailable.length" title="部分业务资源未能读取（权限或服务限制），结论可能不完整。" type="warning" :closable="false"/>
          <div class="answer">{{ analysisResult.answer }}</div>
          <template v-if="analysisResult.trace?.relations.length">
            <h3>上下游业务关联</h3>
            <el-alert v-if="analysisResult.trace.limited" title="部分关联因查询或模型预算限制未展示。" type="warning" :closable="false"/>
            <el-table :data="analysisResult.trace.relations">
              <el-table-column label="上游记录" min-width="140"><template #default="{row}">{{ traceNodeLabel(row.from) }}</template></el-table-column>
              <el-table-column label="业务关系" min-width="90"><template #default="{row}">{{ relationLabels[row.relation] || row.relation }}</template></el-table-column>
              <el-table-column label="下游记录" min-width="140"><template #default="{row}">{{ traceNodeLabel(row.to) }}</template></el-table-column>
            </el-table>
            <p class="text-gray-500">仅显示授权关联；未展示不代表不存在。</p>
          </template>
          <h3>业务记录依据（{{ analysisResult.sources.length }}）</h3>
          <details v-for="source in analysisResult.sources" :key="source.reference">
            <summary>[{{ source.reference }}] {{ resourceLabels[source.resource] || source.resource }}</summary>
            <p v-for="(value,key) in source.record" :key="key">{{ fieldLabel(source.resource, String(key)) }}：{{ value }}</p>
          </details>
        </template>
      </SeedPanel>
      <SeedPanel title="相关知识资料（可选）" :description="current?.description">
        <el-alert v-if="!libraries.length && !busy" title="暂无可访问知识库，仍可查询授权业务记录。" type="info" :closable="false"><RouterLink to="/d0-rag">前往知识资产中心</RouterLink></el-alert>
        <el-form v-if="libraries.length" label-position="top" @submit.prevent="execute">
          <el-form-item label="1. 选择知识来源" required><el-select v-model="library" :disabled="busy" placeholder="选择包含相关资料的知识库" @change="result = undefined"><el-option v-for="item in libraries" :key="item.id" :label="item.name" :value="item.id" /></el-select></el-form-item>
          <el-form-item label="2. 描述业务任务" required><el-input v-model.trim="question" type="textarea" :autosize="{minRows:3,maxRows:6}" maxlength="500" show-word-limit :disabled="busy" :placeholder="current?.example" /></el-form-item>
          <div class="task-actions"><el-button :disabled="busy" @click="question = current?.example || ''">填入示例问题</el-button><el-button type="primary" native-type="submit" :loading="busy" :disabled="busy || !library || !question">执行查询</el-button></div>
        </el-form>
      </SeedPanel>
      <SeedPanel title="知识资料查询结果" description="核对回答与原始资料后再用于业务工作">
        <div v-if="busy" role="status"><el-skeleton :rows="4" animated /><p>正在读取知识库并生成回答…</p></div>
        <template v-else-if="result">
          <div class="answer">{{ result.answer }}</div>
          <h3>原文依据（{{ result.sources.length }}）</h3>
          <p v-if="!result.sources.length">本次回答没有可展示的原文引用。</p>
          <details v-for="source in result.sources" :key="source.reference"><summary>[{{ source.reference }}] {{ source.name }} · 第 {{ source.number }} 段</summary><p class="answer">{{ source.excerpt }}</p></details>
          <div class="result-footer"><span>实际耗时：{{ (result.elapsed_ms / 1000).toFixed(2) }} 秒</span><RouterLink :to="{path:'/ai-qa',query:{library,session:result.session_id}}">查看问答历史并反馈</RouterLink></div>
        </template>
        <el-empty v-else description="提交业务任务后在此查看结果" :image-size="80" />
      </SeedPanel>
    </template>
  </SeedPage>
</template>
<script setup lang="ts">
import SeedPage from './components/SeedPage.vue'
import SeedPanel from './components/SeedPanel.vue'
import { ref, computed, onMounted, nextTick } from 'vue'
import { businessPage, taskPage, type SeedTask, type BusinessRow } from '@/api/seed/business'
import { useUserStore } from '@/store/modules/user'
import businessRequest from '@/config/axios'
import { getAccessToken, getTenantId } from '@/utils/auth'
const assistants = [
  { key: 'research', icon: 'ep:reading', title: '研发分析助手', description: '查询品种、批次和研发记录', example: '某品种的研发记录中有哪些明确事实？' },
  { key: 'production', icon: 'ep:calendar', title: '生产分析助手', description: '查看生产计划、收获及加工记录', example: '资料中有哪些生产管理要求？' },
  { key: 'quality', icon: 'ep:circle-check', title: '质量分析助手', description: '查询检测、留样和质量记录', example: '青穗17种子批次的留样编号是什么？' },
  { key: 'operations', icon: 'ep:school', title: '经营分析助手', description: '查询产品资料、制度及培训信息', example: '资料中明确规定的操作流程是什么？' }
]
import { seedAccess } from '@/router/seedAccess'
const user=useUserStore()
type Finding={key:string;resource:string;resourceKey:string;id:string;record:string;reason:string}
const handlingVisible=ref(false),handling=ref<Finding>(),taskBusy=ref(false),taskError=ref('')
const relatedTasks=ref<SeedTask[]>([])
const taskAccess=computed(()=>seedAccess(user.getRoles).businessTasks)
const taskLabels:Record<string,string>={'plan:review':'计划审批','harvest:complete':'收获登记','processing:complete':'加工登记','report:submit':'质检报告提交','report:review':'质检审核','receipt:confirm':'入库确认'}
const destinations:Record<string,{path:string;access:'production'|'processing'|'quality'|'warehouse';type:string}>={plans:{path:'/seed/production',access:'production',type:'plan'},'production-batches':{path:'/seed/processing',access:'processing',type:'production_batch'},'processing-batches':{path:'/seed/processing',access:'processing',type:'processing_batch'},reports:{path:'/seed/quality',access:'quality',type:'report'},inventory:{path:'/seed/warehouse',access:'warehouse',type:'inventory'}}
const handlingRoute=computed(()=>{const d=handling.value&&destinations[handling.value.resourceKey];return d&&seedAccess(user.getRoles)[d.access]?d.path:undefined})
let taskGeneration=0
async function inspectFinding(row:Finding){
 const token=++taskGeneration
 handling.value=row;handlingVisible.value=true;relatedTasks.value=[];taskError.value='';taskBusy.value=false
 if(!taskAccess.value)return
 taskBusy.value=true
 try{
  let before:string|undefined
  const found:SeedTask[]=[]
  for(let i=0;i<5;i++){
   const page=await taskPage('mine',before)
   if(token!==taskGeneration)return
   found.push(...page.items.filter(t=>t.biz_type===destinations[row.resourceKey]?.type&&String(t.biz_id)===row.id&&t.status==='CLAIMED'))
   if(!page.nextCursor)break
   before=page.nextCursor
  }
  relatedTasks.value=found
 }catch{if(token===taskGeneration)taskError.value='待办查询失败，请前往业务待办核实。'}
 finally{if(token===taskGeneration)taskBusy.value=false}
}
const dataBusy=ref(false),dataError=ref('')
type Section={resource:string;label:string;actions:string[];fields:{key:string;label:string}[]}
const section=(resource:string,label:string,actions:string[],fields:Record<string,string>):Section=>({resource,label,actions,fields:Object.entries(fields).map(([key,label])=>({key,label}))})
const plans=section('plans','生产计划',['plan:write','plan:review','harvest:complete'],{plan_no:'计划编号',variety_name:'品种',site_name:'基地',planned_qty:'计划产量',unit:'单位',status:'状态'})
const harvest=section('production-batches','收获批次',['harvest:complete','processing:complete'],{batch_no:'批次编号',harvest_qty:'收获量',remaining_qty:'剩余量',unit:'单位'})
const processing=section('processing-batches','加工批次',['processing:complete','report:submit'],{batch_no:'批次编号',input_qty:'投入量',output_qty:'产出量',loss_qty:'损耗量',loss_reason:'损耗原因',unit:'单位'})
const reports=section('reports','质量报告',['report:submit','report:review'],{report_no:'报告编号',batch_no:'批次编号',sample_no:'样品编号',rule_result:'规则判定',status:'状态'})
const inventory=section('inventory','库存',['inventory:read'],{warehouse_name:'仓库',processing_batch_no:'加工批次',on_hand:'现存量',reserved:'预留量',unit:'单位'})
const varieties=section('varieties','品种档案',['variety:write','plan:write'],{code:'品种编码',name:'品种名称',crop:'作物类别',status:'状态'})
const sites=section('sites','基地档案',['site:write','plan:write'],{code:'基地编码',name:'基地名称',status:'状态'})
const sections:Record<string,Section[]>={research:[varieties,sites,plans],production:[plans,harvest,processing],quality:[reports],operations:[processing,inventory]}
const snapshots=ref<(Section&{rows:BusinessRow[];more:boolean})[]>([])
function lossRate(rows:BusinessRow[]){
 if(!rows.length||new Set(rows.map(r=>r.unit)).size!==1||rows.some(r=>!String(r.unit??'').trim()))return '数据不足'
 const validQuantity=(v:unknown)=> (typeof v==='number'||(typeof v==='string'&&v.trim()!==''))&&Number.isFinite(Number(v))&&Number(v)>=0
 if(rows.some(r=>!validQuantity(r.input_qty)||!validQuantity(r.loss_qty)||Number(r.loss_qty)>Number(r.input_qty)))return '数据异常，需核对'
 const input=rows.reduce((s,r)=>s+Number(r.input_qty),0),loss=rows.reduce((s,r)=>s+Number(r.loss_qty),0)
 return Number.isFinite(input)&&Number.isFinite(loss)&&input>0?(100*loss/input).toFixed(2)+'%':'数据不足'
}
function metrics(resource:string,rows:BusinessRow[]){
 const count=(key:string,value:string)=>rows.filter(r=>r[key]===value).length
 const result=[{label:'本页记录数',value:String(rows.length)}]
 if(resource==='plans')result.push({label:'审批通过',value:String(count('status','APPROVED'))},{label:'待审批',value:String(count('status','PENDING_REVIEW'))})
 if(resource==='processing-batches')result.push({label:'本页加工损耗率',value:lossRate(rows)})
 if(resource==='inventory')result.push({label:'现存量为零的记录',value:String(rows.filter(r=>r.on_hand!=null&&Number(r.on_hand)===0).length)})
 if(resource==='reports'){
  const groups=new Map<string,number>()
  for(const r of rows){const k=String(r.rule_result??'未记录');groups.set(k,(groups.get(k)||0)+1)}
  for(const [k,v] of groups)result.push({label:'规则判定：'+k,value:String(v)})
 }
 return result
}
const findings=computed(()=>{
 const out:Finding[]=[]
 const quantity=(v:unknown)=> (typeof v==='number'||(typeof v==='string'&&v.trim()!==''))&&Number.isFinite(Number(v))&&Number(v)>=0
 for(const section of snapshots.value)for(const row of section.rows){
  const record=String(row.batch_no??row.plan_no??row.report_no??row.id)
  const add=(reason:string)=>out.push({key:section.resource+':'+String(row.id)+':'+reason,resource:section.label,resourceKey:section.resource,id:String(row.id),record,reason})
  if(section.resource==='plans'){
   if(active.value==='production'&&row.status==='PENDING_REVIEW')add('计划待审批，请核对审批进度')
   if(!String(row.variety_name??'').trim()||!String(row.site_name??'').trim())add('品种或基地名称缺失')
  }
  if(section.resource==='production-batches'){
   if(!quantity(row.harvest_qty)||!quantity(row.remaining_qty))add('收获量或剩余量缺失或异常')
   else if(Number(row.remaining_qty)>Number(row.harvest_qty))add('剩余量超过收获量')
  }
  if(section.resource==='processing-batches'){
   if(![row.input_qty,row.output_qty,row.loss_qty].every(quantity))add('投入、产出或损耗数量缺失或异常')
   else if(Math.abs(Number(row.input_qty)-Number(row.output_qty)-Number(row.loss_qty))>0.000001)add('投入量与产出量加损耗量不一致')
   if(quantity(row.loss_qty)&&Number(row.loss_qty)>0&&!String(row.loss_reason??'').trim())add('存在损耗但未记录原因')
  }
  if(section.resource==='reports'){
   if(!String(row.rule_result??'').trim())add('规则判定缺失')
   if(!String(row.sample_no??'').trim())add('样品编号缺失')
  }
  if(section.resource==='inventory'){
   if(!quantity(row.on_hand)||!quantity(row.reserved))add('库存或预留数量缺失或异常')
   else if(Number(row.reserved)>Number(row.on_hand))add('预留量超过现存量')
  }
 }
 return out
})
function observations(resource:string,rows:BusinessRow[]){
 const notes:string[]=[]
 if(resource==='plans'&&rows.some(r=>r.status==='PENDING_REVIEW'))notes.push('本页存在待审批计划，请关注审批进度。')
 if(resource==='processing-batches'&&rows.some(r=>r.loss_qty!=null&&Number(r.loss_qty)>0&&!String(r.loss_reason??'').trim()))notes.push('本页存在有加工损耗但未记录原因的批次，请核对原始记录。')
 if(resource==='inventory'&&rows.some(r=>r.on_hand!=null&&r.reserved!=null&&Number(r.reserved)>Number(r.on_hand)))notes.push('本页存在预留量大于现存量的记录，请核对库存。')
 return notes
}
async function loadData(){
 if(dataBusy.value)return
 dataBusy.value=true;dataError.value='';snapshots.value=[]
 try{
 const allowed=(sections[active.value]||[]).filter(s=>user.getPermissions.has('seed:demo:read')||s.actions.some(a=>user.getPermissions.has('seed:'+a)))
 if(!allowed.length){dataError.value='当前账号没有此场景的业务查询权限。';return}
 for(const s of allowed){try{if(['varieties','sites'].includes(s.resource)){const rows=await businessRequest.get<BusinessRow[]>({url:'/seed/'+s.resource+'/page',params:{limit:20}});snapshots.value.push({...s,rows,more:rows.length===20})}else{const p=await businessPage(s.resource);snapshots.value.push({...s,rows:p.items,more:!!p.nextCursor})}}catch{dataError.value+=(dataError.value?'；':'')+s.label+'查询失败，请检查权限或服务状态'}}
 }finally{dataBusy.value=false}
}
const analysisAnchor=ref<HTMLElement>()
const businessQuestion = ref('')
type AnalysisTarget={resource:string;id:string}
async function runSpecialty(prompt:string,target?:AnalysisTarget){
 if(analysisBusy.value)return
 businessQuestion.value=prompt
 const pending=analyzeBusiness(target)
 await nextTick()
 analysisAnchor.value?.scrollIntoView({behavior:'smooth',block:'start'})
 await pending
}
const analysisBusy = ref(false)
const analysisError = ref('')
type Evidence = {reference:number;resource:string;record:Record<string,string>}
type BusinessAnalysis = {answer:string;model:string|null;unavailable:string[];sources:Evidence[];trace?:{nodes:Evidence[];relations:{from:number;to:number;relation:string}[];limited:boolean}|null}
const analysisResult = ref<BusinessAnalysis>()
const businessExamples:Record<string,string> = {research:'当前授权品种档案有哪些作物类别、品种和状态？基地与生产计划有哪些记录？',production:'当前生产和加工记录中有哪些需要关注的问题？',quality:'当前质量报告有哪些判定结果？',operations:'当前库存和加工记录中有哪些异常值得核对？'}
const resourceLabels:Record<string,string> = Object.fromEntries(Object.values(sections).flat().map(s=>[s.resource,s.label]))
Object.assign(resourceLabels,{exceptions:'质量异常',releases:'质量放行',receipts:'入库记录'})
const relationLabels:Record<string,string>={harvest:'收获',processing:'加工',inspection:'质检',exception:'异常',release:'放行',receipt:'入库',stock:'库存'}
function traceNodeLabel(refNo:number){
 const node=analysisResult.value?.trace?.nodes.find(n=>n.reference===refNo)
 if(!node)return '['+refNo+']'
 const r=node.record
 return '['+refNo+'] '+(resourceLabels[node.resource]||node.resource)+' '+(r.plan_no||r.report_no||r.receipt_no||r.batch_no||r.processing_batch_no||'')
}
function fieldLabel(resource:string,key:string){return Object.values(sections).flat().find(s=>s.resource===resource)?.fields.find(f=>f.key===key)?.label || ({reason:'异常原因',disposition:'处理方式',released_qty:'放行数量',receipt_no:'入库单号',qty:'数量',status:'状态',unit:'单位',batch_no:'批次编号',warehouse_name:'仓库名称'} as Record<string,string>)[key] || key}
async function analyzeBusiness(target?:AnalysisTarget){
 if(analysisBusy.value||!businessQuestion.value)return
 analysisBusy.value=true;analysisError.value='';analysisResult.value=undefined
 try{
  const token=getAccessToken(),tenant=getTenantId()
  if(!token||!tenant)throw new Error('请重新登录')
  const response=await fetch('/d0-rag-api/business-analysis',{method:'POST',headers:{Authorization:'Bearer '+token,'tenant-id':String(tenant),'Content-Type':'application/json'},body:JSON.stringify({scenario:active.value,question:businessQuestion.value,target})})
  const data=await response.json()
  if(!response.ok)throw new Error(data.error||'业务分析请求失败')
  if(typeof data.answer!=='string'||!Array.isArray(data.sources)||!Array.isArray(data.unavailable))throw new Error('业务分析返回格式异常')
  analysisResult.value=data
 }catch(e){analysisError.value=e instanceof Error?e.message:'业务分析失败'}
 finally{analysisBusy.value=false}
}
const active = ref('research')
const profiles:Record<string,{dashboard:string;purpose:string;scope:string;tasks:{label:string;question:string}[]}> = {
 research:{dashboard:'品种与基地概况',purpose:'核对品种档案、基地档案及生产计划，为研发资料管理提供线索。',scope:'当前依据授权品种、基地档案及生产计划；不代表品种试验或育种效果。',tasks:[{label:'品种档案状态核查',question:'按作物类别和档案状态列出已读取品种，区分草稿与启用状态，不推断育种效果。'},{label:'品种与基地梳理',question:'列出当前记录涉及的品种与基地及对应计划编号。'},{label:'研发资料缺口',question:'根据现有计划字段指出哪些研发结论缺乏证据。'}]},
 production:{dashboard:'生产执行与加工损耗',purpose:'查看生产进度、原料与加工损耗，发现需要人工核对的记录。',scope:'各指标仅覆盖已读取的每类最多20条记录，不代表全量完成率。',tasks:[{label:'检查待审批计划',question:'列出待审批计划及其编号；没有依据时说明。'},{label:'分析加工损耗',question:'列出有损耗的加工批次、投入量、损耗量和原因，指出缺失字段。'},{label:'生成生产工作摘要',question:'按计划、收获、加工分别总结已读取记录及待核对事项。'}]},
 quality:{dashboard:'质量报告判定概况',purpose:'核对质量报告规则判定、样品与报告状态。',scope:'规则判定不是最终放行结论；未接入的检测指标不作推断。',tasks:[{label:'汇总规则判定',question:'按报告规则判定归类，列出报告编号和状态。'},{label:'检查报告信息缺口',question:'指出报告编号、样品编号、判定或状态缺失的记录。'}]},
 operations:{dashboard:'库存与加工经营概况',purpose:'核对库存预留、现存量和加工损耗，辅助运营管理。',scope:'不包含财务、销售收入或全企业经营绩效。',tasks:[{label:'核对库存预留',question:'列出预留量超过现存量或数量缺失的库存记录。'},{label:'检查加工损耗原因',question:'列出有损耗但原因缺失的加工记录。'}]}
}
const overview=computed(()=>{
 const rows=(resource:string)=>snapshots.value.find(s=>s.resource===resource)?.rows
 const count=(resource:string,p:(r:BusinessRow)=>boolean)=>{const data=rows(resource);return data?String(data.filter(p).length):'未读取'}
 const distinct=(resource:string,key:string)=>{const data=rows(resource);return data?String(new Set(data.map(r=>String(r[key]??'').trim()).filter(Boolean)).size):'未读取'}
 const metric=(label:string,value:string)=>({label,value})
 if(active.value==='research')return [metric('本页涉及品种',distinct('plans','variety_name')),metric('本页涉及基地',distinct('plans','site_name'))]
 if(active.value==='production')return [metric('本页待审批计划',count('plans',r=>r.status==='PENDING_REVIEW')),metric('本页收获批次',count('production-batches',()=>true)),metric('本页加工批次',count('processing-batches',()=>true)),metric('本页加工损耗率',rows('processing-batches')?lossRate(rows('processing-batches')!):'未读取')]
 if(active.value==='quality')return [metric('本页质量报告',count('reports',()=>true)),metric('本页判定缺失',count('reports',r=>!String(r.rule_result??'').trim()))]
 return [metric('本页库存记录',count('inventory',()=>true)),metric('本页预留超现存记录',count('inventory',r=>r.on_hand!=null&&r.reserved!=null&&Number(r.reserved)>Number(r.on_hand))),metric('本页加工损耗率',rows('processing-batches')?lossRate(rows('processing-batches')!):'未读取')]
})
const selectedAssistant = ref(false)
const current = computed(() => assistants.find(item => item.key === active.value))
const libraries = ref<{id: number; name: string}[]>([])
const library = ref<number>()
const question = ref('')
const busy = ref(false)
const error = ref('')
type Result = {session_id: number; answer: string; elapsed_ms: number; sources: {reference: number; name: string; number: number; excerpt: string}[]}
const result = ref<Result>()
function choose(key: string) { businessQuestion.value='';analysisResult.value=undefined;analysisError.value=''; snapshots.value=[];dataError.value='';active.value = key; selectedAssistant.value = true; result.value = undefined; question.value = ''; error.value = ''; void loadData() }
function back() { selectedAssistant.value = false; result.value = undefined; question.value = ''; error.value = '' }
async function request<T>(path: string, body?: string): Promise<T> {
  const token = getAccessToken(), tenant = getTenantId()
  if (!token || !tenant) throw new Error('请重新登录')
  const response = await fetch('/d0-rag-api/libraries' + path, {
    method: body === undefined ? 'GET' : 'POST',
    headers: { Authorization: 'Bearer ' + token, 'tenant-id': String(tenant), 'Content-Type': 'application/json' }, body
  })
  const data = await response.json()
  if (!response.ok) throw new Error(data.error || '请求失败')
  return data
}
async function run(action: () => Promise<void>) {
  if (busy.value) return
  busy.value = true; error.value = ''
  try { await action() } catch (e) { error.value = e instanceof Error ? e.message : '请求失败' }
  finally { busy.value = false }
}
function execute() {
  if (!library.value || !question.value) return
  return run(async () => {
    result.value = undefined
    result.value = await request<Result>('/' + library.value + '/assistants/' + active.value, JSON.stringify({ question: question.value }))
  })
}
onMounted(() => run(async () => {
  libraries.value = await request<typeof libraries.value>('')
  library.value = libraries.value[0]?.id
}))
</script>
<style scoped>
.analysis-anchor{scroll-margin-top:80px}
.specialty-actions{display:flex;flex-wrap:wrap;gap:12px}.specialty-actions :deep(.el-button){margin:0}
.assistant-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,260px),1fr)); gap:16px; }
.assistant-icon { display:inline-flex; padding:12px; border-radius:10px; background:var(--el-color-primary-light-9); color:var(--el-color-primary); }
.assistant-card h2 { font-size:18px; margin:16px 0 8px; }
.assistant-card p { color:var(--el-text-color-secondary); line-height:1.7; overflow-wrap:anywhere; }
.example { margin:16px 0; padding:12px; border-radius:8px; background:var(--el-fill-color-light); min-height:100px; }
.example strong { font-size:13px; }
.task-actions,.result-footer { display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:12px; }
.answer { white-space:pre-wrap; overflow-wrap:anywhere; line-height:1.8; }
details { padding:12px; margin:8px 0; border:1px solid var(--el-border-color-light); border-radius:8px; }
.result-footer { margin-top:20px; color:var(--el-text-color-secondary); font-size:13px; }
.metric-grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:12px;margin:12px 0}.metric{padding:12px;border:1px solid var(--el-border-color-light);border-radius:8px;display:flex;flex-direction:column;gap:8px}.metric span{color:var(--el-text-color-secondary);font-size:13px}.metric strong{font-size:22px}
</style>
