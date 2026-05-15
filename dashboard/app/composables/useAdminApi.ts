import { apiRequest, type ApiError } from '~/utils/request'

export const useAdminApi = () => {
  const { handleError } = useErrorHandler()

  const authenticatedRequest = async <T>(
    method: 'GET' | 'POST' | 'PUT' | 'DELETE',
    url: string,
    data?: any,
    options?: any
  ): Promise<T> => {
    try {
      let response
      switch (method) {
        case 'GET':
          response = await apiRequest.get<T>(url, data, options)
          break
        case 'POST':
          response = await apiRequest.post<T>(url, data, options)
          break
        case 'PUT':
          response = await apiRequest.put<T>(url, data, options)
          break
        case 'DELETE':
          response = await apiRequest.delete<T>(url, options)
          break
      }
      return response.data
    } catch (error) {
      if (error instanceof ApiError) {
        handleError(error)
      }
      throw error
    }
  }

  const getPendingUsers = () => {
    return authenticatedRequest('GET', '/api/admin/user/pending')
  }

  const getAllUsers = (params?: {
    page?: number
    page_size?: number
    phone?: string
    status?: number
    auth_status?: number
  }) => {
    return authenticatedRequest('GET', '/api/admin/user/list', params)
  }

  const auditUser = (userId: number, pass: boolean, remark?: string) => {
    const body: any = {
      user_id: userId,
      pass
    }
    
    if (remark !== undefined && remark !== null && remark !== '') {
      body.remark = remark
    }
    
    return authenticatedRequest('POST', '/api/admin/user/audit', body)
  }

  const setUserStatus = (userId: number, status: number) => {
    return authenticatedRequest('POST', '/api/admin/user/setStatus', {
      user_id: userId,
      status
    })
  }

  const resetUserPassword = (userId: number) => {
    return authenticatedRequest('POST', '/api/admin/user/reset-pwd', {
      user_id: userId
    })
  }

  const getAllOrders = (params?: {
    page?: number
    page_size?: number
    status?: number
  }) => {
    return authenticatedRequest('GET', '/api/admin/order/list', params)
  }

  const cancelOrder = (orderNo: string) => {
    return authenticatedRequest('POST', '/api/admin/order/cancel', {
      order_no: orderNo
    })
  }

  const getCouponList = (params?: {
    page?: number
    page_size?: number
    code?: string
    status?: number
  }) => {
    return authenticatedRequest('GET', '/api/admin/coupon/list', params)
  }

  const getCouponDetail = (id: number) => {
    return authenticatedRequest('GET', '/api/admin/coupon/detail', { id })
  }

  return {
    getPendingUsers,
    getAllUsers,
    auditUser,
    setUserStatus,
    resetUserPassword,
    getAllOrders,
    cancelOrder,
    getCouponList,
    getCouponDetail
  }
}
