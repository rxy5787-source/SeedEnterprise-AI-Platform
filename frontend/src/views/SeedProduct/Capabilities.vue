<template>
  <ContentWrap>
    <h1>AI能力中心</h1>
    <p>统一查看模型、可复用能力及业务助手任务配置。</p>
    <el-alert v-if="error" :title="error" type="error" :closable="false" />
    <el-button :loading="busy" @click="load">刷新能力目录</el-button>
    <template v-if="data">
      <p>{{ data.access === 'technical' ? '技术管理视图 · 只读' : '产品经理视图 · 只读' }}</p>
      <h2>模型配置</h2>
      <el-table :data="data.models">
        <el-table-column prop="name" label="模型" min-width="180" />
        <el-table-column prop="purpose" label="用途" />
        <el-table-column prop="status" label="安装检测" />
      </el-table>
      <p>安装检测不代表推理质量或运行验收通过。</p>
      <h2>共享能力目录</h2>
      <el-table :data="data.capabilities">
        <el-table-column prop="name" label="能力" min-width="150" />
        <el-table-column v-if="data.access === 'technical'" prop="implementation" label="代码实现" min-width="140" />
        <el-table-column label="复用场景" min-width="220">
          <template #default="{ row }">{{ row.consumers.join('、') }}</template>
        </el-table-column>
      </el-table>
      <h2>业务助手任务配置</h2>
      <el-table :data="data.assistants">
        <el-table-column prop="name" label="助手" min-width="150" />
        <el-table-column prop="task" label="任务约束" min-width="240" />
      </el-table>
      <h2>后续管理能力</h2>
      <p>Prompt版本管理、动态Skill注册、配置审批及发布尚未实现。当前配置由代码维护。</p>
    </template>
  </ContentWrap>
</template>
<script setup lang="ts">
import { getAccessToken, getTenantId } from '@/utils/auth'
type Inventory = {
  access: 'technical' | 'product'
  models: {name: string; purpose: string; status: string}[]
  capabilities: {name: string; implementation?: string; consumers: string[]}[]
  assistants: {key: string; name: string; task: string}[]
}
const data = ref<Inventory>()
const busy = ref(false)
const error = ref('')
async function load() {
  if (busy.value) return
  busy.value = true
  error.value = ''
  data.value = undefined
  try {
    const token = getAccessToken(), tenant = getTenantId()
    if (!token || !tenant) throw new Error('请重新登录')
    const response = await fetch('/d0-rag-api/libraries/capabilities', {
      headers: { Authorization: 'Bearer ' + token, 'tenant-id': String(tenant) }
    })
    const output = await response.json()
    if (!response.ok) throw new Error(output.error || '读取能力目录失败')
    data.value = output
  } catch (e) {
    error.value = e instanceof Error ? e.message : '读取能力目录失败'
  } finally { busy.value = false }
}
onMounted(load)
</script>
