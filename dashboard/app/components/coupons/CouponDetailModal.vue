<script setup lang="ts">
import type { Coupon, CouponStatus } from '~/types'

const props = defineProps<{
  open: boolean
  coupon: Coupon | null
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  close: []
}>()

const statusMap: Record<CouponStatus, string> = {
  available: '可用',
  locked: '已锁定',
  sold: '已售出'
}

const statusDescription: Record<CouponStatus, string> = {
  available: '可以正常交易',
  locked: '正在交易中（订单创建后15分钟内）',
  sold: '已完成交易'
}

const statusColorMap: Record<CouponStatus, 'success' | 'warning' | 'neutral'> = {
  available: 'success',
  locked: 'warning',
  sold: 'neutral'
}

const onClose = () => {
  emit('update:open', false)
  emit('close')
}
</script>

<template>
  <UModal
    :open="open"
    title="代金券详情"
    class="max-w-lg"
    @update:open="emit('update:open', $event)"
  >
    <div v-if="coupon" class="space-y-6">
      <div class="bg-elevated rounded-lg p-4 space-y-4">
        <div class="grid grid-cols-2 gap-4">
          <div>
            <div class="text-sm text-muted mb-1">券码</div>
            <div class="font-semibold text-lg">{{ coupon.code }}</div>
          </div>
          <div>
            <div class="text-sm text-muted mb-1">券码ID</div>
            <div class="font-medium">#{{ coupon.id }}</div>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div>
            <div class="text-sm text-muted mb-1">面值</div>
            <div class="font-semibold text-lg text-success">
              {{ new Intl.NumberFormat('zh-CN', { style: 'currency', currency: 'CNY' }).format(coupon.originalPrice) }}
            </div>
          </div>
          <div>
            <div class="text-sm text-muted mb-1">状态</div>
            <UBadge
              variant="subtle"
              :color="statusColorMap[coupon.status]"
              class="mt-1"
            >
              {{ statusMap[coupon.status] }}
            </UBadge>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div>
            <div class="text-sm text-muted mb-1">持有者</div>
            <div class="font-medium">{{ coupon.owner }}</div>
          </div>
          <div>
            <div class="text-sm text-muted mb-1">创建时间</div>
            <div class="font-medium">
              {{ new Date(coupon.createdAt).toLocaleString('zh-CN') }}
            </div>
          </div>
        </div>
      </div>

      <div class="bg-muted/30 rounded-lg p-4">
        <div class="text-sm text-muted mb-2">状态说明</div>
        <div class="text-sm">{{ statusDescription[coupon.status] }}</div>
      </div>
    </div>

    <template #footer>
      <div class="flex justify-end">
        <UButton variant="subtle" color="neutral" @click="onClose">
          关闭
        </UButton>
      </div>
    </template>
  </UModal>
</template>
