<template>
  <SeedPage title="AI能力中心" description="查看共享AI能力、业务复用关系及模型配置" :loading="busy" :error="error">
    <template #actions><el-tag effect="plain">{{ data?.access === 'technical' ? '技术管理视图' : data?.access === 'product' ? '产品经理视图' : '能力目录' }} · 只读</el-tag><el-button :loading="busy" @click="load"><Icon icon="ep:refresh" />刷新目录</el-button></template>
    <template v-if="data">
      <div class="inventory-metrics">
        <SeedMetric label="配置模型" :value="data.models.length" detail="不代表模型已通过运行验收" />
        <SeedMetric label="共享能力" :value="data.capabilities.length" detail="当前代码提供的公共能力" />
        <SeedMetric label="业务助手" :value="data.assistants.length" detail="只读资料查询" />
      </div>
      <SeedPanel title="能力管理" description="按业务用途查看能力，配置由代码维护">
        <el-tabs v-model="tab">
          <el-tab-pane label="共享能力与复用" name="reuse">
            <div class="capability-grid">
              <el-card v-for="item in data.capabilities" :key="item.name" shadow="never">
                <h3>{{ item.name }}</h3><p>{{ descriptions[item.name] || '共享系统能力' }}</p>
                <el-tag effect="plain">{{ item.consumers.length }} 个配置使用场景</el-tag>
                <div v-if="data.access === 'technical' && item.implementation" class="implementation">实现入口：{{ item.implementation }}</div>
              </el-card>
            </div>
            <h3 class="section-title">能力复用关系</h3>
            <p class="muted">下表表示代码配置中的使用关系，不代表实际调用次数或业务收益。</p>
            <el-table :data="sceneRows" stripe border>
              <el-table-column prop="scene" label="业务场景" min-width="140" fixed />
              <el-table-column v-for="cap in data.capabilities" :key="cap.name" :label="cap.name" min-width="150" align="center">
                <template #default="{ row }"><el-tag v-if="row.capabilities.includes(cap.name)" type="success" effect="plain">已关联</el-tag><span v-else class="muted">—</span></template>
              </el-table-column>
            </el-table>
          </el-tab-pane>
          <el-tab-pane label="模型配置" name="models">
            <el-alert :title="data.access === 'technical' ? '安装检测仅检查本地模型列表，不代表推理服务或质量验收通过。' : '产品经理视图不执行本地模型安装检测。'" type="info" :closable="false" />
            <el-table :data="data.models" stripe>
              <el-table-column prop="name" label="模型名称" min-width="200" />
              <el-table-column prop="purpose" label="业务用途" min-width="130" />
              <el-table-column label="安装检测" min-width="120"><template #default="{row}"><el-tag :type="row.status === '已安装' ? 'success' : row.status === '服务不可达' || row.status === '未安装' ? 'warning' : 'info'">{{ row.status }}</el-tag></template></el-table-column>
            </el-table>
          </el-tab-pane>
          <el-tab-pane label="业务助手配置" name="assistants">
            <div class="capability-grid"><el-card v-for="item in data.assistants" :key="item.key" shadow="never"><h3>{{ item.name }}</h3><el-tag effect="plain">只读查询</el-tag><p>{{ item.task }}</p><p class="muted">任务约束由代码维护</p></el-card></div>
            <RouterLink to="/business-assistants">前往业务智能助手体验</RouterLink>
          </el-tab-pane>
          <el-tab-pane label="建设边界" name="scope">
            <el-descriptions :column="1" border><el-descriptions-item label="当前提供">模型配置查看、共享能力目录、复用关系及助手任务约束</el-descriptions-item><el-descriptions-item label="尚未实现">Prompt版本管理、动态Skill注册、配置审批及发布</el-descriptions-item><el-descriptions-item label="实际使用效果">请在效果评估中心查看已保存的业务问答统计</el-descriptions-item></el-descriptions>
            <p><RouterLink to="/effect-evaluation">前往效果评估中心</RouterLink></p>
          </el-tab-pane>
        </el-tabs>
      </SeedPanel>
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
const tab = ref('reuse')
const descriptions: Record<string, string> = {
  '文本切片与向量化': '将上传资料转换为可检索的知识片段。',
  '知识检索与证据问答': '从知识库检索相关资料并生成带依据的回答。',
  '知识库归属校验': '校验当前用户与租户是否有权访问所选知识库。'
}
const sceneRows = computed(() => {
  const capabilities = data.value?.capabilities || []
  return [...new Set(capabilities.flatMap(item => item.consumers))].map(scene => ({
    scene, capabilities: capabilities.filter(item => item.consumers.includes(scene)).map(item => item.name)
  }))
})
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
.capability-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,240px),1fr)); gap:16px; margin:16px 0; }
.capability-grid h3 { font-size:16px; margin:0 0 12px; }
.capability-grid p { line-height:1.7; overflow-wrap:anywhere; }
.muted,.implementation { color:var(--el-text-color-secondary); font-size:13px; }
.implementation { margin-top:12px; overflow-wrap:anywhere; }
.section-title { font-size:16px; margin-top:24px; }
</style>
