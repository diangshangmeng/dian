<script setup lang="ts">
import type { Coupon } from '~/types'

const { isNotificationsSlideoverOpen } = useDashboard()
const { getCouponList, getCouponDetail } = useAdminApi()
const { handleError } = useErrorHandler()

const isLoading = ref(false)
const coupons = ref<Coupon[]>([])

const isDetailModalOpen = ref(false)
const selectedCoupon = ref<Coupon | null>(null)

const handleView = async (coupon: Coupon) => {
  try {
    const detail = await getCouponDetail(coupon.id)
    selectedCoupon.value = detail
    isDetailModalOpen.value = true
  } catch (error) {
    handleError(error)
  }
}

async function loadCoupons() {
  isLoading.value = true
  try {
    coupons.value = await getCouponList()
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

await loadCoupons()
</script>

<template>
  <UDashboardPanel id="coupons">
    <template #header>
      <UDashboardNavbar title="代金券管理" :ui="{ right: 'gap-3' }">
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
    </template>

    <template #body>
      <div class="p-6">
        <div v-if="isLoading" class="flex items-center justify-center py-12">
          <Loader2 class="w-8 h-8 animate-spin text-slate-400" />
        </div>
        <CouponList
          v-else-if="coupons && coupons.length > 0"
          :coupons="coupons"
          @view="handleView"
        />
        <div v-else class="flex flex-col items-center justify-center py-16">
          <UIcon name="i-lucide-ticket" class="size-16 text-muted mb-4" />
          <div class="text-lg text-muted mb-4">暂无代金券</div>
        </div>
      </div>
    </template>
  </UDashboardPanel>

  <CouponDetailModal
    v-model:open="isDetailModalOpen"
    :coupon="selectedCoupon"
    @update:open="isDetailModalOpen = $event"
    @close="selectedCoupon = null"
  />
</template>
