<template>
  <div class="seed-metric">
    <span class="seed-metric__label">{{ label }}</span>
    <strong>{{ value }}</strong>
    <span v-if="detail" class="seed-metric__detail">{{ detail }}</span>
  </div>
</template>
<script setup lang="ts">
defineProps<{ label: string; value: string | number; detail?: string }>()
</script>
<style scoped>
.seed-metric { display: flex; flex-direction: column; gap: 10px; min-width: 0; padding: 18px 20px; border: 1px solid var(--el-border-color-light); border-radius: 10px; background: var(--el-bg-color); }
.seed-metric__label,.seed-metric__detail { color: var(--el-text-color-secondary); font-size: 13px; }
strong { font-size: 26px; line-height: 1.3; font-weight: 650; font-variant-numeric: tabular-nums; overflow-wrap: anywhere; }
</style>
