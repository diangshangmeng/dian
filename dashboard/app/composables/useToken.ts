interface TokenPayload {
  admin_id: number
  username: string
  role: string
  exp: number
}

export const useToken = () => {
  const tokenCookie = useCookie<string | null>('admin-token')
  
  const parseToken = (token: string): TokenPayload | null => {
    try {
      const base64Url = token.split('.')[1]
      const base64 = base64Url.replace(/-/g, '+').replace(/_/g, '/')
      const jsonPayload = decodeURIComponent(
        atob(base64)
          .split('')
          .map(c => '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2))
          .join('')
      )
      return JSON.parse(jsonPayload)
    } catch {
      return null
    }
  }
  
  const isTokenExpired = (token: string): boolean => {
    const payload = parseToken(token)
    if (!payload) return true
    
    const currentTime = Math.floor(Date.now() / 1000)
    return payload.exp < currentTime
  }
  
  const getTokenRemainingTime = (token: string): number => {
    const payload = parseToken(token)
    if (!payload) return 0
    
    const currentTime = Math.floor(Date.now() / 1000)
    return Math.max(0, payload.exp - currentTime)
  }
  
  const isTokenExpiringSoon = (token: string): boolean => {
    const remaining = getTokenRemainingTime(token)
    return remaining > 0 && remaining < 30 * 60
  }
  
  const checkTokenStatus = computed(() => {
    const token = tokenCookie.value
    if (!token) return { valid: false, reason: 'no-token' }
    
    if (isTokenExpired(token)) {
      return { valid: false, reason: 'expired' }
    }
    
    if (isTokenExpiringSoon(token)) {
      return { valid: true, warning: 'expiring-soon' }
    }
    
    return { valid: true }
  })
  
  return {
    parseToken,
    isTokenExpired,
    isTokenExpiringSoon,
    getTokenRemainingTime,
    checkTokenStatus
  }
}
