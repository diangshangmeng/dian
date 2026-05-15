import type { ApiError } from '~/utils/request'

interface ErrorConfig {
  showToast?: boolean
  showModal?: boolean
  onUnauthorized?: () => void
  onForbidden?: () => void
}

const errorMap: Record<number, string> = {
  0: '操作成功',
  400: '参数错误',
  401: '登录已过期，请重新登录',
  403: '没有权限访问此资源',
  404: '请求的资源不存在',
  500: '服务器内部错误，请稍后重试',
  1001: '用户已存在',
  1002: '用户不存在',
  1003: '密码错误',
  1004: '用户已被禁用',
  1005: '用户未通过认证',
  2001: '代金券已存在',
  2002: '代金券不存在',
  2003: '代金券状态错误',
  3001: '挂单不存在',
  3002: '挂单状态错误',
  3003: '不能购买自己的挂单',
  3004: '不是同一城市',
  4001: '订单不存在',
  4002: '订单状态不允许操作',
  4003: '无权限操作此订单',
  5001: '用户名或密码错误',
  [-1]: '网络连接失败，请检查网络设置'
}

const getMessage = (code: number, customMessage?: string): string => {
  if (customMessage) return customMessage
  return errorMap[code] || `未知错误 (${code})`
}

const handle = (error: any, config: ErrorConfig = {}): string => {
  const {
    showToast = true,
    showModal = false,
    onUnauthorized,
    onForbidden
  } = config
  
  let code: number
  let message: string
  
  if (error instanceof ApiError) {
    code = error.code
    message = getMessage(code, error.message)
  } else if (error.response?.data) {
    code = error.response.data.code || error.response.status
    message = error.response.data.message || getMessage(code)
  } else {
    code = -1
    message = getMessage(-1)
  }
  
  if (code === 401 && onUnauthorized) {
    onUnauthorized()
  } else if (code === 403 && onForbidden) {
    onForbidden()
  }
  
  if (showToast && import.meta.client) {
    const toast = useToast()
    toast.add({
      title: '错误',
      description: message,
      color: 'red',
      icon: 'i-lucide-alert-circle'
    })
  }
  
  return message
}

const getFriendlyError = (code: number): string => {
  const userFriendlyMessages: Record<number, string> = {
    400: '请检查输入的信息是否正确',
    401: '登录状态已过期，请重新登录',
    403: '您没有权限执行此操作',
    404: '请求的内容不存在',
    500: '服务器开小差了，请稍后重试',
    1002: '该用户不存在',
    1004: '该账号已被禁用，请联系管理员',
    1005: '该用户尚未通过认证',
    4002: '当前订单状态不允许此操作'
  }
  
  return userFriendlyMessages[code] || getMessage(code)
}

export const useErrorHandler = () => {
  return {
    handleError: (error: any, config?: ErrorConfig) => {
      return handle(error, config)
    },
    getErrorMessage: (code: number, customMessage?: string) => {
      return getMessage(code, customMessage)
    },
    getFriendlyError: (code: number) => {
      return getFriendlyError(code)
    }
  }
}
