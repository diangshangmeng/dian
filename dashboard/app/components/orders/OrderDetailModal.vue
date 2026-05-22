<script setup lang="ts">
import { computed } from 'vue'
import type { OrderDetail } from '~/types/order'
import {
  ORDER_STATUS_LABELS,
  ORDER_STATUS_UNPAID,
  ORDER_STATUS_PAID,
  ORDER_STATUS_COMPLETED
} from '~/types/order'

const props = withDefaults(defineProps<{
  open: boolean
  order: OrderDetail | null
}>(), {
  open: false,
  order: null
})

const emit = defineEmits<{
  'update:open': [value: boolean]
  'cancel': [orderNo: string]
  'seller-confirm': [orderNo: string]
}>()

const runtimeConfig = useRuntimeConfig()
const apiBase = (runtimeConfig.public as any).apiBase || 'http://localhost:8080'

function getFullImageUrl(path: string): string {
  if (path.startsWith('http')) return path
  return `${apiBase}${path}`
}

function getStatusColor(status: number): 'warning' | 'info' | 'success' | 'neutral' | 'gray' {
  switch (status) {
    case ORDER_STATUS_UNPAID:
      return 'warning'
    case ORDER_STATUS_PAID:
      return 'info'
    case 2:
      return 'success'
    case 3:
      return 'neutral'
    case 4:
      return 'gray'
    default:
      return 'neutral'
  }
}

function formatPrice(price: number): string {
  const yuan = price / 100
  return new Intl.NumberFormat('zh-CN', {
    style: 'currency',
    currency: 'CNY'
  }).format(yuan)
}

function handleCancel() {
  if (props.order) {
    emit('cancel', props.order.order_no)
  }
}

const canCancel = computed(() => {
  if (!props.order) return false
  return props.order.status === ORDER_STATUS_UNPAID || props.order.status === ORDER_STATUS_PAID
})

const canConfirm = computed(() => {
  if (!props.order) return false
  return props.order.status === ORDER_STATUS_COMPLETED
})

const paymentVoucherUrl = computed(() => {
  if (!props.order?.payment_voucher) return null
  return getFullImageUrl(props.order.payment_voucher)
})

const paymentCodeUrl = computed(() => {
  if (!props.order?.payment_code_image_url) return null
  return getFullImageUrl(props.order.payment_code_image_url)
})

const productImageUrl = computed(() => {
  if (!props.order?.product_image_url) return null
  return getFullImageUrl(props.order.product_image_url)
})
</script>

<template>
  <UModal
    :open="open"
    title="订单详情"
    class="max-w-3xl"
    @update:open="emit('update:open', $event)"
  >
    <template #body>
      <div v-if="order" class="space-y-6">
        <!-- 订单基本信息 -->
        <div class="bg-elevated rounded-lg p-4 space-y-4">
          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">订单号</div>
              <div class="font-mono font-medium">{{ order.order_no }}</div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">订单金额</div>
              <div class="font-semibold text-lg">{{ formatPrice(order.price) }}</div>
            </div>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">买家手机号</div>
              <div class="font-medium">{{ order.buyer_phone }}</div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">卖家手机号</div>
              <div class="font-medium">{{ order.seller_phone }}</div>
            </div>
          </div>

          <div>
            <div class="text-sm text-muted mb-1">订单状态</div>
            <UBadge
              :color="getStatusColor(order.status)"
              size="md"
            >
              {{ ORDER_STATUS_LABELS[order.status] || '未知' }}
            </UBadge>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">创建时间</div>
              <div class="font-medium text-sm">{{ order.created_at }}</div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">更新时间</div>
              <div class="font-medium text-sm">{{ order.updated_at }}</div>
            </div>
          </div>

          <div v-if="order.expired_at">
            <div class="text-sm text-muted mb-1">过期时间</div>
            <div class="font-medium text-sm">{{ order.expired_at }}</div>
          </div>
        </div>

        <!-- 商品信息 -->
        <div class="space-y-4">
          <h3 class="font-semibold text-lg">商品信息</h3>

          <div class="bg-elevated rounded-lg p-4 space-y-4">
            <div>
              <div class="text-sm text-muted mb-1">商品标题</div>
              <div class="font-medium">{{ order.product_title }}</div>
            </div>

            <div v-if="order.product_description">
              <div class="text-sm text-muted mb-1">商品描述</div>
              <div class="text-sm">{{ order.product_description }}</div>
            </div>

            <div>
              <div class="text-sm text-muted mb-2">商品图片</div>
              <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
                <img
                  v-if="productImageUrl"
                  :src="productImageUrl"
                  alt="商品图片"
                  class="w-full h-auto object-contain"
                  @error="($event.target as HTMLImageElement).style.display='none'"
                >
                <div v-else class="flex items-center justify-center h-40 text-muted">
                  <UIcon name="i-lucide-image-off" class="size-8" />
                  <span class="ml-2">暂无照片</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 付款凭证 -->
        <div class="space-y-4">
          <h3 class="font-semibold text-lg">付款凭证</h3>

          <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
            <img
              v-if="paymentVoucherUrl"
              :src="paymentVoucherUrl"
              alt="付款凭证"
              class="w-full h-auto object-contain max-h-64"
              @error="($event.target as HTMLImageElement).style.display='none'"
            >
            <div v-else class="flex items-center justify-center h-40 text-muted">
              <UIcon name="i-lucide-image-off" class="size-8" />
              <span class="ml-2">暂无付款凭证</span>
            </div>
          </div>
        </div>

        <!-- 支付码 -->
        <div class="space-y-4">
          <h3 class="font-semibold text-lg">支付码</h3>

          <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
            <img
              v-if="paymentCodeUrl"
              :src="paymentCodeUrl"
              alt="支付码"
              class="w-full h-auto object-contain max-h-48"
              @error="($event.target as HTMLImageElement).style.display='none'"
            >
            <div v-else class="flex items-center justify-center h-40 text-muted">
              <UIcon name="i-lucide-image-off" class="size-8" />
              <span class="ml-2">暂无支付码</span>
            </div>
          </div>
        </div>
      </div>
    </template>

    <template #footer>
      <div class="flex justify-end gap-3">
        <UButton
          v-if="canCancel"
          color="success"
          @click="emit('seller-confirm', order.order_no)"
        >
          确认订单
        </UButton>
        <UButton
          v-if="canCancel"
          color="error"
          @click="handleCancel"
        >
          取消订单
        </UButton>
        <UButton
          variant="subtle"
          color="neutral"
          @click="emit('update:open', false)"
        >
          关闭
        </UButton>
      </div>
    </template>
  </UModal>
</template>
