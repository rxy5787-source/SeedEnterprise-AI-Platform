<template>
  <section class="seed-panel">
    <header v-if="title || $slots.actions" class="seed-panel__header">
      <div><h2 v-if="title">{{ title }}</h2><p v-if="description">{{ description }}</p></div>
      <div class="seed-panel__actions"><slot name="actions" /></div>
    </header>
    <div class="seed-panel__body"><slot /></div>
  </section>
</template>
<script setup lang="ts">
defineProps<{ title?: string; description?: string }>()
</script>
<style scoped>
.seed-panel { min-width: 0; border: 1px solid var(--el-border-color-light); border-radius: 10px; background: var(--el-bg-color); overflow: hidden; }
.seed-panel__header { display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap; padding: 16px 20px; border-bottom: 1px solid var(--el-border-color-lighter); }
h2 { font-size: 16px; font-weight: 600; margin: 0; }
p { color: var(--el-text-color-secondary); font-size: 13px; margin: 6px 0 0; }
.seed-panel__body { padding: 20px; min-width: 0; }
.seed-panel__actions { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
</style>
