<template>
  <SeedPage title="业务智能助手" description="按工作任务选择助手，复用已有知识资产" :error="error">
    <template v-if="!selectedAssistant">
      <SeedPanel title="选择工作场景" description="三个助手共享知识检索能力，回答范围由所选资料决定">
        <div class="assistant-grid">
          <el-card v-for="item in assistants" :key="item.key" shadow="hover" class="assistant-card">
            <div class="assistant-icon"><Icon :icon="item.icon" :size="28" /></div>
            <h2>{{ item.title }}</h2><p>{{ item.description }}</p>
            <el-tag effect="plain" type="info">只读资料查询</el-tag>
            <div class="example"><strong>示例任务</strong><p>{{ item.example }}</p></div>
            <el-button type="primary" :disabled="busy" @click="choose(item.key)">开始使用 <Icon icon="ep:arrow-right" /></el-button>
          </el-card>
        </div>
      </SeedPanel>
      <el-alert title="助手不会执行审批、修改业务数据或自动作出业务决策。" type="info" :closable="false" />
    </template>
    <template v-else>
      <SeedPanel :title="current?.title" :description="current?.description">
        <template #actions><el-button :disabled="busy" @click="back">返回助手列表</el-button></template>
        <el-empty v-if="!libraries.length && !busy" description="当前账号没有可访问的知识库"><RouterLink to="/d0-rag">前往知识资产中心</RouterLink></el-empty>
        <el-form v-else label-position="top" @submit.prevent="execute">
          <el-form-item label="1. 选择知识来源" required><el-select v-model="library" :disabled="busy" placeholder="选择包含相关资料的知识库" @change="result = undefined"><el-option v-for="item in libraries" :key="item.id" :label="item.name" :value="item.id" /></el-select></el-form-item>
          <el-form-item label="2. 描述业务任务" required><el-input v-model.trim="question" type="textarea" :autosize="{minRows:3,maxRows:6}" maxlength="500" show-word-limit :disabled="busy" :placeholder="current?.example" /></el-form-item>
          <div class="task-actions"><el-button :disabled="busy" @click="question = current?.example || ''">填入示例问题</el-button><el-button type="primary" native-type="submit" :loading="busy" :disabled="busy || !library || !question">执行查询</el-button></div>
        </el-form>
      </SeedPanel>
      <SeedPanel title="3. 查询结果" description="核对回答与原始资料后再用于业务工作">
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
import { getAccessToken, getTenantId } from '@/utils/auth'
const assistants = [
  { key: 'research', icon: 'ep:reading', title: '研发资料助手', description: '查询品种、批次和研发记录', example: '某品种的研发记录中有哪些明确事实？' },
  { key: 'quality', icon: 'ep:circle-check', title: '质量资料助手', description: '查询检测、留样和质量记录', example: '青穗17种子批次的留样编号是什么？' },
  { key: 'operations', icon: 'ep:school', title: '经营培训助手', description: '查询产品资料、制度及培训信息', example: '资料中明确规定的操作流程是什么？' }
]
const active = ref('research')
const selectedAssistant = ref(false)
const current = computed(() => assistants.find(item => item.key === active.value))
const libraries = ref<{id: number; name: string}[]>([])
const library = ref<number>()
const question = ref('')
const busy = ref(false)
const error = ref('')
type Result = {session_id: number; answer: string; elapsed_ms: number; sources: {reference: number; name: string; number: number; excerpt: string}[]}
const result = ref<Result>()
function choose(key: string) { active.value = key; selectedAssistant.value = true; result.value = undefined; question.value = ''; error.value = '' }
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
</style>
