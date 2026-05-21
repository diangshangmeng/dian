export type UserStatus = 'banned' | 'normal'

export type AuthStatus = 'unverified' | 'pending' | 'verified' | 'rejected'

export interface User {
  id: number
  phone: string
  city_id: number
  status: number
  auth_status: number
  audit_remark: string
  id_card_front: string
  id_card_back: string
  business_license: string
  payment_code: string
  created_at: string
  updated_at: string
  deleted_at: string | null
}

export const USER_STATUS_BANNED = 0
export const USER_STATUS_NORMAL = 1

export const AUTH_STATUS_UNVERIFIED = 0
export const AUTH_STATUS_PENDING = 1
export const AUTH_STATUS_VERIFIED = 2
export const AUTH_STATUS_REJECTED = 3

export const USER_STATUS_LABELS: Record<number, string> = {
  [USER_STATUS_BANNED]: '封禁',
  [USER_STATUS_NORMAL]: '正常'
}

export const AUTH_STATUS_LABELS: Record<number, string> = {
  [AUTH_STATUS_UNVERIFIED]: '未认证',
  [AUTH_STATUS_PENDING]: '待审核',
  [AUTH_STATUS_VERIFIED]: '已通过',
  [AUTH_STATUS_REJECTED]: '已拒绝'
}

export interface UserSearchResponse {
  code: number
  message: string
  data: {
    users: User[]
    total: number
    page: number
    page_size: number
  }
}

export interface UserDetailResponse {
  code: number
  message: string
  data: User
}

export interface ResetPasswordResponse {
  code: number
  message: string
  data: {
    password: string
  }
}

export interface UpdateUserResponse {
  code: number
  message: string
  data: User
}
