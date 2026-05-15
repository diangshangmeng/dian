import axios from 'axios'
import type { AxiosInstance, AxiosRequestConfig, AxiosResponse, AxiosError } from 'axios'
import { useAuthStore } from '~/stores/auth'

interface RequestOptions extends AxiosRequestConfig {
  loading?: boolean
}

interface ApiResponse<T = any> {
  code: number
  message: string
  data: T
}

class ApiError extends Error {
  code: number
  response?: any

  constructor(code: number, message: string, response?: any) {
    super(message)
    this.code = code
    this.response = response
    this.name = 'ApiError'
  }
}

class ApiRequest {
  private axiosInstance: AxiosInstance

  constructor() {
    this.axiosInstance = axios.create({
      timeout: 30000,
      headers: {
        'Content-Type': 'application/json'
      }
    })

    this.setupInterceptors()
  }

  private setupInterceptors() {
    // 请求拦截器 - 添加 Token
    this.axiosInstance.interceptors.request.use(
      (config) => {
        if (process.client) {
          const authStore = useAuthStore()
          const token = authStore.token
          if (token && config.headers) {
            config.headers.Authorization = `Bearer ${token}`
          }
        }
        return config
      },
      (error) => {
        return Promise.reject(error)
      }
    )

    // 响应拦截器 - 统一处理响应和错误
    this.axiosInstance.interceptors.response.use(
      (response: AxiosResponse<ApiResponse>) => {
        const { code, message, data } = response.data

        if (code !== 0) {
          if (code === 401) {
            const authStore = useAuthStore()
            authStore.logout()
            throw new ApiError(code, '登录已过期，请重新登录', response.data)
          }
          if (code === 403) {
            throw new ApiError(code, '没有权限访问此资源', response.data)
          }
          throw new ApiError(code, message || '请求失败', response.data)
        }

        return response.data
      },
      (error: AxiosError) => {
        if (axios.isAxiosError(error)) {
          // 网络错误
          if (!error.response) {
            if (!process.server && !window.navigator.onLine) {
              throw new ApiError(-1, '网络连接已断开，请检查网络设置')
            }
            if (error.code === 'ECONNABORTED') {
              throw new ApiError(-1, '请求超时，请稍后重试')
            }
            throw new ApiError(-1, '网络请求失败，请稍后重试')
          }

          // HTTP 错误
          const { status } = error.response
          switch (status) {
            case 401:
              const authStore = useAuthStore()
              authStore.logout()
              throw new ApiError(401, '登录已过期，请重新登录')
            case 403:
              throw new ApiError(403, '没有权限访问此资源')
            case 404:
              throw new ApiError(404, '请求的资源不存在')
            case 500:
              throw new ApiError(500, '服务器内部错误，请稍后重试')
            default:
              throw new ApiError(status, '请求失败，请稍后重试')
          }
        }

        throw new ApiError(-1, '请求失败，请稍后重试')
      }
    )
  }

  setConfig(config: { baseURL: string }) {
    this.axiosInstance.defaults.baseURL = config.baseURL
  }

  async request<T = any>(
    url: string,
    options: RequestOptions = {}
  ): Promise<ApiResponse<T>> {
    return await this.axiosInstance.request<ApiResponse<T>>({
      url,
      ...options
    })
  }

  async get<T = any>(url: string, params?: Record<string, any>, options?: RequestOptions) {
    return await this.axiosInstance.get<ApiResponse<T>>(url, {
      ...options,
      params
    })
  }

  async post<T = any>(url: string, data?: any, options?: RequestOptions) {
    return await this.axiosInstance.post<ApiResponse<T>>(url, data, options)
  }

  async put<T = any>(url: string, data?: any, options?: RequestOptions) {
    return await this.axiosInstance.put<ApiResponse<T>>(url, data, options)
  }

  async delete<T = any>(url: string, options?: RequestOptions) {
    return await this.axiosInstance.delete<ApiResponse<T>>(url, options)
  }
}

export const apiRequest = new ApiRequest()
export { ApiError }
