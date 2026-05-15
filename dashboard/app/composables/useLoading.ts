export const useLoading = () => {
  const loadingCount = ref(0)
  
  const isLoading = computed(() => loadingCount.value > 0)
  
  const startLoading = () => {
    loadingCount.value++
  }
  
  const stopLoading = () => {
    if (loadingCount.value > 0) {
      loadingCount.value--
    }
  }
  
  const resetLoading = () => {
    loadingCount.value = 0
  }
  
  return {
    isLoading,
    startLoading,
    stopLoading,
    resetLoading
  }
}
