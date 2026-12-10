<template>
  <SeedPage title="AI能力中心" description="统一查看模型、共享能力与业务助手任务配置" :loading="busy" :error="error">
    <template #actions><el-button :loading="busy" @click="load"><Icon icon="ep:refresh" />刷新能力目录</el-button></template>
    <template v-if="data">
      <el-alert :title="data.access === 'technical' ? '技术管理视图 · 只读' : '产品经理视图 · 只读'" type="info" :closable="false" />
      <div class="inventory-metrics">
        <SeedMetric label="模型数量" :value="data.models.length" />
        <SeedMetric label="共享能力" :value="data.capabilities.length" />
        <SeedMetric label="业务助手" :value="data.assistants.length" />
      </div>
      <SeedPanel title="模型配置" description="安装检测不代表推理质量或运行验收通过">
        <el-table :data="data.models" stripe>
          <el-table-column prop="name" label="模型" min-width="180" />
          <el-table-column prop="purpose" label="用途" />
          <el-table-column label="安装检测"><template #default="{ row }"><el-tag :type="row.status === '已安装' ? 'success' : 'info'">{{ row.status }}</el-tag></template></el-table-column>
        </el-table>
      </SeedPanel>
      <SeedPanel title="共享能力目录">
        <el-table :data="data.capabilities" stripe>
          <el-table-column prop="name" label="能力" min-width="150" />
          <el-table-column v-if="data.access === 'technical'" prop="implementation" label="代码实现" min-width="140" />
          <el-table-column label="复用场景" min-width="220"><template #default="{ row }">{{ row.consumers.join('、') }}</template></el-table-column>
        </el-table>
      </SeedPanel>
      <SeedPanel title="业务助手任务配置">
        <el-table :data="data.assistants" stripe>
          <el-table-column prop="name" label="助手" min-width="150" />
          <el-table-column prop="task" label="任务约束" min-width="240" />
        </el-table>
      </SeedPanel>
      <el-alert title="当前配置由代码维护；Prompt版本、动态Skill注册、审批及发布尚未实现。" type="info" :closable="false" />
    </template>
    <el-empty v-else-if="!busy && !error" description="暂无能力目录" />
  </SeedPage>
</template>
<script setup lang="ts">
import SeedPage from './components/SeedPage.vue'
import SeedPanel from './components/SeedPanel.vue'
import SeedMetric from './components/SeedMetric.vue'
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

<style scoped>
.inventory-metrics { display: grid; grid-template-columns: repeat(auto-fit,minmax(160px,1fr)); gap: 16px; }
</style>
