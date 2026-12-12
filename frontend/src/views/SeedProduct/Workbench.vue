<template>
  <SeedPage title="企业工作台" description="按岗位进入种业业务流程与AI辅助工作">
    <SeedPanel title="今日工作" description="根据当前岗位查看可办理的业务">
      <p>当前员工：{{ user.getUser.nickname || '企业用户' }}</p>
      <p>当前业务角色：{{ roleNames }}</p>
      <p v-if="!user.getRoles.length" role="status">尚未分配业务角色，请联系管理员授权。</p>
      <template v-if="canTasks">
        <el-button :loading="loading" @click="refreshTasks">刷新待办</el-button>
        <div v-loading="loading" class="workspace mt-3">
          <el-card v-for="group in taskGroups" :key="group.scope" shadow="never">
            <h2>{{ group.title }}</h2>
            <p v-if="group.error" role="alert">{{ group.error }}</p>
            <p v-else-if="!group.rows.length">{{ loading ? '正在读取' : '本页暂无任务' }}</p>
            <div v-for="task in group.rows.slice(0,5)" :key="task.id" class="task-row">
              <span>{{ actionNames[task.action] || task.action }} · {{ task.business_no || ('关联记录 ' + task.biz_id) }}</span>
              <RouterLink :to="{path:'/seed/tasks',query:{taskId:task.id,scope:group.scope}}">{{ group.scope==='available'?'查看并领取':'继续办理' }} →</RouterLink>
            </div>
            <RouterLink :to="{path:'/seed/tasks',query:{scope:group.scope}}">查看全部 →</RouterLink>
          </el-card>
        </div>
        <p class="muted">仅展示当前账号授权的首批任务，每组最多展示5条，不代表全部待办数量。</p>
        <RouterLink to="/seed/assistant">使用 AI 工作助手 →</RouterLink>
      </template>
      <p v-else>请从下方已授权业务模块开始工作。</p>
    </SeedPanel>
    <SeedPanel title="知识与AI工具" description="按需使用知识检索及辅助分析">
      <div class="workspace">
        <el-card v-for="item in entries" :key="item.path" shadow="hover">
          <Icon :icon="item.icon" class="tile-icon" :size="28" />
          <h2>{{ item.title }}</h2><p>{{ item.description }}</p>
          <RouterLink :to="item.path">{{ item.action }} <span aria-hidden="true">→</span></RouterLink>
        </el-card>
      </div>
    </SeedPanel>
    <SeedPanel title="业务模块" description="仅展示当前岗位可访问的业务模块">
      <div class="workspace">
        <el-card v-for="item in authorizedEntries" :key="item.path" shadow="never">
          <Icon :icon="item.icon" class="tile-icon" :size="28" />
          <h2>{{ item.title }}</h2><p>{{ item.description }}</p>
          <RouterLink v-if="seedRouteAllowed(item.path,user.getRoles || [])" :to="item.path">进入模块 →</RouterLink>
          <el-tag v-else type="info">需业务角色授权</el-tag>
        </el-card>
      </div>
      <p class="muted">业务角色由管理员按岗位分配；未授权时不会开放业务数据或操作。</p>
    </SeedPanel>
    <SeedPanel title="知识问答流程">
      <el-steps :active="0" finish-status="success" align-center>
        <el-step title="准备资料" description="选择已有知识库" />
        <el-step title="提出问题" description="明确业务对象" />
        <el-step title="核对依据" description="查看原文与反馈" />
      </el-steps>
      <p class="muted">AI辅助生成草稿与检索依据，业务提交及审批仍由授权人员确认。</p>
    </SeedPanel>
  </SeedPage>
</template>
<script setup lang="ts">
import { computed, ref, onMounted, onBeforeUnmount, watch } from 'vue'
import { taskPage, type SeedTask } from '@/api/seed/business'
import SeedPage from './components/SeedPage.vue'
import SeedPanel from './components/SeedPanel.vue'
import { seedRouteAllowed } from '@/router/seedProduct'
import { useUserStore } from '@/store/modules/user'
const user = useUserStore()
const businessEntries = [
  {path:'/seed/assistant',title:'AI工作助手',icon:'ep:magic-stick',description:'识别工作需求、检索知识、生成业务草稿。'},
  {path:'/seed/tasks',title:'业务待办',icon:'ep:list',description:'领取任务、处理待办及查看完成记录。'},
  {path:'/seed/production',title:'研发与生产',icon:'ep:management',description:'管理品种、基地与生产计划。'},
  {path:'/seed/processing',title:'加工管理',icon:'ep:operation',description:'登记原料与加工批次。'},
  {path:'/seed/quality',title:'质量管理',icon:'ep:finished',description:'维护检验标准、查看质量业务。'},
  {path:'/seed/warehouse',title:'仓储与库存',icon:'ep:box',description:'仓库管理、入库登记及库存查询。'},
  {path:'/seed/trace',title:'批次追溯',icon:'ep:connection',description:'查询批次关联的业务链路。'}
]
const authorizedEntries = computed(() => businessEntries.filter(item => seedRouteAllowed(item.path,user.getRoles || [])))
const canTasks = computed(() => seedRouteAllowed('/seed/tasks',user.getRoles || []))
const names: Record<string,string> = {seed_rd_operator:'研发人员',seed_production_operator:'生产人员',seed_production_reviewer:'生产审核员',seed_processing_operator:'加工人员',seed_quality_operator:'质检人员',seed_quality_reviewer:'质量审核员',seed_warehouse_operator:'仓储人员',seed_warehouse_manager:'仓库管理员',seed_business_dispatcher:'业务调度员',seed_demo_viewer:'只读演示人员',seed_knowledge_admin:'知识管理员',seed_technical_admin:'技术管理员',seed_ai_product_manager:'AI产品经理',seed_department_lead:'部门负责人',seed_employee:'企业员工',super_admin:'系统管理员'}
const roleNames = computed(() => (user.getRoles || []).map(role => names[role]).filter(Boolean).join('、') || (user.getRoles.length ? '其他授权角色' : '未分配业务角色'))
const actionNames: Record<string,string> = {'plan:review':'生产计划审批','harvest:complete':'收获登记','processing:complete':'加工登记','report:submit':'质量检验','report:review':'质量审核','exception:handle':'异常处置','exception:decide':'处置决策','receipt:confirm':'仓储入库'}
const mine = ref<SeedTask[]>([]), available = ref<SeedTask[]>([])
const loading = ref(false), mineError = ref(''), availableError = ref('')
const taskGroups = computed(() => [{scope:'mine',title:'我的待办',rows:mine.value,error:mineError.value},{scope:'available',title:'可领取任务',rows:available.value,error:availableError.value}])
let generation = 0
async function refreshTasks(){
  const token = ++generation
  mine.value=[];available.value=[];mineError.value='';availableError.value='';loading.value=false
  if(!canTasks.value)return
  loading.value=true
  try {
    const results=await Promise.allSettled([taskPage('mine'),taskPage('available')])
    if(token!==generation)return
    if(results[0].status==='fulfilled')mine.value=results[0].value.items
    if(results[1].status==='fulfilled')available.value=results[1].value.items
    if(results[0].status==='rejected')mineError.value='我的待办读取失败，请刷新重试。'
    if(results[1].status==='rejected')availableError.value='可领取任务读取失败，请刷新重试。'
  } catch { if(token===generation){mineError.value='我的待办读取失败，请刷新重试。';availableError.value='可领取任务读取失败，请刷新重试。'} }
  finally { if(token===generation)loading.value=false }
}
onMounted(refreshTasks)
watch(()=>JSON.stringify([user.getUser.id, user.getRoles || []]),refreshTasks, { flush: 'sync' })
onBeforeUnmount(()=>{generation++})
const entries = computed(() => [
  {path:'/d0-rag',title:'知识资产中心',icon:'ep:collection',description:'查看知识库与已索引文档；授权人员可上传资料。',action:'查看知识资产'},
  {path:'/ai-qa',title:'AI智能问答',icon:'ep:chat-dot-round',description:'基于已有知识库提问，核对回答原文。',action:'开始提问'},
  {path:'/business-assistants',title:'业务智能助手',icon:'ep:briefcase',description:'按研发、质量、经营场景选择资料助手。',action:'选择助手'},
  {path:'/ai-capabilities',title:'AI能力中心',icon:'ep:cpu',description:'查看模型、共享能力及复用关系。',action:'查看能力'},
  {path:'/effect-evaluation',title:'效果评估中心',icon:'ep:data-analysis',description:'观察真实问答统计与用户反馈。',action:'查看评估'}
].filter(item => seedRouteAllowed(item.path,user.getRoles || [])))
</script>
<style scoped>
.workspace { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,240px),1fr)); gap:16px; }
.task-row { display:flex; flex-wrap:wrap; justify-content:space-between; gap:8px; padding:10px 0; border-bottom:1px solid var(--el-border-color-lighter); }
.tile-icon { color:var(--el-color-primary); }
h2 { font-size:17px; margin:12px 0; }
p { color:var(--el-text-color-secondary); line-height:1.7; }
a { color:var(--el-color-primary); font-weight:600; }
.muted { margin-top:20px; font-size:13px; }
</style>
