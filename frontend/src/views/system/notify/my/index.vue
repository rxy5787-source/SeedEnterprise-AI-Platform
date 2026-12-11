<template>
  <ContentWrap>
    <h2 class="text-xl font-semibold">消息中心</h2>
    <p class="text-gray-500">个人通知与业务待办 · 未读消息 {{ unreadCount }} 条</p>
    <el-tabs v-model="tab">
      <el-tab-pane label="个人消息" name="messages" />
      <el-tab-pane v-if="canTasks" label="业务待办提醒" name="tasks" />
    </el-tabs>
    <template v-if="tab === 'messages'">
      <div class="flex flex-wrap gap-2 mb-4">
        <el-select v-model="filter" class="!w-140px" @change="reload">
          <el-option label="全部消息" value="all" />
          <el-option label="未读消息" value="unread" />
          <el-option label="已读消息" value="read" />
        </el-select>
        <el-button :disabled="loading || busy" @click="reload">刷新</el-button>
        <el-button :disabled="busy" @click="markAll">全部已读</el-button>
      </div>
      <el-alert v-if="error" :title="error" type="error" :closable="false" />
      <div v-loading="loading">
        <el-empty v-if="!loading && !error && !list.length" description="暂无消息" />
        <div v-for="item in list" :key="item.id" class="border rounded-lg p-4 mb-3">
          <div class="flex items-center gap-2">
            <Icon icon="ep:message" />
            <strong>{{ item.templateNickname || '系统通知' }}</strong>
            <el-tag v-if="!item.readStatus" type="danger" size="small">未读</el-tag>
            <span class="ml-auto text-gray-500 text-sm">{{ formatDate(item.createTime) }}</span>
          </div>
          <p class="whitespace-pre-wrap break-words">{{ item.templateContent }}</p>
          <el-button v-if="taskLink(item) && activeLinks[item.id] !== 'done' && activeLinks[item.id] !== 'unavailable'" :disabled="busy || loading" type="primary" @click="openNoticeTask(item)">{{ activeLinks[item.id] ? '立即处理' : '核实任务状态' }}</el-button>
          <el-tag v-if="activeLinks[item.id] === 'done'" type="success">已完成</el-tag>
          <el-tag v-if="activeLinks[item.id] === 'unavailable'" type="info">当前不可办理</el-tag>
          <el-button v-if="inventoryLink(item)" :disabled="busy" type="primary" @click="openInventory(item)">查看库存批次</el-button>
          <el-button v-if="approvalException(item)" :disabled="busy" type="primary" @click="openException(item)">查看质量异常</el-button>
          <el-button v-if="approvalReport(item)" :disabled="busy" type="primary" @click="openReport(item)">查看质量报告</el-button>
          <el-button v-if="approvalPlan(item)" :disabled="busy" type="primary" @click="openApproval(item)">查看生产计划</el-button>
          <el-button v-if="!item.readStatus" link type="primary" :disabled="busy" @click="markOne(item.id)">标记已读</el-button>
        </div>
      </div>
      <Pagination :total="total" v-model:page="pageNo" v-model:limit="pageSize" @pagination="loadMessages" />
    </template>
    <template v-else-if="canTasks">
      <p class="text-gray-500">实时业务待办，阅读通知不会完成任务。</p>
      <el-radio-group v-model="scope" @change="loadTasks(false)">
        <el-radio-button value="mine">我的待办</el-radio-button>
        <el-radio-button value="available">可领取任务</el-radio-button>
      </el-radio-group>
      <el-button class="ml-2" :disabled="taskLoading" @click="loadTasks(false)">刷新</el-button>
      <el-alert v-if="taskError" :title="taskError" type="error" :closable="false" class="mt-3" />
      <div v-loading="taskLoading" class="mt-4">
        <el-empty v-if="!taskLoading && !taskError && !tasks.length" description="暂无待办任务" />
        <div v-for="task in tasks" :key="task.id" class="border rounded-lg p-4 mb-3">
          <div class="flex items-center gap-2">
            <Icon icon="ep:clipboard" />
            <strong>{{ labels[task.action] || task.action }}提醒</strong>
            <el-tag size="small">{{ task.status === 'OPEN' ? '待领取' : '处理中' }}</el-tag>
          </div>
          <p>您有一项{{ labels[task.action] || '业务' }}任务，请及时处理。</p>
          <p class="text-gray-500 text-sm">任务编号：{{ task.id }} · {{ formatDate(task.create_time) }}</p>
          <el-button type="primary" :disabled="taskLoading" @click="openTask(task)">{{ task.status === 'OPEN' ? '查看并领取' : '立即处理' }}</el-button>
        </div>
      </div>
      <el-button v-if="cursor" :disabled="taskLoading" @click="loadTasks(true)">加载更多</el-button>
    </template>
  </ContentWrap>
</template>

<script setup lang="ts">
import { ref, computed, watch, onMounted, onBeforeUnmount } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/store/modules/user'
import { seedProductEnabled, seedRouteAllowed } from '@/router/seedProduct'
import * as Notify from '@/api/system/notify/message'
import { taskNoticeState, taskPage, type SeedTask, type TaskScope } from '@/api/seed/business'

defineOptions({ name: 'SystemMyNotify' })
const user = useUserStore()
const router = useRouter()
const canTasks = computed(() => seedProductEnabled && seedRouteAllowed('/seed/tasks', user.getRoles))
const tab = ref('messages')
const filter = ref('all')
const pageNo = ref(1), pageSize = ref(10), total = ref(0), unreadCount = ref(0)
const list = ref<Notify.NotifyMessageVO[]>([])
const activeLinks = ref<Record<number, TaskScope | 'unavailable'>>({})
const loading = ref(false), busy = ref(false), error = ref('')
const scope = ref<TaskScope>('available')
const tasks = ref<SeedTask[]>([]), cursor = ref<string | null>(null)
const taskLoading = ref(false), taskError = ref('')
let generation = 0, taskGeneration = 0, session = 0
const labels: Record<string, string> = {
  'plan:review': '生产计划审批', 'harvest:complete': '收获登记', 'processing:complete': '加工登记',
  'report:submit': '质量检验', 'report:review': '质量审核', 'exception:handle': '异常处置',
  'exception:decide': '处置决策', 'receipt:confirm': '仓储入库'
}
function formatDate(value: unknown) {
  if (!value) return ''
  const date = new Date(/^\d{13}$/.test(String(value)) ? Number(value) : String(value))
  return Number.isNaN(date.getTime()) ? String(value) : date.toLocaleString('zh-CN', { hour12: false })
}
async function loadMessages() {
  const version = ++generation
  loading.value = true; error.value = ''; activeLinks.value = {}
  try {
    const result = await Notify.getMyNotifyMessagePage({ pageNo: pageNo.value, pageSize: pageSize.value,
      ...(filter.value === 'all' ? {} : { readStatus: filter.value === 'read' }) })
    if (version !== generation) return
    list.value = result.list; total.value = result.total
    if (canTasks.value && list.value.some(item => taskLink(item))) {
      try {
        const results = await Promise.all(list.value.map(async item => {
          const link = taskLink(item)
          if (!link) return undefined
          try { return { id: item.id, state: (await taskNoticeState(link.taskId)).state } }
          catch { return undefined }
        }))
        if (version !== generation) return
        for (const result of results) if (result) activeLinks.value[result.id] = result.state
      } catch { /* Unknown state: never advertise a verified actionable task. */ }
    }
    const count = await Notify.getUnreadNotifyMessageCount()
    if (version === generation) unreadCount.value = Number(count) || 0
  } catch { if (version === generation) error.value = '消息查询失败，请刷新重试。' }
  finally { if (version === generation) loading.value = false }
}
function reload() { pageNo.value = 1; void loadMessages() }
async function mark(ids?: number[]) {
  if (busy.value) return
  const version = session
  busy.value = true
  try {
    if (ids) await Notify.updateNotifyMessageRead(ids)
    else await Notify.updateAllNotifyMessageRead()
    if (version !== session) return
    window.dispatchEvent(new Event('seed-notify-read'))
    reload()
  } catch { if (version === session) error.value = '标记已读失败，请重试。' }
  finally { if (version === session) busy.value = false }
}
const markOne = (id: number) => mark([id])
const markAll = () => mark()
async function loadTasks(append = false) {
  if (!canTasks.value) return
  const version = ++taskGeneration
  if (!append) { tasks.value = []; cursor.value = null }
  taskLoading.value = true; taskError.value = ''
  try {
    const result = await taskPage(scope.value, append ? cursor.value || undefined : undefined)
    if (version !== taskGeneration || !canTasks.value) return
    tasks.value = append ? [...tasks.value, ...result.items] : result.items
    cursor.value = result.nextCursor
  } catch { if (version === taskGeneration) taskError.value = '待办查询失败，请刷新重试。' }
  finally { if (version === taskGeneration) taskLoading.value = false }
}
function inventoryLink(item: Notify.NotifyMessageVO): string | undefined {
  if (item.templateCode !== 'seed_inventory_alert' || !seedProductEnabled || !seedRouteAllowed('/seed/warehouse', user.getRoles) || !user.getPermissions.has('seed:inventory:read')) return
  let params: unknown = item.templateParams
  if (typeof params === 'string') { try { params = JSON.parse(params) } catch { return } }
  if (!params || typeof params !== 'object') return
  const id = (params as Record<string, unknown>).lotId
  return typeof id === 'string' && /^[1-9]\d{0,18}$/.test(id) ? id : undefined
}
async function openInventory(item: Notify.NotifyMessageVO) {
  const lotId = inventoryLink(item), version = session
  if (!lotId || busy.value) return
  if (!item.readStatus) await markOne(item.id)
  if (version === session && inventoryLink(item) === lotId) void router.push({ path: '/seed/warehouse', query: { lotId } })
}
function approvalException(item: Notify.NotifyMessageVO): string | undefined {
  if (item.templateCode !== 'seed_approval_notice' || !seedProductEnabled || !seedRouteAllowed('/seed/quality', user.getRoles)) return
  let params: unknown = item.templateParams
  if (typeof params === 'string') { try { params = JSON.parse(params) } catch { return } }
  if (!params || typeof params !== 'object') return
  const id = (params as Record<string, unknown>).exceptionId
  return typeof id === 'string' && /^[1-9]\d{0,18}$/.test(id) ? id : undefined
}
async function openException(item: Notify.NotifyMessageVO) {
  const exceptionId = approvalException(item), version = session
  if (!exceptionId || busy.value) return
  if (!item.readStatus) await markOne(item.id)
  if (version === session && approvalException(item) === exceptionId) void router.push({ path: '/seed/quality', query: { exceptionId } })
}
function approvalReport(item: Notify.NotifyMessageVO): string | undefined {
  if (item.templateCode !== 'seed_approval_notice' || !seedProductEnabled || !seedRouteAllowed('/seed/quality', user.getRoles)) return
  let params: unknown = item.templateParams
  if (typeof params === 'string') { try { params = JSON.parse(params) } catch { return } }
  if (!params || typeof params !== 'object') return
  const id = (params as Record<string, unknown>).reportId
  return typeof id === 'string' && /^[1-9]\d{0,18}$/.test(id) ? id : undefined
}
async function openReport(item: Notify.NotifyMessageVO) {
  const reportId = approvalReport(item), version = session
  if (!reportId || busy.value) return
  if (!item.readStatus) await markOne(item.id)
  if (version === session && approvalReport(item) === reportId) void router.push({ path: '/seed/quality', query: { reportId } })
}
function approvalPlan(item: Notify.NotifyMessageVO): string | undefined {
  if (item.templateCode !== 'seed_approval_notice' || !seedProductEnabled || !seedRouteAllowed('/seed/production', user.getRoles)) return
  let params: unknown = item.templateParams
  if (typeof params === 'string') { try { params = JSON.parse(params) } catch { return } }
  if (!params || typeof params !== 'object') return
  const id = (params as Record<string, unknown>).planId
  return typeof id === 'string' && /^[1-9]\d{0,18}$/.test(id) ? id : undefined
}
async function openApproval(item: Notify.NotifyMessageVO) {
  const planId = approvalPlan(item), version = session
  if (!planId || busy.value) return
  if (!item.readStatus) await markOne(item.id)
  if (version === session && approvalPlan(item) === planId) void router.push({ path: '/seed/production', query: { planId } })
}
function taskLink(item: Notify.NotifyMessageVO): { taskId: string; scope: TaskScope } | undefined {
  if (!canTasks.value || item.templateCode !== 'seed_task_notice') return
  let params: unknown = item.templateParams
  if (typeof params === 'string') {
    try { params = JSON.parse(params) } catch { return }
  }
  if (!params || typeof params !== 'object') return
  const data = params as Record<string, unknown>
  if (typeof data.taskId !== 'string' || !/^[1-9]\d{0,18}$/.test(data.taskId)) return
  if (data.scope !== 'mine' && data.scope !== 'available') return
  return { taskId: data.taskId, scope: data.scope }
}
async function openNoticeTask(item: Notify.NotifyMessageVO) {
  const query = taskLink(item)
  if (!query || busy.value) return
  const version = session
  let currentScope: TaskScope
  try {
    const state = (await taskNoticeState(query.taskId)).state
    if (version !== session) return
    activeLinks.value[item.id] = state
    if (state !== 'mine' && state !== 'available') return
    currentScope = state
  } catch { if (version === session) error.value = '任务状态查询失败，请重试。'; return }
  if (!item.readStatus) await markOne(item.id)
  if (version !== session || !canTasks.value) return
  void router.push({ path: '/seed/tasks', query: { ...query, scope: currentScope } })
}
async function openTask(task: SeedTask) {
  if (!canTasks.value || taskLoading.value || !tasks.value.some(t => t.id === task.id)) return
  const version = session, request = taskGeneration
  taskLoading.value = true; taskError.value = ''
  try {
    const state = (await taskNoticeState(task.id)).state
    if (version !== session || request !== taskGeneration || !canTasks.value) return
    if (state !== 'mine' && state !== 'available') {
      await loadTasks(false)
      if (version === session) taskError.value = '该任务已完成或当前不可办理，待办列表已刷新。'
      return
    }
    await router.push({ path: '/seed/tasks', query: { taskId: task.id, scope: state } })
  } catch {
    if (version === session && request === taskGeneration) taskError.value = '任务状态查询失败，请重试。'
  } finally {
    if (version === session && request === taskGeneration) taskLoading.value = false
  }
}
watch(tab, value => { if (value === 'tasks') void loadTasks(); else reload() })
watch(() => [user.user.id, canTasks.value], () => {
  ++session; ++generation; ++taskGeneration
  activeLinks.value = {}; list.value = []; tasks.value = []; unreadCount.value = 0; total.value = 0; cursor.value = null
  busy.value = false; loading.value = false; taskLoading.value = false; tab.value = 'messages'
  if (user.user.id) reload()
})
let refreshTimer: ReturnType<typeof setInterval> | undefined
function refreshVisible() {
  if (document.visibilityState !== 'visible' || !user.user.id || busy.value) return
  if (tab.value === 'messages' && !loading.value) void loadMessages()
  else if (tab.value === 'tasks' && !taskLoading.value && !tasks.value.length) void loadTasks()
}
onMounted(() => {
  reload()
  refreshTimer = setInterval(refreshVisible, 30000)
  document.addEventListener('visibilitychange', refreshVisible)
})
onBeforeUnmount(() => {
  ++session; ++generation; ++taskGeneration
  clearInterval(refreshTimer)
  document.removeEventListener('visibilitychange', refreshVisible)
})
</script>
