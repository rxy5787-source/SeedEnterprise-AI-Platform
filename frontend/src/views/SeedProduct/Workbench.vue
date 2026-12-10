<template>
  <SeedPage title="企业工作台" description="从业务资料管理到证据问答，按工作任务选择入口">
    <SeedPanel title="开始工作" description="选择与你当前任务相关的功能">
      <div class="workspace">
        <el-card v-for="item in entries" :key="item.path" shadow="hover">
          <Icon :icon="item.icon" class="tile-icon" :size="28" />
          <h2>{{ item.title }}</h2><p>{{ item.description }}</p>
          <RouterLink :to="item.path">{{ item.action }} <span aria-hidden="true">→</span></RouterLink>
        </el-card>
      </div>
    </SeedPanel>
    <SeedPanel title="使用流程">
      <el-steps :active="0" finish-status="success" align-center>
        <el-step title="准备资料" description="选择已有知识库" />
        <el-step title="提出问题" description="明确业务对象" />
        <el-step title="核对依据" description="查看原文与反馈" />
      </el-steps>
      <p class="muted">当前系统提供只读资料查询，不替代业务审批或人工决策。</p>
    </SeedPanel>
  </SeedPage>
</template>
<script setup lang="ts">
import SeedPage from './components/SeedPage.vue'
import SeedPanel from './components/SeedPanel.vue'
import { seedRouteAllowed } from '@/router/seedProduct'
import { useUserStore } from '@/store/modules/user'
const user = useUserStore()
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
.tile-icon { color:var(--el-color-primary); }
h2 { font-size:17px; margin:12px 0; }
p { color:var(--el-text-color-secondary); line-height:1.7; }
a { color:var(--el-color-primary); font-weight:600; }
.muted { margin-top:20px; font-size:13px; }
</style>
