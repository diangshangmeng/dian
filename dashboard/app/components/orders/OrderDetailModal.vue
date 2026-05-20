<script setup lang="ts">
import type { OrderDetail } from '~/types/order'
import { ORDER_STATUS_LABELS, ORDER_STATUS_UNPAID, ORDER_STATUS_PAID } from '~/types/order'

interface Props {
  order: OrderDetail | null
  open: boolean
}

const props = defineProps<Props>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'cancel': [orderNo: string]
}>()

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

function handleClose() {
  emit('update:open', false)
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
</script>

<template>
  <UModal
    :model-value="open"
    title="订单详情"
    :close="false"
    class="max-w-2xl"
    @update:model-value="handleClose"
  >
    <template #body>
      <div v-if="order" class="space-y-6">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div class="space-y-1">
            <span class="text-sm text-muted">订单号</span>
            <p class="font-medium font-mono">
              {{ order.order_no }}
            </p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-muted">订单金额</span>
            <p class="font-semibold text-lg">
              {{ formatPrice(order.price) }}
            </p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-muted">买家手机号</span>
            <p class="font-medium">
              {{ order.buyer_phone }}
            </p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-muted">卖家手机号</span>
            <p class="font-medium">
              {{ order.seller_phone }}
            </p>
          </div>
        </div>

        <div class="space-y-1">
          <span class="text-sm text-muted">订单状态</span>
          <div class="flex items-center gap-2">
            <UBadge :color="getStatusColor(order.status)" variant="subtle" size="lg">
              {{ ORDER_STATUS_LABELS[order.status] }}
            </UBadge>
          </div>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div class="space-y-1">
            <span class="text-sm text-muted">创建时间</span>
            <p class="font-medium">
              {{ order.created_at }}
            </p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-muted">更新时间</span>
            <p class="font-medium">
              {{ order.updated_at }}
            </p>
          </div>
        </div>

        <div v-if="order.expired_at" class="space-y-1">
          <span class="text-sm text-muted">过期时间</span>
          <p class="font-medium">
            {{ order.expired_at }}
          </p>
        </div>

        <USeparator />

        <div class="space-y-4">
          <h3 class="font-semibold text-lg">商品信息</h3>
          <div class="grid grid-cols-1 gap-4">
            <div class="space-y-1">
              <span class="text-sm text-muted">商品标题</span>
              <p class="font-medium">
                {{ order.product_title }}
              </p>
            </div>
            <div v-if="order.product_description" class="space-y-1">
              <span class="text-sm text-muted">商品描述</span>
              <p class="font-medium">
                {{ order.product_description }}
              </p>
            </div>
            <div v-if="order.product_image_url" class="space-y-2">
              <span class="text-sm text-muted">商品图片</span>
              <div class="border border-default rounded-lg overflow-hidden">
                <img
                  :src="order.product_image_url"
                  alt="商品图片"
                  class="w-full h-auto object-contain max-h-48"
                />
              </div>
            </div>
          </div>
        </div>

        <USeparator />

        <div v-if="order.payment_voucher" class="space-y-4">
          <h3 class="font-semibold text-lg">付款凭证</h3>
          <div class="border border-default rounded-lg overflow-hidden">
            <img
              :src="order.payment_voucher"
              alt="付款凭证"
              class="w-full h-auto object-contain max-h-64"
            />
          </div>
        </div>

        <div v-if="order.payment_code_image_url" class="space-y-4">
          <h3 class="font-semibold text-lg">支付码</h3>
          <div class="border border-default rounded-lg overflow-hidden">
            <img
              :src="order.payment_code_image_url"
              alt="支付码"
              class="w-full h-auto object-contain max-h-48"
            />
          </div>
        </div>

        <USeparator />

        <div class="flex justify-end gap-3">
          <UButton
            label="关闭"
            color="neutral"
            variant="outline"
            @click="handleClose"
          />
          <UButton
            v-if="canCancel"
            label="取消订单"
            color="error"
            @click="handleCancel"
          />
        </div>
      </div>
    </template>
  </UModal>
</template>
