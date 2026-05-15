export default defineNuxtRouteMiddleware(async (to, from) => {
  const publicRoutes = ['/login']
  
  if (publicRoutes.includes(to.path)) {
    const { isAuthenticated } = useAdminAuth()
    
    if (isAuthenticated.value) {
      return navigateTo('/')
    }
    return
  }
  
  const { isAuthenticated, logout } = useAdminAuth()
  const { checkTokenStatus } = useToken()
  
  if (!isAuthenticated.value) {
    return navigateTo('/login')
  }
  
  const status = checkTokenStatus.value
  if (!status.valid) {
    logout()
    return navigateTo('/login')
  }
  
  if (status.warning === 'expiring-soon') {
    const { startRefreshTimer } = useTokenRefresh()
    startRefreshTimer()
  }
})
