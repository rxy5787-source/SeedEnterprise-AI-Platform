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
          <div v-if="seedMode" class="seed-login-heading">
            <h2>{{ hrExperience ? 'HR 演示体验' : '企业员工登录' }}</h2>
            <p v-if="hrExperience">选择体验岗位，使用对应的本地演示账号登录。</p>
          </div>
          <LoginFormTitle v-else class="w-full" />
        </el-form-item>
      </el-col>
      <el-col v-if="loginData.tenantEnable === 'true' && !fixedEnterprise" :span="24" class="px-10px">
        <el-form-item prop="tenantName">
          <el-input
            v-model="loginData.loginForm.tenantName"
            :placeholder="t('login.tenantNamePlaceholder')"
            :prefix-icon="iconHouse"
            link
            type="primary"
          />
        </el-form-item>
      </el-col>
      <el-col v-if="hrExperience" :span="24" class="px-10px">
        <el-form-item class="demo-picker" prop="username" label="体验岗位">
          <el-select v-model="loginData.loginForm.username" class="w-full" :disabled="loginLoading" placeholder="选择体验岗位" @change="clearDemoPassword">
            <el-option v-for="item in demoAccounts" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
          <p v-if="loginData.loginForm.username">演示账号 {{ loginData.loginForm.username }}</p>
          <p>请输入项目 README 中的本机演示密码。</p>
        </el-form-item>
      </el-col>
      <el-col v-else :span="24" class="px-10px">
        <el-form-item prop="username" :label="seedMode ? '用户账号' : undefined">
          <el-input
            :model-value="loginData.loginForm.username"
            @update:model-value="updateEmployeeUsername"
            :placeholder="t('login.usernamePlaceholder')"
            autocomplete="username"
            :prefix-icon="iconAvatar"
          />
        </el-form-item>
      </el-col>
      <el-col :span="24" class="px-10px">
        <el-form-item prop="password" :label="seedMode ? '登录密码' : undefined">
          <el-input
            v-model="loginData.loginForm.password"
            :placeholder="t('login.passwordPlaceholder')"
            :autocomplete="hrExperience ? 'off' : 'current-password'"
            :prefix-icon="iconLock"
            show-password
            type="password"
            @keyup.enter.stop="getCode()"
          />
        </el-form-item>
      </el-col>
      <el-col v-if="passwordChangeRequired" :span="24" class="px-10px">
        <el-form-item label="首次登录新密码">
          <el-input v-model="newPassword" type="password" show-password autocomplete="new-password"
            placeholder="输入 8–16 位新密码" @keyup.enter.stop="getCode()" />
        </el-form-item>
      </el-col>
      <el-col v-if="!hrExperience" :span="24" class="px-10px">
        <el-form-item>
          <el-row justify="space-between" style="width: 100%">
            <el-col :span="6">
              <el-checkbox v-model="loginData.loginForm.rememberMe">
                {{ t('login.remember') }}
              </el-checkbox>
            </el-col>
            <el-col :offset="6" :span="12">
              <el-link
                class="float-right"
                type="primary"
                @click="setLoginState(LoginStateEnum.RESET_PASSWORD)"
              >
                {{ t('login.forgetPassword') }}
              </el-link>
            </el-col>
          </el-row>
        </el-form-item>
      </el-col>
      <el-col :span="24" class="px-10px">
        <el-form-item>
          <el-button :loading="loginLoading" class="w-full seed-submit" type="primary" @click="getCode()">
            {{ passwordChangeRequired ? '更换初始密码并登录' : (hrExperience ? '登录演示账号' : t('login.login')) }}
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
      <el-col v-if="!seedMode" :span="24" class="px-10px">
        <el-form-item>
          <el-row :gutter="5" justify="space-between" style="width: 100%">
            <el-col :span="8">
              <el-button class="w-full" @click="setLoginState(LoginStateEnum.MOBILE)">
                {{ t('login.btnMobile') }}
              </el-button>
            </el-col>
            <el-col :span="8">
              <el-button class="w-full" @click="handleQrcodeLogin">
                {{ t('login.btnQRCode') }}
              </el-button>
            </el-col>
          </el-row>
        </el-form-item>
      </el-col>
      <el-col v-if="hrDemoAvailable" :span="24" class="px-10px">
        <el-form-item>
          <el-button v-if="hrExperience" class="w-full" :disabled="loginLoading" @click="switchEntry(false)">返回员工登录</el-button>
          <div v-else class="w-full flex flex-wrap gap-2">
            <el-button :disabled="loginLoading" @click="switchEntry(true)">HR 体验入口</el-button>
          </div>
        </el-form-item>
      </el-col>
      <el-divider v-if="!seedMode" content-position="center">{{ t('login.otherLogin') }}</el-divider>
      <el-col v-if="!seedMode" :span="24" class="px-10px">
        <el-form-item>
          <div class="w-full flex justify-between">
            <Icon
              v-for="(item, key) in socialList"
              :key="key"
              :icon="item.icon"
              :size="30"
              class="anticon cursor-pointer"
              color="#999"
              @click="doSocialLogin(item.type)"
            />
          </div>
        </el-form-item>
      </el-col>
      <p class="text-center text-12px text-gray-500">企业业务工作台 · 请使用授权账号登录</p>
    </el-row>
  </el-form>
</template>
<script lang="ts" setup>
import { ElLoading } from 'element-plus'
import LoginFormTitle from './LoginFormTitle.vue'
import type { RouteLocationNormalizedLoaded } from 'vue-router'

import { useIcon } from '@/hooks/web/useIcon'

import * as authUtil from '@/utils/auth'
import { buildSocialRedirectUri } from '@/utils/social'
import * as LoginApi from '@/api/login'
import { useUserStoreWithOut } from '@/store/modules/user'
import {
  defaultEnterprise,
  hrDemoAvailable,
  hrDemoEnterprise,
  LoginStateEnum,
  resolveLoginRedirect,
  resolvePasswordTenant,
  seedProduct as seedMode,
  tenantResolutionError,
  useFormValid,
  useLoginState
} from './useLogin'

defineOptions({ name: 'LoginForm' })

const { t } = useI18n()
const message = useMessage()
const iconHouse = useIcon({ icon: 'ep:house' })
const iconAvatar = useIcon({ icon: 'ep:avatar' })
const iconLock = useIcon({ icon: 'ep:lock' })
const formLogin = ref()
const { validForm } = useFormValid(formLogin)
const { setLoginState, getLoginState } = useLoginState()
const { currentRoute, push, resolve } = useRouter()
const redirect = ref<string>('')
const loginLoading = ref(false)
const passwordChangeRequired = ref(false)
const newPassword = ref('')
const verify = ref()
const captchaType = ref('blockPuzzle') // blockPuzzle 滑块 clickWord 点击文字 pictureWord 文字验证码

const hrExperience = computed(() => hrDemoAvailable && currentRoute.value.query.entry === 'hr-demo')
const fixedEnterprise = computed(() => hrExperience.value ? hrDemoEnterprise : defaultEnterprise)
const demoAccounts = [
  { label: '只读演示', value: 'b0demo' },
  { label: '研发人员', value: 'b0qard' },
  { label: '生产人员', value: 'b0qaprod' },
  { label: '生产审核员', value: 'b0qaprodrev' },
  { label: '加工人员', value: 'b0qaprocess' },
  { label: '质检人员', value: 'b0qaquality' },
  { label: '质量审核员', value: 'b0qaqualityrev' },
  { label: '仓储人员', value: 'b0qawh' },
  { label: '仓库管理员', value: 'b0qawhmgr' },
  { label: '业务调度员', value: 'b0qadispatch' },
  { label: '知识管理员', value: 'hrknowledge' }
]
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
    tenantName: seedMode ? '' : (import.meta.env.VITE_APP_DEFAULT_LOGIN_TENANT || ''),
    username: seedMode ? '' : (import.meta.env.VITE_APP_DEFAULT_LOGIN_USERNAME || ''),
    password: seedMode ? '' : (import.meta.env.VITE_APP_DEFAULT_LOGIN_PASSWORD || ''),
    captchaVerification: '',
    rememberMe: true // 默认记录我。如果不需要，可手动修改
  }
})

function updateEmployeeUsername(value: string) {
  if (value.trim() !== loginData.loginForm.username.trim()) {
    loginData.loginForm.password = ''
  }
  loginData.loginForm.username = value
}

function clearDemoPassword() {
  loginData.loginForm.password = ''
}

function switchEntry(demo: boolean) {
  return push({
    path: '/login',
    query: { ...currentRoute.value.query, entry: demo ? 'hr-demo' : undefined }
  })
}

const socialList = [
  { icon: 'ant-design:wechat-filled', type: 30 },
  { icon: 'ant-design:dingtalk-circle-filled', type: 20 },
  { icon: 'ant-design:github-filled', type: 0 },
  { icon: 'ant-design:alipay-circle-filled', type: 0 }
]

// 登录进行中的同步锁：Enter 与点击、验证码 success 重复回调只触发一次登录；
// 不复用 loginLoading，避免社交登录失败未复位 loginLoading 时阻塞账号登录
let loginPending = false
// 获取验证码
const getCode = async () => {
  if (loginPending) {
    return
  }
  // 情况一，未开启：则直接登录
  if (!(await validForm())) return
  if (loginData.captchaEnable !== 'true') {
    await handleLogin({})
  } else {
    // 情况二，已开启：则展示验证码；只有完成验证码的情况，才进行登录
    // 弹出验证码
    verify.value.show()
  }
}
// 获取租户 ID
const getTenantId = async () => {
  if (loginData.tenantEnable === 'true') {
    const res = await LoginApi.getTenantIdByName(loginData.loginForm.tenantName.trim())
    if (!res || !/^\d+$/.test(String(res)) || Number(res) <= 0) {
      authUtil.removeTenantId()
      message.error('未找到该企业，请核对企业名称后重试')
      return false
    }
    authUtil.setTenantId(res)
  }
  return true
}
// 扫码登录与账号登录一样，先确定租户。
const handleQrcodeLogin = async () => {
  if (!(await getTenantId())) return
  setLoginState(LoginStateEnum.QR_CODE)
}
// 记住我
const getLoginFormCache = () => {
  const loginForm = authUtil.getLoginForm()
  if (loginForm) {
    loginData.loginForm = {
      ...loginData.loginForm,
      username: loginForm.username ? loginForm.username : loginData.loginForm.username,
      rememberMe: loginForm.rememberMe,
      tenantName: fixedEnterprise.value ? '' : (loginForm.tenantName || loginData.loginForm.tenantName)
    }
  }
}
// 根据域名，获得租户信息
const getTenantByWebsite = async () => {
  if (loginData.tenantEnable === 'true') {
    const website = location.host
    const res = await LoginApi.getTenantByWebsite(website)
    if (res && !loginPending && !seedMode) {
      loginData.loginForm.tenantName = res.name
      authUtil.setTenantId(res.id)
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
    const data = await validForm()
    if (!data) {
      return
    }
    const demo = hrExperience.value
    const enterprise = fixedEnterprise.value
    const loginDataLoginForm = { ...loginData.loginForm, username: loginData.loginForm.username.trim() }
    if (demo && !demoAccounts.some(({ value }) => value === loginDataLoginForm.username)) {
      message.error('请选择体验岗位')
      return
    }
    const tenant = await resolvePasswordTenant(
      loginData.tenantEnable === 'true',
      enterprise || loginDataLoginForm.tenantName
    )
    if (tenant === null) {
      message.error(tenantResolutionError(enterprise))
      return
    }
    if (loginData.captchaEnable === 'true' && !params.captchaVerification) {
      message.error('请完成验证码后重试')
      return
    }
    if (passwordChangeRequired.value && (newPassword.value.length < 8 || newPassword.value.length > 16)) {
      message.error('新密码长度须为 8–16 位')
      return
    }
    const res = await LoginApi.login({
      username: loginDataLoginForm.username,
      password: loginDataLoginForm.password,
      captchaVerification: params.captchaVerification,
      newPassword: passwordChangeRequired.value ? newPassword.value : undefined
    }, tenant)
    if (demo !== hrExperience.value) return
    if (res && 'passwordChangeRequired' in res && res.passwordChangeRequired) {
      passwordChangeRequired.value = true
      return
    }
    if (!authUtil.hasSessionTokens(res)) {
      message.error('登录服务未返回有效会话，请重试')
      return
    }
    loading.value = ElLoading.service({
      lock: true,
      text: '正在加载系统中...',
      background: 'rgba(0, 0, 0, 0.7)'
    })
    if (!demo) {
      if (loginDataLoginForm.rememberMe) {
        authUtil.setLoginForm(loginDataLoginForm)
      } else {
        authUtil.removeLoginForm()
      }
    }
    useUserStoreWithOut().startSession(res, tenant)
    await push(resolveLoginRedirect(redirect.value))
  } catch {
    // Validation and the shared request interceptor provide the error message.
  } finally {
    loginPending = false
    loginLoading.value = false
    // 校验失败、接口无返回或异常时，尚未创建 loading 实例
    loading.value?.close()
    loading.value = undefined
  }
}

// 社交登录
const doSocialLogin = async (type: number) => {
  if (type === 0) {
    message.error('此方式未配置')
  } else {
    loginLoading.value = true
    if (loginData.tenantEnable === 'true') {
      // 尝试先通过 tenantName 获取租户
      await getTenantId()
      // 如果获取不到，则需要弹出提示，进行处理
      if (!authUtil.getTenantId()) {
        try {
          const data = await message.prompt('请输入租户名称', t('common.reminder'))
          if (data?.action !== 'confirm') throw 'cancel'
          const res = await LoginApi.getTenantIdByName(data.value)
          if (!res) {
            message.error('未找到该企业，请核对企业名称后重试')
            return
          }
          authUtil.setTenantId(res)
        } catch (error) {
          if (error === 'cancel') return
        } finally {
          loginLoading.value = false
        }
      }
    }
    // 计算 redirectUri
    // 注意: type、redirect 需要先 encode 一次，否则钉钉回调会丢失。
    // 配合 social-login.vue#getUrlValue() 使用
    const redirectUri = buildSocialRedirectUri(resolve('/social-login').href, {
      type,
      redirect: redirect.value || '/'
    })

    // 进行跳转
    window.location.href = await LoginApi.socialAuthRedirect(type, encodeURIComponent(redirectUri))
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
watch(() => loginData.loginForm.username, () => {
  passwordChangeRequired.value = false
  newPassword.value = ''
})
watch(hrExperience, (demo) => {
  loginData.loginForm.username = ''
  loginData.loginForm.password = ''
  loginData.loginForm.captchaVerification = ''
  formLogin.value?.clearValidate()
  if (!demo) getLoginFormCache()
})
onMounted(() => {
  if (!hrExperience.value) getLoginFormCache()
  if (!seedMode) void getTenantByWebsite()
})
</script>

<style lang="scss" scoped>
.seed-login-heading { width: 100%; }
.seed-login-heading span { font-size: 11px; letter-spacing: .1em; color: var(--login-muted); }
.seed-login-heading h2 { margin: 8px 0; font-size: 30px; line-height: 1.3; font-weight: 700; }
.seed-login-heading p { margin: 0; color: var(--login-muted); font-size: 14px; }
.demo-picker { padding: 12px; border: 1px dashed var(--login-line); border-radius: 10px; }
.demo-picker p { margin: 6px 0 0; line-height: 1.5; }
.seed-submit { --el-button-bg-color: #216044; --el-button-hover-bg-color: #2c7453; --el-button-active-bg-color: #184b35; }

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
