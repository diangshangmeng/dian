<script setup lang="ts">
import { sub } from 'date-fns'
import type { Order, OrderDetail, OrderStats } from '~/types/order'
import { ORDER_STATUS_LABELS } from '~/types/order'

const { isNotificationsSlideoverOpen } = useDashboard()
const toast = useToast()
const { getAllOrders, getOrderDetail, getOrderStats, cancelOrder } = useAdminApi()
const { handleError } = useErrorHandler()

const statusOptions = [
  { label: '全部状态', value: 'all' },
  { label: '未付款', value: 0 },
  { label: '已付款', value: 1 },
  { label: '已完成', value: 2 },
  { label: '已取消', value: 3 },
  { label: '超时关闭', value: 4 }
]

const selectedStatus = ref<string | number>('all')
const orderNoSearch = ref('')
const phoneSearch = ref('')
const dateRange = ref({
  start: sub(new Date(), { days: 30 }),
  end: new Date()
})

const isLoading = ref(false)
const ordersData = ref<Order[]>([])
const totalOrders = ref(0)
const currentPage = ref(1)
const pageSize = ref(20)
const orderStats = ref<OrderStats | null>(null)

const isDetailModalOpen = ref(false)
const selectedOrder = ref<OrderDetail | null>(null)
const isCancelConfirmOpen = ref(false)
const orderToCancel = ref<Order | null>(null)
const isCancelling = ref(false)

async function loadOrders() {
  isLoading.value = true
  try {
    const params: any = {
      page: currentPage.value,
      page_size: pageSize.value
    }
    if (selectedStatus.value !== 'all') {
      params.status = selectedStatus.value
    }
    if (orderNoSearch.value.trim()) {
      params.order_no = orderNoSearch.value.trim()
    }
    if (phoneSearch.value.trim()) {
      params.phone = phoneSearch.value.trim()
    }
    if (dateRange.value.start) {
      params.start_time = dateRange.value.start.toISOString()
    }
    if (dateRange.value.end) {
      params.end_time = dateRange.value.end.toISOString()
    }
    const response = await getAllOrders(params)
    ordersData.value = response.data.orders
    totalOrders.value = response.data.total
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

async function loadStats() {
  try {
    const response = await getOrderStats()
    orderStats.value = response.data
  } catch (error) {
    handleError(error)
  }
}

async function init() {
  await Promise.all([loadOrders(), loadStats()])
}

await init()

const orders = computed(() => ordersData.value || [])

watch([selectedStatus, orderNoSearch, phoneSearch, dateRange, currentPage], useDebounceFn(() => {
  loadOrders()
}, 300))

async function handleViewDetail(order: Order) {
  try {
    const response = await getOrderDetail(order.order_no)
    selectedOrder.value = response.data
    isDetailModalOpen.value = true
  } catch (error) {
    handleError(error)
  }
}

function handleCancelOrderClick(order: Order) {
  orderToCancel.value = order
  isCancelConfirmOpen.value = true
}

async function confirmCancelOrder() {
  if (!orderToCancel.value || isCancelling.value) return

  isCancelling.value = true
  try {
    await cancelOrder(orderToCancel.value.order_no)
    toast.add({
      title: '取消成功',
      description: '订单已成功取消',
      color: 'success'
    })
    await Promise.all([loadOrders(), loadStats()])
  } catch (error) {
    handleError(error)
  } finally {
    isCancelling.value = false
    isCancelConfirmOpen.value = false
    orderToCancel.value = null
  }
}

function handleDetailModalCancel(orderNo: string) {
  selectedOrder.value = null
  isDetailModalOpen.value = false
  orderToCancel.value = orders.value.find(o => o.order_no === orderNo) || null
  if (orderToCancel.value) {
    isCancelConfirmOpen.value = true
  }
}

watch(isDetailModalOpen, (newVal) => {
  if (!newVal) {
    selectedOrder.value = null
  }
})

function handlePageChange(page: number) {
  currentPage.value = page
}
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
          <UInput
            v-model="orderNoSearch"
            icon="i-lucide-search"
            placeholder="搜索订单号"
            class="w-64"
          />
          <UInput
            v-model="phoneSearch"
            icon="i-lucide-phone"
            placeholder="搜索手机号"
            class="w-64"
          />
          <USelect
            v-model="selectedStatus"
            :items="statusOptions"
            class="w-40"
          />
          <UInputDateRange
            v-model="dateRange"
            placeholder="选择时间范围"
          />
        </template>
      </UDashboardToolbar>
    </template>

    <template #body>
      <div class="p-6 space-y-6">
        <div v-if="orderStats" class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-4">
          <div class="bg-elevated p-4 rounded-lg">
            <div class="text-sm text-muted mb-1">订单总数</div>
            <div class="text-2xl font-bold">{{ orderStats.total }}</div>
          </div>
          <div class="bg-elevated p-4 rounded-lg">
            <div class="text-sm text-muted mb-1">未付款</div>
            <div class="text-2xl font-bold text-warning">{{ orderStats.unpaid }}</div>
          </div>
          <div class="bg-elevated p-4 rounded-lg">
            <div class="text-sm text-muted mb-1">已付款</div>
            <div class="text-2xl font-bold text-info">{{ orderStats.paid }}</div>
          </div>
          <div class="bg-elevated p-4 rounded-lg">
            <div class="text-sm text-muted mb-1">已完成</div>
            <div class="text-2xl font-bold text-success">{{ orderStats.completed }}</div>
          </div>
          <div class="bg-elevated p-4 rounded-lg">
            <div class="text-sm text-muted mb-1">已取消</div>
            <div class="text-2xl font-bold text-neutral">{{ orderStats.cancelled }}</div>
          </div>
          <div class="bg-elevated p-4 rounded-lg">
            <div class="text-sm text-muted mb-1">超时关闭</div>
            <div class="text-2xl font-bold text-gray-500">{{ orderStats.timeout }}</div>
          </div>
        </div>

        <div class="bg-elevated rounded-lg">
          <OrderList
            :orders="orders"
            :loading="isLoading"
            @view-detail="handleViewDetail"
            @cancel-order="handleCancelOrderClick"
          />

          <div v-if="totalOrders > 0" class="flex items-center justify-between px-4 py-4 border-t border-default">
            <div class="text-sm text-gray-600">
              共 {{ totalOrders }} 条记录
            </div>
            <div class="flex items-center gap-2">
              <UPagination
                :page="currentPage"
                :page-count="Math.ceil(totalOrders / pageSize)"
                :total="totalOrders"
                :page-size="pageSize"
                @update:page="handlePageChange"
              />
            </div>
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
        订单号: <span class="font-medium text-foreground">{{ orderToCancel.order_no }}</span>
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
