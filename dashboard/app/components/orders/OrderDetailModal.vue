<script setup lang="ts">
import type { Order } from '~/types'

const props = defineProps<{
  order: Order | null
  open: boolean
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'cancel': [orderId: number]
}>()

const statusConfig = {
  0: { label: '待付款', color: 'warning' as const, description: '买家正在转账' },
  1: { label: '待审核', color: 'info' as const, description: '买家已上传付款凭证，等待卖家确认' },
  2: { label: '已完成', color: 'success' as const, description: '卖家已确认收款，券码已发放' },
  3: { label: '已取消', color: 'neutral' as const, description: '订单超时未付款或买家主动取消' }
}

const statusInfo = computed(() => {
  if (!props.order) return null
  return statusConfig[props.order.status]
})

const canCancel = computed(() => {
  if (!props.order) return false
  return props.order.status === 0 || props.order.status === 1
})

function formatAmount(amount: number): string {
  return new Intl.NumberFormat('zh-CN', {
    style: 'currency',
    currency: 'CNY'
  }).format(amount)
}

function handleClose() {
  emit('update:open', false)
}

function handleCancel() {
  if (props.order) {
    emit('cancel', props.order.id)
  }
}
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
            <span class="text-sm text-default-500">订单号</span>
            <p class="font-medium font-mono">
              {{ order.orderNo }}
            </p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-default-500">订单金额</span>
            <p class="font-semibold text-lg">
              {{ formatAmount(order.amount) }}
            </p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-default-500">买家手机号</span>
            <p class="font-medium">
              {{ order.buyerPhone }}
            </p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-default-500">卖家手机号</span>
            <p class="font-medium">
              {{ order.sellerPhone }}
            </p>
          </div>
        </div>

        <div class="space-y-1">
          <span class="text-sm text-default-500">订单状态</span>
          <div class="flex items-center gap-2">
            <UBadge :color="statusInfo?.color" variant="subtle" size="lg">
              {{ statusInfo?.label }}
            </UBadge>
            <span class="text-sm text-default-500">{{ statusInfo?.description }}</span>
          </div>
        </div>

        <div class="space-y-1">
          <span class="text-sm text-default-500">下单时间</span>
          <p class="font-medium">
            {{ order.createdAt }}
          </p>
        </div>

        <USeparator v-if="order.paymentVoucher" />

        <div v-if="order.paymentVoucher" class="space-y-3">
          <h3 class="font-semibold text-lg">
            付款凭证
          </h3>
          <div class="border border-default rounded-lg overflow-hidden">
            <img
              :src="order.paymentVoucher"
              alt="付款凭证"
              class="w-full h-auto object-contain"
            >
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
