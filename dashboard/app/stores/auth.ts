import { defineStore } from 'pinia'

interface AdminInfo {
  admin_id: number
  username: string
  role: string
}

export const useAuthStore = defineStore('auth', () => {
  const tokenCookie = useCookie<string | null>('admin-token', {
    maxAge: 60 * 60 * 24 * 7,
    secure: process.client,
    sameSite: 'lax'
  })

  const adminInfoCookie = useCookie<AdminInfo | null>('admin-info', {
    maxAge: 60 * 60 * 24 * 7,
    secure: process.client,
    sameSite: 'lax'
  })

  const token = ref<string | null>(tokenCookie.value)
  const adminInfo = ref<AdminInfo | null>(adminInfoCookie.value)
  const isAuthenticated = computed(() => !!token.value)

  const setToken = (newToken: string) => {
    token.value = newToken
    tokenCookie.value = newToken
  }

  const setAdminInfo = (info: AdminInfo) => {
    adminInfo.value = info
    adminInfoCookie.value = info
  }

  const clearAuth = () => {
    token.value = null
    adminInfo.value = null
    tokenCookie.value = null
    adminInfoCookie.value = null
  }

  const logout = () => {
    clearAuth()
    navigateTo('/login')
  }

  return {
    token,
    adminInfo,
    isAuthenticated,
    setToken,
    setAdminInfo,
    clearAuth,
    logout
  }
})
