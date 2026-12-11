<template>
  <ContentWrap>
    <h2>业务待办工作台</h2>
    <p class="text-gray-500">查看本人可领取、处理中及已完成的业务任务。</p>
    <el-alert v-if="completion" type="success" :closable="false" class="mb-3">
      <template #title>业务处理成功</template>
      <p>{{ completion }}</p>
      <el-button link type="primary" @click="completion=''">知道了</el-button>
    </el-alert>
    <el-tabs v-model="scope" @tab-change="reload">
      <el-tab-pane label="我的待办" name="mine" />
      <el-tab-pane label="可领取任务" name="available" />
      <el-tab-pane label="已完成" name="done" />
    </el-tabs>
    <el-button :disabled="loading" @click="reload">刷新</el-button>
    <el-alert v-if="error" :title="error" type="error" :closable="false" class="mt-3" />
    <el-table v-loading="loading" :data="rows" row-key="id" empty-text="暂无任务">
      <el-table-column label="业务任务" min-width="160">
        <template #default="{ row }">{{ labels[row.action] || row.action }}</template>
      </el-table-column>
      <el-table-column prop="biz_id" label="业务编号" min-width="130" />
      <el-table-column label="创建时间" min-width="160"><template #default="{row}">{{formatValue("create_time",row.create_time)}}</template></el-table-column>
      <el-table-column label="状态" width="110">
        <template #default="{ row }">{{ states[row.status] || row.status }}</template>
      </el-table-column>
      <el-table-column label="操作" width="160">
        <template #default="{ row }">
          <el-button v-if="scope === 'available'" link type="primary" :disabled="busy !== ''" @click="claim(row)">领取</el-button>
          <el-button link type="primary" @click="inspect(row)">查看业务</el-button>
        </template>
      </el-table-column>
    </el-table>
    <el-button v-if="cursor" class="mt-3" :loading="loading" @click="load(true)">加载更多</el-button>
    <el-collapse v-if="canDispatch" class="mt-4"><el-collapse-item title="部门任务调度（仅授权调度员）"><DispatchPanel/></el-collapse-item><el-collapse-item title="部门流转配置（仅授权调度员）"><RoutePanel/></el-collapse-item></el-collapse>
    <el-drawer v-model="drawer" title="业务详情" size="min(680px, 95%)">
      <el-alert v-if="detailError" :title="detailError" type="error" :closable="false" />
      <el-descriptions v-loading="detailLoading" :column="1" border>
        <el-descriptions-item v-for="(value, key) in displayDetail" :key="key" :label="detailLabels[String(key)]||String(key)">
          {{ formatValue(String(key),value) }}
        </el-descriptions-item>
      </el-descriptions>
      <el-button v-if="activeTask && activeTask.status==='OPEN' && !detailLoading && !detailError" type="primary" :disabled="busy!==''" @click="claim(activeTask)">领取并办理</el-button>
      <el-button v-if="activeTask && activeTask.status==='CLAIMED' && ['processing:complete','receipt:confirm'].includes(activeTask.action) && !detailLoading && !detailError" type="primary" @click="openBusinessForm(activeTask)">进入业务表单（支持AI填表）</el-button>
      <InspectionForm v-if="activeTask && activeTask.action==='report:submit' && activeTask.status==='CLAIMED' && !detailLoading && !detailError" :key="activeTask.id" :task="activeTask" :detail="detail" :assistant-draft="assistantDraft" @completed="completed"/>
      <TaskAction v-if="activeTask && activeTask.status==='CLAIMED' && !detailLoading && !detailError" :key="activeTask.id" :task="activeTask" :detail="detail" :assistant-draft="assistantDraft" @completed="completed"/>
    </el-drawer>
  </ContentWrap>
</template>
<script setup lang="ts">
import { ref, computed, onMounted, onBeforeUnmount, watch } from 'vue'
import { useUserStore } from '@/store/modules/user'
const user=useUserStore()
const canDispatch=computed(()=>user.getRoles.includes('seed_business_dispatcher')&&user.getPermissions.has('seed:task:assign'))
import { useRoute, useRouter } from 'vue-router'
const router=useRouter()
import {takeDraft,type AssistantDraft} from '../assistantHandoff'
import InspectionForm from './InspectionForm.vue'
import TaskAction from './TaskAction.vue'
import DispatchPanel from './DispatchPanel.vue'
import RoutePanel from './RoutePanel.vue'
import { ElMessage } from 'element-plus'
import { taskPage, claimTask, businessDetail } from '@/api/seed/business'
import type { SeedTask, TaskScope, BusinessRow } from '@/api/seed/business'
defineOptions({ name: 'SeedTaskWorkbench' })
const scope = ref<TaskScope>('mine')
const rows = ref<SeedTask[]>([])
const cursor = ref<string | null>(null)
const loading = ref(false), error = ref(''), busy = ref('')
const drawer = ref(false), detailLoading = ref(false), detailError = ref('')
const detail = ref<BusinessRow>({})
const assistantDraft=ref<AssistantDraft>()
const activeTask = ref<SeedTask|null>(null)
const completion=ref('')
function completed(result:{nextAction:string;departmentId:string}){
 const next=result.nextAction
 completion.value=next?'本次操作已提交成功。按本次处理决定，后续环节为'+(labels[next]||next)+'；实际接收及领取状态需由授权岗位确认。':'本次操作已提交成功。请在已完成记录或相关业务模块核对最新业务状态。'
 drawer.value=false;ElMessage.success('业务处理成功');reload()
}
let generation = 0, detailGeneration = 0
const labels: Record<string,string> = {
  'plan:review':'生产计划审批','harvest:complete':'收获登记','processing:complete':'加工登记',
  'report:submit':'质量检验','report:review':'质量审核','exception:handle':'异常处置',
  'exception:decide':'处置决策','receipt:confirm':'仓储入库'
}
const displayDetail=computed(()=>Object.fromEntries(Object.entries(detail.value).filter(([k])=>!(k==='variety_id'&&detail.value.variety_name)&&!(k==='site_id'&&detail.value.site_name))))
const detailLabels:Record<string,string>={id:'业务ID',variety_name:'品种名称',site_name:'生产基地名称',plan_no:'计划编号',variety_id:'品种ID',site_id:'基地ID',planned_qty:'计划产量',unit:'单位',start_date:'开始日期',end_date:'结束日期',status:'状态',revision:'修订次数',version:'版本',batch_no:'批次编号',harvest_qty:'收获数量',harvest_date:'收获日期'}
function formatValue(k:string,v:unknown){if(v==null)return '—';if(k==='status')return ({APPROVED:'审批通过',DRAFT:'草稿',PENDING_REVIEW:'待审批',RETURNED:'已退回',ACTIVE:'已启用',OPEN:'待领取',CLAIMED:'处理中',DONE:'已完成'} as Record<string,string>)[String(v)]||String(v);if((k.endsWith('_date')||k.endsWith('_time'))&&/^\d{13}$/.test(String(v)))return k.endsWith('_date')?new Date(Number(v)).toLocaleDateString('zh-CN',{timeZone:'Asia/Shanghai'}):new Date(Number(v)).toLocaleString('zh-CN',{timeZone:'Asia/Shanghai',hour12:false});return typeof v==='object'?JSON.stringify(v):String(v)}
const states: Record<string,string> = { OPEN:'待领取', CLAIMED:'处理中', DONE:'已完成' }
const resources: Record<string,string> = { plan:'plans', production_batch:'production-batches', processing_batch:'processing-batches', report:'reports', exception:'exceptions', release:'releases' }
async function load(append = false) {
  const token = ++generation
  loading.value = true; error.value = ''
  try {
    const result = await taskPage(scope.value, append ? cursor.value || undefined : undefined)
    if (token !== generation) return
    rows.value = append ? [...rows.value, ...result.items] : result.items
    cursor.value = result.nextCursor
  } catch {
    if (token === generation) error.value = '任务查询失败，请刷新重试。'
  } finally { if (token === generation) loading.value = false }
}
function reload() { rows.value = []; cursor.value = null; void load() }
async function claim(row: SeedTask) {
  if (busy.value) return
  busy.value = row.id
  try {
    await claimTask(row)
    ElMessage.success('任务已领取')
    drawer.value=false;scope.value='mine';rows.value=[];cursor.value=null
    await load()
    let claimed=rows.value.find(t=>t.id===row.id&&t.status==='CLAIMED')
    for(let i=0;!claimed&&cursor.value&&!error.value&&i<49;i++){
      await load(true)
      claimed=rows.value.find(t=>t.id===row.id&&t.status==='CLAIMED')
    }
    if(claimed)await inspect(claimed)
    else ElMessage.warning('已领取，请在我的待办中打开任务。')
  }
  catch { ElMessage.error('领取失败，请刷新任务状态'); reload() }
  finally { busy.value = '' }
}
function openBusinessForm(row:SeedTask){
 if(row.status!=='CLAIMED')return
 const path=row.action==='processing:complete'?'/seed/processing':row.action==='receipt:confirm'?'/seed/warehouse':''
 if(path)void router.push({path,query:{taskId:row.id,bizId:row.biz_id}})
}
async function inspect(row: SeedTask, incoming?:AssistantDraft) {
  assistantDraft.value=incoming
  const token = ++detailGeneration
  activeTask.value=row
  drawer.value = true; detail.value = {}; detailError.value = ''; detailLoading.value = true
  try {
    const resource = resources[row.biz_type]
    if (!resource) throw new Error('Unsupported resource')
    const result = await businessDetail(resource, row.biz_id)
    if (token === detailGeneration) detail.value = result
  } catch { if (token === detailGeneration) detailError.value = '无法读取业务详情，请确认权限。' }
  finally { if (token === detailGeneration) detailLoading.value = false }
}
const route=useRoute()
let navigation=0
async function locate(){
 const token=++navigation
 drawer.value=false;detailGeneration++
 scope.value=route.query.scope==='available'?'available':'mine'
 rows.value=[];cursor.value=null
 await load()
 if(token!==navigation)return
 const id=route.query.taskId
 if(typeof id!=='string'||!/^\d+$/.test(id))return
 let row=rows.value.find(t=>t.id===id&&t.status===(scope.value==='available'?'OPEN':'CLAIMED'))
 for(let i=0;!row&&cursor.value&&i<49;i++){
  await load(true)
  if(token!==navigation)return
  if(error.value)break
  row=rows.value.find(t=>t.id===id&&t.status===(scope.value==='available'?'OPEN':'CLAIMED'))
 }
 if(row){
  const skill=row.action==='harvest:complete'?'field_records':row.action==='report:submit'?'inspection':''
  const incoming=route.query.assistant==='1'&&route.query.bizId===row.biz_id&&skill?takeDraft(skill,row.biz_id,row.id):undefined
  await inspect(row,incoming)
 }
 else ElMessage.warning('未找到可办理的指定任务，请刷新或手动选择。')
}
onMounted(locate)
watch(()=>[route.query.taskId,route.query.scope,route.query.assistant,route.query.bizId],()=>{if(route.path==='/seed/tasks')void locate()})
onBeforeUnmount(() => { navigation++; generation++; detailGeneration++ })
</script>
