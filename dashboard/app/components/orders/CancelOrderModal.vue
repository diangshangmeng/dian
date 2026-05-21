<script setup lang="ts">
import type { Order } from '~/types/order'

const props = defineProps<{
  open: boolean
  order: Order | null
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'confirm': []
}>()

const isLoading = ref(false)

watch(() => props.open, (newVal) => {
  if (newVal) {
    isLoading.value = false
  }
})
</script>

<template>
  <Teleport to="body">
    <UModal
      :open="open"
      title="确认取消订单"
      @update:open="emit('update:open', $event)"
    >
      <div class="text-center py-4">
        <UIcon
          name="i-lucide-alert-triangle"
          class="size-12 text-warning mx-auto mb-4"
        />
        <p class="text-lg mb-2">
          确定要取消此订单吗？
        </p>
        <p v-if="order" class="text-muted">
          订单号: <span class="font-medium text-foreground">{{ order.order_no }}</span>
        </p>
      </div>

      <template #footer>
        <div class="flex justify-end gap-3">
          <UButton
            variant="subtle"
            color="neutral"
            :disabled="isLoading"
            @click="emit('update:open', false)"
          >
            取消
          </UButton>
          <UButton
            color="error"
            :loading="isLoading"
            @click="emit('confirm')"
          >
            确认取消
          </UButton>
        </div>
      </template>
    </UModal>
  </Teleport>
</template>
