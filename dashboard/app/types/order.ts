export type OrderStatus = 0 | 1 | 2 | 3 | 4

export interface Order {
  id: number
  order_no: string
  product_title: string
  seller_phone: string
  buyer_phone: string
  status: OrderStatus
  status_text: string
  price: number
  created_at: string
  expired_at: string
  payment_voucher: string
}

export interface OrderDetail extends Order {
  product_id: number
  product_description: string
  product_image_url: string
  payment_code_image_url: string
  updated_at: string
}

export interface OrderStats {
  total: number
  unpaid: number
  paid: number
  completed: number
  cancelled: number
  timeout: number
}

export interface OrderListResponse {
  code: number
  message: string
  data: {
    orders: Order[]
    total: number
    page: number
    page_size: number
  }
}

export interface OrderDetailResponse {
  code: number
  message: string
  data: OrderDetail
}

export interface OrderStatsResponse {
  code: number
  message: string
  data: OrderStats
}

export const ORDER_STATUS_UNPAID = 0
export const ORDER_STATUS_PAID = 1
export const ORDER_STATUS_COMPLETED = 2
export const ORDER_STATUS_CANCELLED = 3
export const ORDER_STATUS_TIMEOUT = 4

export const ORDER_STATUS_LABELS: Record<number, string> = {
  [ORDER_STATUS_UNPAID]: '未付款',
  [ORDER_STATUS_PAID]: '已付款',
  [ORDER_STATUS_COMPLETED]: '已完成',
  [ORDER_STATUS_CANCELLED]: '已取消',
  [ORDER_STATUS_TIMEOUT]: '超时关闭'
}
