import { apiRequest } from '~/utils/request'
import { useAuthStore } from '~/stores/auth'

interface AdminInfo {
  admin_id: number
  username: string
  role: string
}

export const useAdminAuth = () => {
  const authStore = useAuthStore()

  const login = async (username: string, password: string): Promise<boolean> => {
    try {
      const response = await apiRequest.post('/api/admin/login', { username, password })

      if (response.code === 0) {
        authStore.setToken(response.data.token)

        const payload = JSON.parse(atob(response.data.token.split('.')[1]))
        authStore.setAdminInfo({
          admin_id: payload.admin_id,
          username: payload.username,
          role: payload.role
        })

        return true
      }

      return false
    } catch {
      return false
    }
  }

  return {
    token: authStore.token,
    adminInfo: authStore.adminInfo,
    isAuthenticated: authStore.isAuthenticated,
    login,
    logout: authStore.logout,
    setToken: authStore.setToken,
    setAdminInfo: authStore.setAdminInfo,
    clearAuth: authStore.clearAuth
  }
}
