export const cityMap: Record<number, string> = {
  1: '昆明市',
  2: '大理市',
  3: '丽江市',
  4: '香格里拉市',
  5: '西双版纳市'
}

export const getCityName = (cityId: number): string => {
  return cityMap[cityId] || `城市${cityId}`
}

// 账号状态映射
export const accountStatusMap: Record<number, { label: string; color: 'success' | 'warning' | 'error' | 'neutral' }> = {
  0: { label: '禁用', color: 'error' },
  1: { label: '正常', color: 'success' }
}

export const getAccountStatus = (status: number): { label: string; color: 'success' | 'warning' | 'error' | 'neutral' } => {
  return accountStatusMap[status] || { label: '未知', color: 'neutral' }
}

// 认证状态映射
export const authStatusMap: Record<number, { label: string; color: 'success' | 'warning' | 'error' | 'neutral' }> = {
  0: { label: '未认证', color: 'neutral' },
  1: { label: '待审核', color: 'warning' },
  2: { label: '已通过', color: 'success' },
  3: { label: '已驳回', color: 'error' }
}

export const getAuthStatus = (authStatus: number): { label: string; color: 'success' | 'warning' | 'error' | 'neutral' } => {
  return authStatusMap[authStatus] || { label: '未知', color: 'neutral' }
}
