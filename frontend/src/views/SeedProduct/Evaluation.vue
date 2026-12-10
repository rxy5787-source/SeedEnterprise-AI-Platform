<template>
  <ContentWrap>
    <h1>效果评估中心</h1>
    <p>基于已保存的实际问答记录，观察技术表现、用户反馈及知识复用。</p>
    <el-button :loading="busy" @click="load">刷新统计</el-button>
    <el-alert v-if="error" :title="error" type="error" :closable="false" />
    <template v-if="data">
      <p>统计范围：{{ data.scope }}；不包含失败请求及未保存的旧接口调用。</p>
      <el-empty v-if="!data.total.turns" description="暂无问答记录，请先使用智能问答或业务助手" />
      <h2>技术表现</h2>
      <div class="metrics">
        <el-card shadow="never">平均响应耗时<h2>{{ latency(data.total.avg_ms) }}</h2></el-card>
        <el-card shadow="never">引用覆盖率<h2>{{ percent(data.total.cited, data.total.turns) }}</h2><p>{{ data.total.cited }} / {{ data.total.turns }}</p></el-card>
        <el-card shadow="never">明确无依据回答次数<h2>{{ data.total.no_answer }}</h2></el-card>
      </div>
      <p>引用覆盖率不等于引用正确率；准确率、幻觉率及失败率尚无可靠评测数据。</p>
      <h2>用户体验与业务使用</h2>
      <div class="metrics">
        <el-card shadow="never">已保存问答<h2>{{ data.total.turns }}</h2></el-card>
        <el-card shadow="never">反馈覆盖率<h2>{{ percent(data.total.rated, data.total.turns) }}</h2></el-card>
        <el-card shadow="never">有帮助比例（已反馈）<h2>{{ percent(data.total.helpful, data.total.rated) }}</h2><p>{{ data.total.helpful }} / {{ data.total.rated }}</p></el-card>
        <el-card shadow="never">跨场景复用知识库<h2>{{ data.reused_libraries }}</h2></el-card>
      </div>
      <h2>业务场景对比</h2>
      <el-table :data="data.groups">
        <el-table-column prop="name" label="场景" min-width="150" />
        <el-table-column prop="turns" label="问答次数" />
        <el-table-column prop="libraries" label="使用知识库" />
        <el-table-column label="引用覆盖率"><template #default="{row}">{{ percent(row.cited,row.turns) }}</template></el-table-column>
        <el-table-column label="平均耗时"><template #default="{row}">{{ latency(row.avg_ms) }}</template></el-table-column>
        <el-table-column prop="rated" label="反馈数" />
        <el-table-column label="有帮助比例"><template #default="{row}">{{ percent(row.helpful,row.rated) }}</template></el-table-column>
      </el-table>
      <p>跨场景复用指同一知识库至少出现在两个不同问答场景。业务节省工时、任务完成率需额外采集，当前不估算。</p>
    </template>
  </ContentWrap>
</template>
<script setup lang="ts">
import { getAccessToken, getTenantId } from '@/utils/auth'
type Metrics = { turns: number; rated: number; helpful: number; cited: number; no_answer: number; avg_ms: number | null; libraries: number }
type Evaluation = { scope: string; total: Metrics; groups: (Metrics & {name: string; key: string | null})[]; reused_libraries: number }
const data = ref<Evaluation>()
const busy = ref(false)
const error = ref('')
function percent(n: number, d: number) { return d ? (100*n/d).toFixed(1) + '%' : '暂无数据' }
function latency(ms: number | null) { return ms === null ? '暂无数据' : (ms/1000).toFixed(2) + ' s' }
async function load() {
  if (busy.value) return
  busy.value = true; error.value = ''; data.value = undefined
  try {
    const token = getAccessToken(), tenant = getTenantId()
    if (!token || !tenant) throw new Error('请重新登录')
    const response = await fetch('/d0-rag-api/libraries/evaluation', {headers: {Authorization: 'Bearer ' + token, 'tenant-id': String(tenant)}})
    const output = await response.json()
    if (!response.ok) throw new Error(output.error || '统计读取失败')
    data.value = output
  } catch (e) { error.value = e instanceof Error ? e.message : '统计读取失败' }
  finally { busy.value = false }
}
onMounted(load)
</script>
<style scoped>
.metrics { display: grid; grid-template-columns: repeat(auto-fit,minmax(160px,1fr)); gap: 12px; margin: 12px 0; }
.metrics h2 { margin: 10px 0; }
</style>
