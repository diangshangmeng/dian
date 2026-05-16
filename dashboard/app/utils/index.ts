export function randomInt(min: number, max: number): number {
  return Math.floor(Math.random() * (max - min + 1)) + min
}

export function randomFrom<T>(array: T[]): T {
  return array[Math.floor(Math.random() * array.length)]!
}

export const PRODUCT_STATUS_NOT_LISTED = 0
export const PRODUCT_STATUS_WAITING_PAYMENT = 1
export const PRODUCT_STATUS_LOCKED = 2
export const PRODUCT_STATUS_WAITING_CONFIRMATION = 4

export const PRODUCT_STATUS_LABELS: Record<number, string> = {
  [PRODUCT_STATUS_NOT_LISTED]: '未上架',
  [PRODUCT_STATUS_WAITING_PAYMENT]: '等待支付',
  [PRODUCT_STATUS_LOCKED]: '锁定',
  [PRODUCT_STATUS_WAITING_CONFIRMATION]: '等待确认'
}

