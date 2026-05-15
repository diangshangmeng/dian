import { apiRequest } from '~/utils/request'

export default defineNuxtPlugin((nuxtApp) => {
  const config = useRuntimeConfig()
  
  apiRequest.setConfig({
    baseURL: config.public.apiBase || 'http://localhost:8080'
  })
  
  return {
    provide: {
      api: apiRequest
    }
  }
})
