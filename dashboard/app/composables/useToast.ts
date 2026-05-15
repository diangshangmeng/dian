export const useToast = () => {
  const toast = useToast()
  
  const showSuccessToast = (message: string) => {
    toast.add({
      title: '成功',
      description: message,
      color: 'green',
      icon: 'i-lucide-check-circle'
    })
  }
  
  const showErrorToast = (message: string) => {
    toast.add({
      title: '错误',
      description: message,
      color: 'red',
      icon: 'i-lucide-alert-circle'
    })
  }
  
  const showWarningToast = (message: string) => {
    toast.add({
      title: '警告',
      description: message,
      color: 'amber',
      icon: 'i-lucide-alert-triangle'
    })
  }
  
  const showInfoToast = (message: string) => {
    toast.add({
      title: '提示',
      description: message,
      color: 'blue',
      icon: 'i-lucide-info'
    })
  }
  
  return {
    showSuccessToast,
    showErrorToast,
    showWarningToast,
    showInfoToast
  }
}
