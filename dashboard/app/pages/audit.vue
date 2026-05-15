<script setup lang="ts">
import type { Merchant } from '~/types'

const toast = useToast()
const { getPendingUsers, auditUser } = useAdminApi()
const { handleError } = useErrorHandler()

const isLoading = ref(false)
const data = ref<Merchant[]>([])

async function loadData() {
  isLoading.value = true
  try {
    data.value = await getPendingUsers()
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

await loadData()

const selectedMerchant = ref<Merchant | null>(null)
const detailModalOpen = ref<boolean>(false)

function handleViewDetail(merchant: Merchant) {
  selectedMerchant.value = merchant
  detailModalOpen.value = true
}

async function handleApproved(merchantId: number) {
  try {
    await auditUser(merchantId, true)

    toast.add({
      title: '操作成功',
      description: '商家审核已通过',
      icon: 'i-lucide-check',
      color: 'success'
    })

    detailModalOpen.value = false
    await loadData()
  } catch (error) {
    handleError(error)
  }
}

async function handleRejected(merchantId: number, reason: string) {
  try {
    await auditUser(merchantId, false, reason)
    toast.add({
      title: '操作成功',
      description: '商家申请已驳回',
      icon: 'i-lucide-check',
      color: 'success'
    })
    detailModalOpen.value = false
    await loadData()
  } catch (error) {
    handleError(error)
  }
}
</script>

<template>
  <UDashboardPanel id="audit">
    <template #header>
      <UDashboardNavbar title="商家审核" :ui="{ right: 'gap-3' }">
        <template #leading>
          <UDashboardSidebarCollapse />
        </template>
      </UDashboardNavbar>
    </template>

    <template #body>
      <div class="p-6">
        <div class="mb-4">
          <h2 class="text-lg font-semibold">待审核商家列表</h2>
          <p class="text-sm text-default-500 mt-1">共 {{ data?.length || 0 }} 条待审核记录</p>
        </div>

        <div v-if="isLoading" class="flex items-center justify-center py-12">
          <div class="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin" />
        </div>

        <AuditList
          v-else-if="data && data.length > 0"
          :data="data"
          @view-detail="handleViewDetail"
        />

        <div
          v-else
          class="flex flex-col items-center justify-center py-12 text-default-500"
        >
          <UIcon name="i-lucide-inbox" class="size-12 mb-4" />
          <p>暂无待审核商家</p>
        </div>
      </div>
    </template>
  </UDashboardPanel>

  <AuditDetailModal
    v-model:open="detailModalOpen"
    :merchant="selectedMerchant"
    @approved="handleApproved"
    @rejected="handleRejected"
  />
</template>
