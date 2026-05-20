import type { AvatarProps } from '@nuxt/ui'

export type UserStatus = 'subscribed' | 'unsubscribed' | 'bounced'
export type SaleStatus = 'paid' | 'failed' | 'refunded'

export type {
  Order,
  OrderDetail,
  OrderStats,
  OrderListResponse,
  OrderDetailResponse,
  OrderStatsResponse,
  OrderStatus
} from './order'

export {
  ORDER_STATUS_UNPAID,
  ORDER_STATUS_PAID,
  ORDER_STATUS_COMPLETED,
  ORDER_STATUS_CANCELLED,
  ORDER_STATUS_TIMEOUT,
  ORDER_STATUS_LABELS
} from './order'

export type AuditStatus = 'pending' | 'approved' | 'rejected'

export interface Merchant {
  ID: number
  CreatedAt: string
  UpdatedAt: string
  DeletedAt: string | null
  Phone: string
  Password: string
  CityID: number
  Status: number
  AuthStatus: number
  AuditRemark: string
  IDCardFront: string
  IDCardBack: string
  BusinessLicense: string
  PaymentCode: string
}

export { type User as MerchantUser, type UserStatus as MerchantUserStatus } from './user'
export type { User } from './user'
export type { USER_STATUS_BANNED, USER_STATUS_NORMAL, USER_STATUS_LABELS, AUTH_STATUS_UNVERIFIED, AUTH_STATUS_VERIFIED, AUTH_STATUS_LABELS } from './user'

export interface Mail {
  id: number
  unread?: boolean
  from: User
  subject: string
  body: string
  date: string
}

export interface Member {
  name: string
  username: string
  role: 'member' | 'owner'
  avatar: AvatarProps
}

export interface Stat {
  title: string
  icon: string
  value: number | string
  variation: number
  formatter?: (value: number) => string
}

export interface Sale {
  id: string
  date: string
  status: SaleStatus
  email: string
  amount: number
}

export interface Notification {
  id: number
  unread?: boolean
  sender: User
  body: string
  date: string
}

export type Period = 'daily' | 'weekly' | 'monthly'

export interface Range {
  start: Date
  end: Date
}

export type CouponStatus = 'available' | 'locked' | 'sold'

export interface Coupon {
  id: string
  code: string
  originalPrice: number
  status: CouponStatus
  owner: string
  createdAt: string
}

export type ListingStatus = 0 | 1

export interface Listing {
  id: number
  couponId: number
  code: string
  price: number
  originalPrice: number
  sellerPhone: string
  status: ListingStatus
  createdAt: string
  updatedAt: string
}

export type ProductStatus = 0 | 1 | 2 | 4

export declare const PRODUCT_STATUS_NOT_LISTED: 0
export declare const PRODUCT_STATUS_WAITING_PAYMENT: 1
export declare const PRODUCT_STATUS_LOCKED: 2
export declare const PRODUCT_STATUS_WAITING_CONFIRMATION: 4

export interface DashboardStats {
  userTotal: number
  userToday: number
  userPending: number
  orderTotal: number
  orderToday: number
  orderPending: number
  orderCompleted: number
  orderCancelled: number
  transactionTotal: number
  transactionToday: number
  couponTotal: number
  couponAvailable: number
  couponLocked: number
  listingTotal: number
  listingForSale: number
  listingSold: number
}

export interface AdminUser {
  admin_id: number
  username: string
  role: string
}

export interface ProductImage {
  ID: number
  Path: string
  Name: string
  FileName: string
  Tags: string
  IsUsed: boolean
  AdminID: number
  Size: number
  CreatedAt: string
  UpdatedAt: string
}

export interface ProductImageListResponse {
  list: ProductImage[]
  total: number
  page: number
  page_size: number
}

export interface Product {
  ID: number
  Title: string
  Description: string
  Price: number
  DisplayImageID: number
  PaymentImageID: number
  DisplayImageURL?: string
  PaymentImageURL?: string
  OwnerID: number
  OwnerPhone: string
  CreatedAt: string
  UpdatedAt: string
  Status: number
  OrderTime?: string
  PayTime?: string
  LockReason?: string
}

export interface ProductListResponse {
  list: Product[]
  total: number
  page: number
  page_size: number
}

export interface BatchUploadResponse {
  success_count: number
  failed_count: number
  images: ProductImage[]
}

export interface PaymentCodeImage {
  ID: number
  Path: string
  CompanyName: string
  FileName: string
  AdminID: number
  Size: number
  CreatedAt: string
  UpdatedAt: string
}

export interface PaymentCodeImageListResponse {
  list: PaymentCodeImage[]
  total: number
  page: number
  page_size: number
}
