export type UserStatus = 'unverified' | 'pending' | 'verified' | 'rejected' | 'disabled'

export interface User {
  ID: number
  Phone: string
  CityID: number
  Status: number
  AuthStatus: number
  AuditRemark: string
  CreatedAt: string
  UpdatedAt: string
}
