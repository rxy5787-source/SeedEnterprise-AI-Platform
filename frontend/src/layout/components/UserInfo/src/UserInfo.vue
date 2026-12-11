<script lang="ts" setup>
import { ElMessageBox } from 'element-plus'
import { getUnreadNotifyMessageCount } from '@/api/system/notify/message'
import { getAccessToken } from '@/utils/auth'

import { useDesign } from '@/hooks/web/useDesign'
import { useUserStore } from '@/store/modules/user'
import LockDialog from './components/LockDialog.vue'
import LockPage from './components/LockPage.vue'
import { useLockStore } from '@/store/modules/lock'

defineOptions({ name: 'UserInfo' })

const { t } = useI18n()

const { push, replace } = useRouter()

const userStore = useUserStore()

const { getPrefixCls } = useDesign()

const prefixCls = getPrefixCls('user-info')

const avatar = computed(() => userStore.user.avatar || undefined)
const userName = computed(() => userStore.user.nickname ?? 'Admin')

// Only the current authenticated session may publish its unread count.
const unreadCount = ref(0)
let requestVersion = 0
let timer: ReturnType<typeof setInterval> | undefined
const refreshUnread = async () => {
  const version = ++requestVersion
  const userId = userStore.user.id
  const token = getAccessToken()
  if (!userId || !token) { unreadCount.value = 0; return }
  try {
    const count = await getUnreadNotifyMessageCount()
    if (version === requestVersion && userId === userStore.user.id && token === getAccessToken()) {
      unreadCount.value = Math.max(0, Number(count) || 0)
    }
  } catch {
    // A notification failure must not block the workbench.
  }
}
watch(() => userStore.user.id, () => {
  unreadCount.value = 0
  void refreshUnread()
}, { immediate: true })
onMounted(() => {
  timer = setInterval(refreshUnread, 30000)
  window.addEventListener('seed-notify-read', refreshUnread)
})
onUnmounted(() => {
  ++requestVersion
  clearInterval(timer)
  window.removeEventListener('seed-notify-read', refreshUnread)
})
const toMessages = () => push('/user/notify-message')

// 锁定屏幕
const lockStore = useLockStore()
const getIsLock = computed(() => lockStore.getLockInfo?.isLock ?? false)
const dialogVisible = ref<boolean>(false)
const lockScreen = () => {
  dialogVisible.value = true
}

const loginOut = async () => {
  try {
    await ElMessageBox.confirm(t('common.loginOutMessage'), t('common.reminder'), {
      confirmButtonText: t('common.ok'),
      cancelButtonText: t('common.cancel'),
      type: 'warning'
    })
  } catch {
    return
  }
  // 登出接口失败时本地登录态（含标签页）已清理，同样回到登录页
  await userStore.loginOut().catch(() => {})
  replace('/login?redirect=/index')
}
const toProfile = async () => {
  push('/user/profile')
}
</script>

<template>
  <ElDropdown class="header-action" :class="prefixCls" trigger="click">
    <div class="flex items-center">
      <ElBadge :value="unreadCount" :max="99" :hidden="unreadCount === 0">
      <ElAvatar :key="userStore.user.id + ':' + (avatar || '')" :src="avatar" alt="" class="!w-35px rounded-[50%]">
        {{ userName.trim().slice(0, 2) || '用户' }}
      </ElAvatar>
      </ElBadge>
      <span class="pl-[5px] text-14px text-[var(--top-header-text-color)] <lg:hidden">
        {{ userName }}
      </span>
    </div>
    <template #dropdown>
      <!-- 点击整项（含图标、空白）及键盘 Enter 均触发，与退出项一致 -->
      <ElDropdownMenu>
        <ElDropdownItem @click="toProfile">
          <Icon icon="ep:tools" />
          <div>{{ t('common.profile') }}</div>
        </ElDropdownItem>
        <ElDropdownItem @click="toMessages">
          <Icon icon="ep:message" />
          <div>消息中心{{ unreadCount ? ` (${unreadCount > 99 ? '99+' : unreadCount})` : '' }}</div>
        </ElDropdownItem>
        <ElDropdownItem divided @click="lockScreen">
          <Icon icon="ep:lock" />
          <div>{{ t('lock.lockScreen') }}</div>
        </ElDropdownItem>
        <ElDropdownItem divided @click="loginOut">
          <Icon icon="ep:switch-button" />
          <div>{{ t('common.loginOut') }}</div>
        </ElDropdownItem>
      </ElDropdownMenu>
    </template>
  </ElDropdown>

  <LockDialog v-if="dialogVisible" v-model="dialogVisible" />

  <teleport to="body">
    <transition name="fade-bottom" mode="out-in">
      <LockPage v-if="getIsLock" />
    </transition>
  </teleport>
</template>

<style scoped lang="scss">
.fade-bottom-enter-active,
.fade-bottom-leave-active {
  transition:
    opacity 0.25s,
    transform 0.3s;
}

.fade-bottom-enter-from {
  opacity: 0;
  transform: translateY(-10%);
}

.fade-bottom-leave-to {
  opacity: 0;
  transform: translateY(10%);
}
</style>
