<template>
  <el-form
    v-show="getShow"
    ref="formLogin"
    :model="loginData.loginForm"
    :rules="LoginRules"
    class="login-form"
    label-position="top"
    label-width="120px"
    size="large"
  >
    <el-row class="mx-[-10px]">
      <el-col :span="24" class="px-10px">
        <el-form-item>
          <LoginFormTitle class="w-full" />
        </el-form-item>
      </el-col>
      <el-col v-if="loginData.tenantEnable === 'true'" :span="24" class="px-10px">
        <el-form-item prop="tenantName">
          <el-input v-model="loginData.loginForm.tenantName"
            :placeholder="t('login.tenantNamePlaceholder')" :prefix-icon="iconHouse" />
        </el-form-item>
      </el-col>
      <el-col :span="24" class="px-10px">
        <el-form-item prop="username">
          <el-input
            :model-value="loginData.loginForm.username"
            @update:model-value="updateUsername"
            :placeholder="t('login.usernamePlaceholder')"
            autocomplete="username"
            :prefix-icon="iconAvatar"
          />
        </el-form-item>
      </el-col>
      <el-col :span="24" class="px-10px">
        <el-form-item prop="password">
          <el-input
            v-model="loginData.loginForm.password"
            :placeholder="t('login.passwordPlaceholder')"
            autocomplete="current-password"
            :prefix-icon="iconLock"
            show-password
            type="password"
            @keyup.enter.stop="getCode()"
          />
        </el-form-item>
      </el-col>
      <el-col :span="24" class="px-10px">
        <el-form-item><el-checkbox v-model="loginData.loginForm.rememberMe">{{ t('login.remember') }}</el-checkbox></el-form-item>
      </el-col>
      <el-col :span="24" class="px-10px">
        <el-form-item>
          <el-button :loading="loginLoading" class="w-full" type="primary" @click="getCode()">
            {{ t('login.login') }}
          </el-button>
        </el-form-item>
      </el-col>
      <Verify
        v-if="loginData.captchaEnable === 'true'"
        ref="verify"
        :captchaType="captchaType"
        :imgSize="{ width: '400px', height: '200px' }"
        mode="pop"
        @success="handleLogin"
      />
    </el-row>
  </el-form>
</template>
<script lang="ts" setup>
import { ElLoading, ElMessage } from 'element-plus'
import LoginFormTitle from './LoginFormTitle.vue'
import type { RouteLocationNormalizedLoaded } from 'vue-router'

import { useIcon } from '@/hooks/web/useIcon'

import * as authUtil from '@/utils/auth'
import * as LoginApi from '@/api/login'
import { LoginStateEnum, resolveLoginRedirect, useFormValid, useLoginState } from './useLogin'

defineOptions({ name: 'LoginForm' })

const { t } = useI18n()
const iconHouse = useIcon({ icon: 'ep:house' })
const iconAvatar = useIcon({ icon: 'ep:avatar' })
const iconLock = useIcon({ icon: 'ep:lock' })
const formLogin = ref()
const { validForm } = useFormValid(formLogin)
const { getLoginState } = useLoginState()
const { currentRoute, push } = useRouter()
const redirect = ref<string>('')
const loginLoading = ref(false)
const verify = ref()
const configuredTenantName = import.meta.env.VITE_APP_DEFAULT_LOGIN_TENANT?.trim() || ''
const captchaType = ref('blockPuzzle') // blockPuzzle 滑块 clickWord 点击文字 pictureWord 文字验证码

const getShow = computed(() => unref(getLoginState) === LoginStateEnum.LOGIN)

const LoginRules = {
  tenantName: [required],
  username: [required],
  password: [required]
}
const loginData = reactive({
  isShowPassword: false,
  captchaEnable: import.meta.env.VITE_APP_CAPTCHA_ENABLE,
  tenantEnable: import.meta.env.VITE_APP_TENANT_ENABLE,
  loginForm: {
    tenantName: configuredTenantName,
    username: import.meta.env.VITE_APP_DEFAULT_LOGIN_USERNAME || '',
    password: '',
    captchaVerification: '',
    rememberMe: true // 默认记录我。如果不需要，可手动修改
  }
})


function updateUsername(value: string) {
  if (value.trim() !== loginData.loginForm.username.trim()) {
    loginData.loginForm.password = ''
  }
  loginData.loginForm.username = value
}

// 登录进行中的同步锁：Enter 与点击、验证码 success 重复回调只触发一次登录；
// 不复用 loginLoading，避免社交登录失败未复位 loginLoading 时阻塞账号登录
let loginPending = false
// 获取验证码
const getCode = async () => {
  if (loginPending) {
    return
  }
  // 情况一，未开启：则直接登录
  if (loginData.captchaEnable === 'false') {
    await handleLogin({})
  } else {
    // 情况二，已开启：则展示验证码；只有完成验证码的情况，才进行登录
    // 弹出验证码
    if (!verify.value) {
      ElMessage.error('验证码组件未就绪，请刷新页面后重试')
      return
    }
    verify.value.show()
  }
}
// 获取租户 ID
const getTenantId = async (name: string) => {
  if (loginData.tenantEnable === 'true') {
    const id = await LoginApi.getTenantIdByName(name)
    if (id == null) throw new Error('未找到该企业，请核对租户名称')
    return id
  }
}
// 记住我
const getLoginFormCache = () => {
  const loginForm = authUtil.getLoginForm()
  if (loginForm) {
    loginData.loginForm = {
      ...loginData.loginForm,
      username: loginForm.username ? loginForm.username : loginData.loginForm.username,
      rememberMe: loginForm.rememberMe,
      tenantName: configuredTenantName || loginForm.tenantName || ''
    }
  }
}
const loading = ref() // ElLoading.service 返回的实例
// 登录
const handleLogin = async (params: any) => {
  if (loginPending) {
    return
  }
  loginPending = true
  loginLoading.value = true
  try {
    const data = await validForm().catch(() => false)
    if (!data) {
      return
    }
    const loginDataLoginForm = { ...loginData.loginForm }
    const tenantId = await getTenantId(loginDataLoginForm.tenantName.trim())
    loginDataLoginForm.captchaVerification = params.captchaVerification
    const res = await LoginApi.login(loginDataLoginForm, tenantId)
    if (!res) {
      ElMessage.error('登录未返回有效凭证，请检查服务状态')
      return
    }
    loading.value = ElLoading.service({
      lock: true,
      text: '正在加载系统中...',
      background: 'rgba(0, 0, 0, 0.7)'
    })
    if (loginDataLoginForm.rememberMe) {
      authUtil.setLoginForm(loginDataLoginForm)
    } else {
      authUtil.removeLoginForm()
    }
    if (tenantId !== undefined) authUtil.setTenantId(tenantId)
    authUtil.setToken(res)
    if (!redirect.value) {
      redirect.value = '/'
    }
    // 判断是否为SSO登录
    if (redirect.value.indexOf('sso') !== -1) {
      window.location.href = window.location.href.replace('/login?redirect=', '')
    } else {
      // 整串交给路由解析，原样保留 query、hash（{ path } 形式会丢弃 query 并重复编码 hash）；只接受站内绝对路径
      await push(resolveLoginRedirect(redirect.value))
    }
  } catch (error) {
    ElMessage.error(error instanceof Error ? error.message : '登录失败，请检查账号、密码及服务连接')
  } finally {
    loginPending = false
    loginLoading.value = false
    // 校验失败、接口无返回或异常时，尚未创建 loading 实例
    loading.value?.close()
    loading.value = undefined
  }
}

// 取消记住我时，立即清除已缓存的登录信息
watch(
  () => loginData.loginForm.rememberMe,
  (rememberMe) => {
    if (!rememberMe) {
      authUtil.removeLoginForm()
    }
  }
)
watch(
  () => currentRoute.value,
  (route: RouteLocationNormalizedLoaded) => {
    redirect.value = route?.query?.redirect as string
  },
  {
    immediate: true
  }
)
onMounted(() => {
  getLoginFormCache()
})
</script>

<style lang="scss" scoped>
:deep(.anticon) {
  &:hover {
    color: var(--el-color-primary) !important;
  }
}

.login-code {
  float: right;
  width: 100%;
  height: 38px;

  img {
    width: 100%;
    height: auto;
    max-width: 100px;
    vertical-align: middle;
    cursor: pointer;
  }
}
</style>
