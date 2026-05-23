import { apiRequest, type ApiError } from '~/utils/request'
import type { ProductImageListResponse, ProductListResponse, PaymentCodeImageListResponse, PaymentCodeImage, UserSearchResponse, UserDetailResponse, ResetPasswordResponse, OrderListResponse, OrderDetailResponse, OrderStatsResponse } from '~/types'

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

  const searchUser = (params: {
    phone?: string
    status?: number
    page?: number
    page_size?: number
  }) => {
    return authenticatedRequest<UserSearchResponse>('GET', '/api/admin/user/search', params)
  }

  const getUserDetail = (userId: number) => {
    return authenticatedRequest<UserDetailResponse>('GET', '/api/admin/user/detail', { user_id: userId })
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

  const banUser = (userId: number) => {
    return authenticatedRequest('POST', '/api/admin/user/ban', {
      user_id: userId
    })
  }

  const unbanUser = (userId: number) => {
    return authenticatedRequest('POST', '/api/admin/user/unban', {
      user_id: userId
    })
  }

  const updateUser = (userId: number, data: Record<string, any>) => {
    return authenticatedRequest<User>('PUT', '/api/admin/user/update', {
      user_id: userId,
      ...data
    })
  }

  const resetUserPassword = (userId: number) => {
    return authenticatedRequest<ResetPasswordResponse>('POST', '/api/admin/user/reset-pwd', {
      user_id: userId
    })
  }

  const getAllOrders = (params?: {
    page?: number
    page_size?: number
    order_no?: string
    phone?: string
    status?: number
    start_time?: string
    end_time?: string
  }) => {
    return authenticatedRequest<OrderListResponse>('GET', '/api/admin/order/list', params)
  }

  const getOrderDetail = (orderNo: string) => {
    return authenticatedRequest<OrderDetailResponse>('GET', '/api/admin/order/detail', { order_no: orderNo })
  }

  const getOrderStats = () => {
    return authenticatedRequest<OrderStatsResponse>('GET', '/api/admin/order/stats')
  }

  const cancelOrder = (orderNo: string) => {
    return authenticatedRequest('POST', '/api/admin/order/cancel', {
      order_no: orderNo
    })
  }

  const sellerConfirmOrder = (orderNo: string) => {
    return authenticatedRequest('POST', '/api/admin/order/seller-confirm', {
      order_no: orderNo
    })
  }

  const sellerCancelOrder = (orderNo: string) => {
    return authenticatedRequest('POST', '/api/admin/order/seller-cancel', {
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

  const batchUploadImages = (formData: FormData) => {
    return authenticatedRequest('POST', '/api/admin/product-image/batch-upload', formData, {
      headers: {
        'Content-Type': 'multipart/form-data'
      }
    })
  }

  const getProductImageList = (params?: {
    page?: number
    page_size?: number
    is_used?: boolean
  }) => {
    return authenticatedRequest<ProductImageListResponse>('GET', '/api/admin/product-image/list', params)
  }

  const getProductImageDetail = (id: number) => {
    return authenticatedRequest('GET', `/api/admin/product-image/detail/${id}`)
  }

  const updateProductImage = (id: number, data: { name?: string; tags?: string }) => {
    return authenticatedRequest('PUT', `/api/admin/product-image/update/${id}`, data)
  }

  const markImageAsUsed = (id: number) => {
    return authenticatedRequest('PUT', `/api/admin/product-image/mark-used/${id}`)
  }

  const deleteProductImage = (id: number) => {
    return authenticatedRequest('DELETE', `/api/admin/product-image/delete/${id}`)
  }

  const batchDeleteProductImages = (ids: number[]) => {
    return authenticatedRequest('POST', '/api/admin/product-image/batch-delete', { ids })
  }

  const getProductList = (params?: {
    page?: number
    page_size?: number
  }) => {
    return authenticatedRequest<ProductListResponse>('GET', '/api/admin/product/list', params)
  }

  const getProduct = (id: number) => {
    return authenticatedRequest('GET', `/api/admin/product/${id}`)
  }

  const createProduct = (data: {
    title: string
    description: string
    price: number
    display_image_id: number
    payment_image_id: number
  }) => {
    return authenticatedRequest('POST', '/api/admin/product', data)
  }

  const updateProduct = (id: number, data: {
    title?: string
    description?: string
    price?: number
    display_image_id?: number
    payment_image_id?: number
  }) => {
    return authenticatedRequest('PUT', `/api/admin/product/${id}`, data)
  }

  const deleteProduct = (id: number) => {
    return authenticatedRequest('DELETE', `/api/admin/product/${id}`)
  }

  const unlockProduct = (id: number) => {
    return authenticatedRequest('PUT', `/api/admin/product/${id}/unlock`)
  }

  const publishProduct = (id: number) => {
    return authenticatedRequest('POST', `/api/admin/product/${id}/publish`)
  }

  const unpublishProduct = (id: number) => {
    return authenticatedRequest('POST', `/api/admin/product/${id}/unpublish`)
  }

  const uploadPaymentCodeImage = (formData: FormData) => {
    return authenticatedRequest<PaymentCodeImage>('POST', '/api/admin/payment-code-image', formData, {
      headers: {
        'Content-Type': 'multipart/form-data'
      }
    })
  }

  const getPaymentCodeImageList = (params?: {
    page?: number
    page_size?: number
  }) => {
    return authenticatedRequest<PaymentCodeImageListResponse>('GET', '/api/admin/payment-code-image/list', params)
  }

  const getPaymentCodeImageDetail = (id: number) => {
    return authenticatedRequest<PaymentCodeImage>('GET', `/api/admin/payment-code-image/${id}`)
  }

  const updatePaymentCodeImage = (id: number, data: { company_name: string }) => {
    return authenticatedRequest<PaymentCodeImage>('PUT', `/api/admin/payment-code-image/${id}`, data)
  }

  const deletePaymentCodeImage = (id: number) => {
    return authenticatedRequest('DELETE', `/api/admin/payment-code-image/${id}`)
  }

  return {
    getPendingUsers,
    getAllUsers,
    searchUser,
    getUserDetail,
    auditUser,
    setUserStatus,
    banUser,
    unbanUser,
    updateUser,
    resetUserPassword,
    getAllOrders,
    getOrderDetail,
    getOrderStats,
    cancelOrder,
    sellerConfirmOrder,
    sellerCancelOrder,
    getCouponList,
    getCouponDetail,
    batchUploadImages,
    getProductImageList,
    getProductImageDetail,
    updateProductImage,
    markImageAsUsed,
    deleteProductImage,
    batchDeleteProductImages,
    getProductList,
    getProduct,
    createProduct,
    updateProduct,
    deleteProduct,
    unlockProduct,
    publishProduct,
    unpublishProduct,
    uploadPaymentCodeImage,
    getPaymentCodeImageList,
    getPaymentCodeImageDetail,
    updatePaymentCodeImage,
    deletePaymentCodeImage
  }
}
