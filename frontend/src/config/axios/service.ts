import axios, { AxiosError, AxiosInstance, AxiosResponse, InternalAxiosRequestConfig } from 'axios'

import { ElMessage, ElMessageBox, ElNotification } from 'element-plus'
import qs from 'qs'
import { config } from '@/config/axios/config'
import {
  getAccessToken,
  getRefreshToken,
  getTenantId,
  getVisitTenantId,
  hasSessionTokens,
  setToken
} from '@/utils/auth'
import errorCode from './errorCode'
import { isCanceledByRequestCancellation, throwIfRequestCanceled } from './requestCancellation'

import router from '@/router'
import { getSessionEpoch, isCurrentSession, useUserStoreWithOut } from '@/store/modules/user'
import { ApiEncrypt } from '@/utils/encrypt'

const tenantEnable = import.meta.env.VITE_APP_TENANT_ENABLE
const { result_code, base_url, request_timeout } = config

// 需要忽略的提示。忽略后，自动 Promise.reject('error')
const ignoreMsgs = [
  '无效的刷新令牌', // 刷新令牌被删除时，不用提示
  '刷新令牌已过期' // 使用刷新令牌，刷新获取新的访问令牌时，结果因为过期失败，此时需要忽略。否则，会导致继续 401，无法跳转到登出界面
]
// 是否显示重新登录
export const isRelogin = { show: false }
/**
 * 请求选项 silent 为 true 时，业务错误、500、网络与 HTTP 错误不弹出提示，改以要提示的文字拒绝（SilentRequestError），由调用方自行提示；
 * 默认 false。401 刷新令牌与登出、忽略的提示、901、空响应与解密失败、请求取消的处理不变（仍由这里提示或原样拒绝）
 */
const isSilent = (config?: object) => (config as Recordable | undefined)?.silent === true

/** 请求选项 silent 为 true 时、交给调用方提示的错误；message 为本应提示的文字 */
export class SilentRequestError extends Error {
  constructor(message: string) {
    super(message)
    this.name = 'SilentRequestError'
  }
}
type SessionRequest = InternalAxiosRequestConfig & { authEpoch?: number; authRetried?: boolean }
let refreshTask: { epoch: number; refresh: string; promise: Promise<void> } | undefined
function isStaleRequest(config?: SessionRequest) {
  return config?.authEpoch !== undefined && !isCurrentSession(config.authEpoch)
}
const publicAuthPaths = new Set(['/system/auth/login', '/system/auth/register', '/system/auth/refresh-token'])

function isPublicAuth(config: InternalAxiosRequestConfig) {
  return config.headers.get('isToken') === false || publicAuthPaths.has(config.url?.split('?')[0] || '')
}

// 创建axios实例
const service: AxiosInstance = axios.create({
  baseURL: base_url, // api 的 base_url
  timeout: request_timeout, // 请求超时时间
  withCredentials: false, // 禁用 Cookie 等信息
  // 自定义参数序列化函数
  paramsSerializer: (params) => {
    return qs.stringify(params, { allowDots: true })
  }
})

// request拦截器
service.interceptors.request.use(
  (config: InternalAxiosRequestConfig) => {
    // 是否需要设置访问租户；该配置仅供前端请求拦截器使用，Axios 不会发送值为 false 的请求头
    const isVisitTenant = config.headers.get('isVisitTenant') !== false
    if (isVisitTenant) {
      config.headers.delete('isVisitTenant')
    } else {
      // 保留 false，刷新令牌后重新发起的请求复用同一个 config，仍不设置访问租户
      config.headers.delete('visit-tenant-id')
    }
    const sessionConfig = config as SessionRequest
    const authRequired = !isPublicAuth(config)
    if (authRequired) {
      sessionConfig.authEpoch ??= getSessionEpoch()
      if (!isCurrentSession(sessionConfig.authEpoch)) throw new axios.CanceledError()
      const access = getAccessToken()
      if (access) config.headers.set('Authorization', 'Bearer ' + access)
    } else {
      config.headers.delete('Authorization')
      config.headers.delete('visit-tenant-id')
    }
    if (tenantEnable === 'true') {
      if (!config.headers.has('tenant-id')) {
        const tenant = getTenantId()
        if (tenant) config.headers.set('tenant-id', tenant)
      }
      const visitTenant = authRequired ? getVisitTenantId() : undefined
      if (config.headers.Authorization && visitTenant && isVisitTenant) {
        config.headers.set('visit-tenant-id', visitTenant)
      }
    }
    const method = config.method?.toUpperCase()
    // 防止 GET 请求缓存
    if (method === 'GET') {
      config.headers['Cache-Control'] = 'no-cache'
      config.headers['Pragma'] = 'no-cache'
    }
    // 自定义参数序列化函数
    else if (method === 'POST') {
      const contentType = config.headers['Content-Type'] || config.headers['content-type']
      if (contentType === 'application/x-www-form-urlencoded') {
        if (config.data && typeof config.data !== 'string') {
          config.data = qs.stringify(config.data)
        }
      }
    }
    // 是否 API 加密
    if ((config!.headers || {}).isEncrypt && !(config!.headers || {}).isEncrypted) {
      try {
        // 加密请求数据
        if (config.data) {
          config.data = ApiEncrypt.encryptRequest(config.data)
          // 设置加密标识头
          config.headers[ApiEncrypt.getEncryptHeader()] = 'true'
        }
      } catch (error) {
        console.error('请求数据加密失败:', error)
        throw error
      }
    }
    return config
  },
  (error: AxiosError) => {
    // Do something with request error
    console.log(error) // for debug
    return Promise.reject(error)
  }
)

// response 拦截器
service.interceptors.response.use(
  async (response: AxiosResponse<any>) => {
    let { data } = response
    const config = response.config
    if (isStaleRequest(config)) throw new axios.CanceledError()
    const { t } = useI18n()
    // 本处理函数主动抛出的错误不会进入下方的错误拦截器：与其一样提示后再抛出，被取消的请求不提示
    const withMessage = (error: Error) => {
      // 取消优先：等待（如解析错误 blob）期间请求已被取消时不提示，不当作普通错误。
      // request 封装登记的取消改抛取消错误（沿用 throwIfRequestCanceled）；
      // 调用方自管的 signal / cancelToken 已取消时原样抛出、不提示
      throwIfRequestCanceled(config)
      if (config.signal?.aborted || config.cancelToken?.reason) {
        return error
      }
      if (!axios.isCancel(error)) {
        ElMessage.error(error.message || t('sys.api.errorMessage'))
      }
      return error
    }
    throwIfRequestCanceled(config)
    if (!data) {
      // 返回“[HTTP]请求没有返回值”;
      throw withMessage(new Error())
    }

    // 检查是否需要解密响应数据
    const encryptHeader = ApiEncrypt.getEncryptHeader()
    const isEncryptResponse =
      response.headers[encryptHeader] === 'true' ||
      response.headers[encryptHeader.toLowerCase()] === 'true'
    if (isEncryptResponse && typeof data === 'string') {
      try {
        // 解密响应数据
        data = ApiEncrypt.decryptResponse(data)
      } catch (error) {
        console.error('响应数据解密失败:', error)
        throw withMessage(new Error('响应数据解密失败: ' + (error as Error).message))
      }
    }

    // 未设置状态码则默认成功状态
    // 二进制数据则直接返回，例如说 Excel 导出。按请求配置的 responseType 判断，
    // 不依赖 XHR 对象；配置未设置时回退读取 XHR 的 responseType
    const responseType = config.responseType || response.request?.responseType
    if (responseType === 'blob' || responseType === 'arraybuffer') {
      // 注意：如果导出的响应为 json，说明可能失败了，不直接返回进行下载
      if (response.data.type !== 'application/json') {
        return response.data
      }
      try {
        data = await new Response(response.data).json()
      } catch (error) {
        throw withMessage(error as Error)
      }
      if (isStaleRequest(config)) throw new axios.CanceledError()
      throwIfRequestCanceled(config)
    }
    const code = data.code ?? result_code
    // 获取错误信息
    const msg = data.msg || errorCode[code] || errorCode['default']
    if (ignoreMsgs.indexOf(msg) !== -1) {
      // 如果是忽略的错误码，直接返回 msg 异常
      return Promise.reject(msg)
    } else if (code === 401) {
      if (isPublicAuth(config)) throw withMessage(new Error(msg))
      const current = config as SessionRequest
      const epoch = current.authEpoch ?? getSessionEpoch()
      if (!isCurrentSession(epoch)) throw new axios.CanceledError()
      const refresh = getRefreshToken()
      if (!refresh || current.authRetried) return handleAuthorized(epoch)
      current.authRetried = true
      // A concurrent request may already have refreshed the old token.
      if (config.headers.get('Authorization') === 'Bearer ' + getAccessToken()) {
        try {
          await refreshSession(epoch, refresh)
        } catch {
          if (!isCurrentSession(epoch)) throw new axios.CanceledError()
          return handleAuthorized(epoch)
        }
      }
      if (!isCurrentSession(epoch)) throw new axios.CanceledError()
      throwIfRequestCanceled(config)
      if (config.headers.get('isEncrypt')) config.headers.set('isEncrypted', true)
      return service(current)
    } else if (code === 500) {
      if (isSilent(config)) {
        return Promise.reject(new SilentRequestError(t('sys.api.errMsg500')))
      }
      ElMessage.error(t('sys.api.errMsg500'))
      return Promise.reject(new Error(msg))
    } else if (code === 901) {
      ElMessage.error({
        offset: 300,
        dangerouslyUseHTMLString: true,
        message:
          '<div>' +
          t('sys.api.errMsg901') +
          '</div>' +
          '<div> &nbsp; </div>' +
          '<div>参考 https://doc.iocoder.cn/ 教程</div>' +
          '<div> &nbsp; </div>' +
          '<div>5 分钟搭建本地环境</div>'
      })
      return Promise.reject(new Error(msg))
    } else if (code !== 0 && code !== 200) {
      if (msg === '无效的刷新令牌') {
        // hard coding：忽略这个提示，直接登出
        console.log(msg)
        return handleAuthorized()
      } else if (isSilent(config)) {
        return Promise.reject(new SilentRequestError(msg))
      } else {
        ElNotification.error({ title: msg })
      }
      return Promise.reject('error')
    } else {
      return data
    }
  },
  (error: AxiosError) => {
    // request.cancelRequest / cancelAllRequest 主动取消的请求（含刷新令牌后的回放）不提示，原样拒绝；调用方自管 signal 的取消仍按原逻辑提示
    // 请求选项 silentCancel 为 true 时，调用方自管 signal 的取消同样不提示（默认 false）
    if (
      isStaleRequest(error.config) ||
      isCanceledByRequestCancellation(error) ||
      (axios.isCancel(error) && (error.config as Recordable | undefined)?.silentCancel === true)
    ) {
      return Promise.reject(isStaleRequest(error.config) ? new axios.CanceledError() : error)
    }
    console.log('err' + error) // for debug
    let { message } = error
    const { t } = useI18n()
    if (message === 'Network Error') {
      message = t('sys.api.errorMessage')
    } else if (message.includes('timeout')) {
      message = t('sys.api.apiTimeoutMessage')
    } else if (message.includes('Request failed with status code')) {
      message = t('sys.api.apiRequestFailed') + message.substr(message.length - 3)
    }
    if (isSilent(error.config)) {
      // 取消仍原样拒绝，调用方可按 axios.isCancel 识别
      return Promise.reject(axios.isCancel(error) ? error : new SilentRequestError(message))
    }
    ElMessage.error(message)
    return Promise.reject(error)
  }
)

function refreshSession(epoch: number, refresh: string) {
  if (refreshTask?.epoch === epoch && refreshTask.refresh === refresh) return refreshTask.promise
  const promise = axios.post(base_url + '/system/auth/refresh-token', undefined, {
    params: { refreshToken: refresh },
    headers: { 'tenant-id': getTenantId() },
    timeout: request_timeout
  }).then(({ data }) => {
    if (!isCurrentSession(epoch) || getRefreshToken() !== refresh) throw new axios.CanceledError()
    if (data?.code !== 0 || !hasSessionTokens(data.data)) throw new Error(data?.msg || '无法刷新登录会话')
    setToken(data.data)
  }).finally(() => {
    if (refreshTask?.promise === promise) refreshTask = undefined
  })
  refreshTask = { epoch, refresh, promise }
  return promise
}
// 登录类页面（账号登录、第三方登录回调）：未认证时不弹出重新登录提示
const loginPagePaths = ['/login', '/social-login']

const handleAuthorized = (epoch = getSessionEpoch()) => {
  const { t } = useI18n()
  // 按当前路由判断是否在登录页，不按地址包含 login 判断，避免 /system/login-log 等业务页被误判而不提示
  if (!isRelogin.show && !loginPagePaths.includes(router.currentRoute.value.path)) {
    isRelogin.show = true
    ElMessageBox.confirm(t('sys.api.timeoutMessage'), t('common.confirmTitle'), {
      showCancelButton: false,
      closeOnClickModal: false,
      showClose: false,
      closeOnPressEscape: false,
      confirmButtonText: t('login.relogin'),
      type: 'warning'
    }).then(() => {
      if (isCurrentSession(epoch)) useUserStoreWithOut().clearSession()
      else {
        isRelogin.show = false
        return
      }
      isRelogin.show = false
      // 干掉token后再走一次路由让它过router.beforeEach的校验
      window.location.href = window.location.href
    })
  }
  return Promise.reject(t('sys.api.timeoutMessage'))
}
export { service }
