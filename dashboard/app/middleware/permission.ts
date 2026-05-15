export default defineNuxtRouteMiddleware((to, from) => {
  const { adminInfo } = useAdminAuth()
  
  if (!adminInfo.value) {
    return
  }
  
  const permissions: Record<string, string[]> = {
    '/admin': ['super', 'admin'],
    '/audit': ['super', 'admin', 'auditor'],
    '/users': ['super', 'admin'],
    '/orders': ['super', 'admin'],
    '/coupons': ['super', 'admin'],
    '/listings': ['super', 'admin'],
    '/settings': ['super', 'admin']
  }
  
  const routePath = to.path.split('/')[1] || ''
  const requiredRoles = permissions['/' + routePath]
  
  if (requiredRoles && !requiredRoles.includes(adminInfo.value.role)) {
    return navigateTo('/')
  }
})
