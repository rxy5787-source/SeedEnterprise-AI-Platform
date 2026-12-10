<template>
  <ContentWrap>
    <h1>业务智能助手</h1>
    <p>选择业务场景，复用本人可访问的知识资产。所有回答均需原文依据。</p>
    <el-alert v-if="error" :title="error" type="error" :closable="false" />
    <div class="cards">
      <el-card v-for="item in assistants" :key="item.key" shadow="never">
        <h2>{{ item.title }}</h2><p>{{ item.description }}</p>
        <el-button :type="active === item.key ? 'primary' : 'default'" :disabled="busy" @click="choose(item.key)">使用助手</el-button>
      </el-card>
    </div>
    <el-form label-position="top" @submit.prevent="execute">
      <el-form-item label="知识来源">
        <el-select v-model="library" :disabled="busy" @change="result = undefined">
          <el-option v-for="item in libraries" :key="item.id" :label="item.name" :value="item.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="业务问题">
        <el-input v-model.trim="question" type="textarea" :rows="4" maxlength="500" :disabled="busy" :placeholder="current?.example" />
      </el-form-item>
      <el-button type="primary" native-type="submit" :loading="busy" :disabled="!library || !question">执行查询</el-button>
    </el-form>
    <section v-if="result">
      <h2>业务查询结果</h2>
      <p class="answer">{{ result.answer }}</p>
      <details v-for="source in result.sources" :key="source.reference">
        <summary>[{{ source.reference }}] {{ source.name }} · 第 {{ source.number }} 段</summary>
        <p class="answer">{{ source.excerpt }}</p>
      </details>
      <p>实际耗时：{{ result.elapsed_ms }} ms</p>
      <RouterLink :to="{ path: '/ai-qa', query: { library, session: result.session_id } }">查看问答历史并反馈</RouterLink>
    </section>
    <p>当前为只读资料查询助手，不执行审批、修改业务数据或自动决策。</p>
  </ContentWrap>
</template>
<script setup lang="ts">
import { getAccessToken, getTenantId } from '@/utils/auth'
const assistants = [
  { key: 'research', title: '研发资料助手', description: '查询品种、批次和研发记录', example: '某品种的研发记录中有哪些明确事实？' },
  { key: 'quality', title: '质量资料助手', description: '查询检测、留样和质量记录', example: '青穗17种子批次的留样编号是什么？' },
  { key: 'operations', title: '经营培训助手', description: '查询产品资料、制度及培训信息', example: '资料中明确规定的操作流程是什么？' }
]
const active = ref('research')
const current = computed(() => assistants.find(item => item.key === active.value))
const libraries = ref<{id: number; name: string}[]>([])
const library = ref<number>()
const question = ref('')
const busy = ref(false)
const error = ref('')
type Result = {session_id: number; answer: string; elapsed_ms: number; sources: {reference: number; name: string; number: number; excerpt: string}[]}
const result = ref<Result>()
function choose(key: string) { active.value = key; result.value = undefined; question.value = '' }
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
.cards { display: grid; grid-template-columns: repeat(auto-fit,minmax(210px,1fr)); gap: 16px; margin: 20px 0; }
.answer { white-space: pre-wrap; overflow-wrap: anywhere; }
details { padding: 8px 0; }
</style>
