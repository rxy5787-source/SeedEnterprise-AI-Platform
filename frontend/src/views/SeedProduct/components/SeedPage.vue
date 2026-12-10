<template>
  <div class="seed-page" v-loading="loading">
    <header class="seed-page__header">
      <div><h1>{{ title }}</h1><p v-if="description">{{ description }}</p></div>
      <div class="seed-page__actions"><slot name="actions" /></div>
    </header>
    <el-alert v-if="error" :title="error" type="error" show-icon :closable="false" />
    <slot />
  </div>
</template>
<script setup lang="ts">
defineProps<{ title: string; description?: string; loading?: boolean; error?: string }>()
</script>
<style scoped>
.seed-page { display: grid; gap: 16px; min-width: 0; padding: 4px; color: var(--el-text-color-primary); }
.seed-page__header { display: flex; align-items: center; justify-content: space-between; gap: 16px; flex-wrap: wrap; padding: 20px 24px; background: var(--el-bg-color); border: 1px solid var(--el-border-color-light); border-radius: 10px; }
h1 { font-size: 24px; line-height: 1.4; font-weight: 650; margin: 0; }
p { margin: 6px 0 0; font-size: 14px; line-height: 1.6; color: var(--el-text-color-secondary); }
.seed-page__actions { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
</style>
