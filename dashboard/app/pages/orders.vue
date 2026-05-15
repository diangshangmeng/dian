<script setup lang="ts">
import { sub } from 'date-fns'
import type { Order } from '~/types'

const { isNotificationsSlideoverOpen } = useDashboard()
const toast = useToast()
const { getAllOrders, cancelOrder } = useAdminApi()
const { handleError } = useErrorHandler()

const statusOptions = [
  { label: '全部状态', value: 'all' },
  { label: '待付款', value: 0 },
  { label: '待审核', value: 1 },
  { label: '已完成', value: 2 },
  { label: '已取消', value: 3 }
]

const selectedStatus = ref<string | number>('all')
const dateRange = ref({
  start: sub(new Date(), { days: 30 }),
  end: new Date()
})

const isLoading = ref(false)
const ordersData = ref<Order[]>([])

async function loadOrders() {
  isLoading.value = true
  try {
    const params: any = {}
    if (selectedStatus.value !== 'all') {
      params.status = selectedStatus.value
    }
    ordersData.value = await getAllOrders(params)
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

await loadOrders()

watch([selectedStatus, dateRange], useDebounceFn(() => {
  loadOrders()
}, 300))

const orders = computed(() => ordersData.value || [])

const isDetailModalOpen = ref(false)
const selectedOrder = ref<Order | null>(null)
const isCancelConfirmOpen = ref(false)
const orderToCancel = ref<Order | null>(null)
const isCancelling = ref(false)

const handleViewDetail = (order: Order) => {
  selectedOrder.value = order
  isDetailModalOpen.value = true
}

const handleCancelOrderClick = (order: Order) => {
  orderToCancel.value = order
  isCancelConfirmOpen.value = true
}

const confirmCancelOrder = async () => {
  if (!orderToCancel.value || isCancelling.value) return

  isCancelling.value = true

  try {
    await cancelOrder(orderToCancel.value.orderNo)

    toast.add({
      title: '取消成功',
      description: '订单已成功取消',
      color: 'success'
    })

    await loadOrders()
  } catch (error) {
    handleError(error)
  } finally {
    isCancelling.value = false
    isCancelConfirmOpen.value = false
    orderToCancel.value = null
  }
}

const handleDetailModalCancel = (orderId: number) => {
  selectedOrder.value = null
  isDetailModalOpen.value = false
  orderToCancel.value = orders.value.find(o => o.id === orderId) || null
  isCancelConfirmOpen.value = true
}

watch(isDetailModalOpen, (newVal) => {
  if (!newVal) {
    selectedOrder.value = null
  }
})
</script>

<template>
  <UDashboardPanel id="orders">
    <template #header>
      <UDashboardNavbar title="订单管理" :ui="{ right: 'gap-3' }">
        <template #leading>
          <UDashboardSidebarCollapse />
        </template>

        <template #right>
          <UTooltip text="Notifications" :shortcuts="['N']">
            <UButton
              color="neutral"
              variant="ghost"
              square
              @click="isNotificationsSlideoverOpen = true"
            >
              <UChip color="error" inset>
                <UIcon name="i-lucide-bell" class="size-5 shrink-0" />
              </UChip>
            </UButton>
          </UTooltip>
        </template>
      </UDashboardNavbar>

      <UDashboardToolbar>
        <template #left>
          <USelect
            v-model="selectedStatus"
            :items="statusOptions"
            label="订单状态"
            class="w-40"
          />

          <UInputDateRangePicker
            v-model="dateRange"
            label="下单时间"
          />
        </template>
      </UDashboardToolbar>
    </template>

    <template #body>
      <div class="p-6">
        <div v-if="isLoading" class="flex items-center justify-center py-12">
          <Loader2 class="w-8 h-8 animate-spin text-slate-400" />
        </div>
        <OrderList
          v-else-if="orders.length > 0"
          :orders="orders"
          :loading="isLoading"
          @view-detail="handleViewDetail"
          @cancel-order="handleCancelOrderClick"
        />
        <div v-else class="flex flex-col items-center justify-center py-16">
          <UIcon
            name="i-lucide-shopping-cart"
            class="size-16 text-muted mb-4"
          />
          <div class="text-lg text-muted mb-4">
            暂无订单数据
          </div>
        </div>
      </div>
    </template>
  </UDashboardPanel>

  <OrderDetailModal
    v-model:open="isDetailModalOpen"
    :order="selectedOrder"
    @cancel="handleDetailModalCancel"
  />

  <UModal
    v-model:open="isCancelConfirmOpen"
    title="确认取消订单"
    class="max-w-sm"
  >
    <div class="text-center py-4">
      <UIcon
        name="i-lucide-alert-triangle"
        class="size-12 text-warning mx-auto mb-4"
      />
      <p class="text-lg mb-2">
        确定要取消此订单吗？
      </p>
      <p v-if="orderToCancel" class="text-muted">
        订单号: <span class="font-medium text-foreground">{{ orderToCancel.orderNo }}</span>
      </p>
    </div>

    <template #footer>
      <div class="flex justify-end gap-3">
        <UButton
          variant="subtle"
          color="neutral"
          :disabled="isCancelling"
          @click="isCancelConfirmOpen = false"
        >
          取消
        </UButton>
        <UButton
          color="error"
          :loading="isCancelling"
          @click="confirmCancelOrder"
        >
          确认取消
        </UButton>
      </div>
    </template>
  </UModal>
</template>
