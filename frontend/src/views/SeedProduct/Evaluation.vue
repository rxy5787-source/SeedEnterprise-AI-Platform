<template>
  <SeedPage title="效果评估中心" description="基于实际问答记录观察技术表现、用户反馈和业务使用" :loading="busy" :error="error">
    <template #actions><el-button :loading="busy" @click="load"><Icon icon="ep:refresh" />刷新统计</el-button></template>
    <BusinessEvaluation/>
    <template v-if="data">
      <el-alert :title="'统计范围：' + data.scope" description="累计已保存记录，不包含失败请求及未保存的旧接口调用。" type="info" :closable="false" />
      <el-empty v-if="!data.total.turns" description="暂无问答记录，请先使用智能问答或业务助手"><RouterLink to="/ai-qa">前往智能问答</RouterLink></el-empty>
      <div class="metrics">
        <SeedMetric label="已保存问答" :value="data.total.turns" />
        <SeedMetric label="平均响应耗时" :value="latency(data.total.avg_ms)" />
        <SeedMetric label="引用覆盖率" :value="percent(data.total.cited,data.total.turns)" :detail="data.total.cited + ' / ' + data.total.turns + ' 条问答'" />
        <SeedMetric label="跨场景复用知识库" :value="data.reused_libraries" detail="至少用于两个问答场景" />
      </div>
      <div class="analysis-grid">
        <SeedPanel title="技术表现" description="观察回答依据与响应耗时">
          <div class="stat-line"><span>含引用回答</span><strong>{{ data.total.cited }} / {{ data.total.turns }}</strong></div>
          <el-progress :percentage="ratio(data.total.cited,data.total.turns)" :show-text="false" />
          <div class="stat-line"><span>明确无依据回答</span><strong>{{ data.total.no_answer }}</strong></div>
          <div class="stat-line"><span>平均响应耗时</span><strong>{{ latency(data.total.avg_ms) }}</strong></div>
          <p class="muted">引用覆盖率不等于引用正确率；无依据回答不等于模型错误。</p>
        </SeedPanel>
        <SeedPanel title="用户反馈" description="仅统计用户主动提交的评价">
          <div class="stat-line"><span>反馈覆盖率</span><strong>{{ percent(data.total.rated,data.total.turns) }}</strong></div>
          <el-progress :percentage="ratio(data.total.rated,data.total.turns)" :show-text="false" />
          <div class="stat-line"><span>有帮助 / 无帮助</span><strong>{{ data.total.helpful }} / {{ data.total.rated - data.total.helpful }}</strong></div>
          <div class="stat-line"><span>有帮助比例（已反馈）</span><strong>{{ percent(data.total.helpful,data.total.rated) }}</strong></div>
          <p class="muted">未反馈 {{ data.total.turns - data.total.rated }} 条；不能视为满意或不满意。</p>
        </SeedPanel>
      </div>
      <SeedPanel title="业务场景对比" description="各场景的实际使用量与评估表现">
        <div v-for="group in data.groups" :key="group.name" class="scene-bar"><span>{{ group.name }}</span><el-progress :percentage="ratio(group.turns,data.total.turns)" :show-text="false" /><strong>{{ group.turns }} 次</strong></div>
        <el-table :data="data.groups" stripe>
          <el-table-column prop="name" label="场景" min-width="150" />
          <el-table-column prop="turns" label="问答次数" min-width="95" />
          <el-table-column prop="libraries" label="使用知识库" min-width="110" />
          <el-table-column label="引用覆盖率" min-width="110"><template #default="{row}">{{ percent(row.cited,row.turns) }}</template></el-table-column>
          <el-table-column label="平均耗时" min-width="110"><template #default="{row}">{{ latency(row.avg_ms) }}</template></el-table-column>
          <el-table-column prop="rated" label="反馈数" min-width="90" />
          <el-table-column label="有帮助比例" min-width="110"><template #default="{row}">{{ percent(row.helpful,row.rated) }}</template></el-table-column>
        </el-table>
      </SeedPanel>
      <SeedPanel title="待核查事项" description="依据当前统计生成的规则提示，不是自动诊断结论">
        <el-empty v-if="!observations.length" description="当前没有触发规则的事项" :image-size="60" />
        <el-alert v-for="item in observations" :key="item" :title="item" type="info" :closable="false" class="observation" />
      </SeedPanel>
      <SeedPanel title="指标边界"><p class="muted">准确率、幻觉率、失败率、业务节省工时及任务完成率尚无可靠数据，当前不估算。跨场景复用仅统计同一知识库出现在至少两个问答场景。</p></SeedPanel>
    </template>
  </SeedPage>
</template>
<script setup lang="ts">
import BusinessEvaluation from './BusinessEvaluation.vue'
import SeedPage from './components/SeedPage.vue'
import SeedPanel from './components/SeedPanel.vue'
import SeedMetric from './components/SeedMetric.vue'
import { getAccessToken, getTenantId } from '@/utils/auth'
type Metrics = { turns: number; rated: number; helpful: number; cited: number; no_answer: number; avg_ms: number | null; libraries: number }
type Evaluation = { scope: string; total: Metrics; groups: (Metrics & {name: string; key: string | null})[]; reused_libraries: number }
const data = ref<Evaluation>()
function ratio(n: number,d: number) { return d ? Math.max(0,Math.min(100,100*n/d)) : 0 }
const observations = computed(() => {
  const t = data.value?.total
  if (!t || !t.turns) return ['暂无样本，请先积累真实业务问答记录。']
  const items: string[] = []
  if (t.no_answer) items.push('存在 ' + t.no_answer + ' 条明确无依据回答，建议人工核对资料覆盖范围和检索结果。')
  if (t.rated < t.turns) items.push('有 ' + (t.turns-t.rated) + ' 条问答未反馈，建议补充用户评价后再判断体验。')
  if (t.rated > t.helpful) items.push('有 ' + (t.rated-t.helpful) + ' 条无帮助反馈，建议复查对应问题与回答。')
  if (data.value?.groups.some(g => !g.turns)) items.push('部分业务场景尚无使用记录，不能判断其实际效果。')
  return items
})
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
.metrics { display:grid; grid-template-columns:repeat(auto-fit,minmax(180px,1fr)); gap:16px; }
.analysis-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,320px),1fr)); gap:16px; }
.stat-line { display:flex; justify-content:space-between; gap:12px; margin:16px 0 8px; }
.muted { color:var(--el-text-color-secondary); font-size:13px; line-height:1.7; }
.scene-bar { display:grid; grid-template-columns:minmax(110px,150px) minmax(0,1fr) 65px; align-items:center; gap:12px; margin:12px 0; }
.scene-bar strong { text-align:right; font-size:13px; }
.observation { margin-bottom:10px; }
</style>
