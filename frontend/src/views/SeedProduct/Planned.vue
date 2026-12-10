<template>
  <ContentWrap v-if="section">
    <h1>{{ section.title }}</h1>
    <el-tag type="info" effect="plain">待建设</el-tag>
    <p>{{ section.description }}</p>
  </ContentWrap>
</template>

<script setup lang="ts">
import { seedNavigation } from '@/router/seedProduct'
const route = useRoute()
const section = computed(() => seedNavigation.find((item) =>
  item.path === route.path && 'description' in item
) as Extract<typeof seedNavigation[number], { description: string }> | undefined)
</script>
