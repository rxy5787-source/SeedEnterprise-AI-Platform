<template>
  <article class="message-card" :class="{ 'is-unread': unread }">
    <span class="message-icon" aria-hidden="true"><Icon :icon="icon" :size="20" /></span>
    <div class="message-main">
      <header class="message-heading">
        <h3>{{ title }}</h3>
        <slot name="status" />
      </header>
      <div v-if="$slots.default" class="message-body"><slot /></div>
      <div v-if="$slots.reference" class="message-reference"><slot name="reference" /></div>
    </div>
    <div class="message-side">
      <time v-if="time">{{ time }}</time>
      <div v-if="$slots.actions" class="message-actions"><slot name="actions" /></div>
    </div>
  </article>
</template>

<script setup lang="ts">
defineProps<{ icon: string; title: string; time: string; unread?: boolean }>()
</script>

<style scoped>
.message-card {
  display: grid;
  grid-template-columns: 42px minmax(0, 1fr) minmax(132px, auto);
  align-items: start;
  gap: 16px;
  padding: 18px;
  margin-block: 0 12px;
  border: 1px solid var(--el-border-color-light);
  border-radius: 12px;
  color: var(--el-text-color-primary);
  background: var(--el-bg-color);
}
.message-card.is-unread {
  border-inline-start: 3px solid var(--el-color-primary);
  padding-inline-start: 16px;
  background: var(--el-color-primary-light-9);
}
.message-icon {
  display: grid;
  place-items: center;
  width: 42px;
  height: 42px;
  border-radius: 10px;
  background: var(--el-fill-color-light);
  color: var(--el-color-primary);
}
.message-heading, .message-actions { display: flex; align-items: center; flex-wrap: wrap; gap: 8px; }
.message-heading h3 { margin: 0; font-size: 16px; font-weight: 650; overflow-wrap: anywhere; }
.message-body { color: var(--el-text-color-regular); line-height: 1.65; white-space: pre-wrap; overflow-wrap: anywhere; }
.message-body :deep(p) { margin: 6px 0 0; }
.message-reference { margin-top: 8px; font-variant-numeric: tabular-nums; }
.message-reference, .message-side time { color: var(--el-text-color-secondary); font-size: 12px; }
.message-side { display: flex; flex-direction: column; align-items: flex-end; gap: 8px; }
.message-actions { justify-content: flex-end; }
.message-actions:empty { display: none; }
.message-actions :deep(.el-button) { margin: 0; }
@media (max-width: 680px) {
  .message-card { grid-template-columns: 42px minmax(0, 1fr); gap: 10px; padding: 14px; }
  .message-card.is-unread { padding-inline-start: 12px; }
  .message-side { grid-column: 2; flex-direction: row; flex-wrap: wrap; align-items: center; justify-content: space-between; }
  .message-actions { justify-content: flex-start; }
}
</style>
