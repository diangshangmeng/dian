export const useTokenRefresh = () => {
  const { token, setToken, logout } = useAdminAuth()
  const { isTokenExpiringSoon, getTokenRemainingTime } = useToken()
  const refreshTimer = ref<NodeJS.Timeout | null>(null)
  
  const refreshToken = async (): Promise<string | null> => {
    try {
      const config = useRuntimeConfig()
      const baseURL = config.public.apiBase || 'http://localhost:8080'
      
      const response = await fetch(`${baseURL}/api/admin/refresh-token`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${token.value}`
        },
        body: JSON.stringify({ old_token: token.value })
      })
      
      const data = await response.json()
      
      if (data.code === 0) {
        setToken(data.data.token)
        return data.data.token
      }
      
      return null
    } catch {
      return null
    }
  }
  
  const startRefreshTimer = () => {
    if (refreshTimer.value) {
      clearInterval(refreshTimer.value)
    }
    
    refreshTimer.value = setInterval(async () => {
      const currentToken = token.value
      if (!currentToken) return
      
      if (isTokenExpiringSoon(currentToken)) {
        const remaining = getTokenRemainingTime(currentToken)
        
        if (remaining > 0 && remaining < 5 * 60) {
          const newToken = await refreshToken()
          if (!newToken) {
            logout()
          }
        }
        
        if (remaining === 0) {
          logout()
        }
      }
    }, 60 * 1000)
  }
  
  const stopRefreshTimer = () => {
    if (refreshTimer.value) {
      clearInterval(refreshTimer.value)
      refreshTimer.value = null
    }
  }
  
  onUnmounted(() => {
    stopRefreshTimer()
  })
  
  return {
    refreshToken,
    startRefreshTimer,
    stopRefreshTimer
  }
}
