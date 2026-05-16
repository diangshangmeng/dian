<script setup lang="ts">
import type { PaymentCodeImage } from '~/types'
import PaymentCodeImageUpload from '~/components/payment-code-images/PaymentCodeImageUpload.vue'
import PaymentCodeImageList from '~/components/payment-code-images/PaymentCodeImageList.vue'
import PaymentCodeImageDetailModal from '~/components/payment-code-images/PaymentCodeImageDetailModal.vue'

const { getPaymentCodeImageList } = useAdminApi()
const { handleError } = useErrorHandler()

const isLoading = ref(false)
const images = ref<PaymentCodeImage[]>([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(20)

const selectedImage = ref<PaymentCodeImage | null>(null)
const isDetailModalOpen = ref(false)
const detailModalMode = ref<'view' | 'edit'>('view')

async function loadImages() {
  isLoading.value = true
  try {
    const response = await getPaymentCodeImageList({
      page: currentPage.value,
      page_size: pageSize.value
    })
    images.value = response.list
    total.value = response.total
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

function handleViewDetail(image: PaymentCodeImage) {
  selectedImage.value = image
  detailModalMode.value = 'view'
  isDetailModalOpen.value = true
}

function handleEditImage(image: PaymentCodeImage) {
  selectedImage.value = image
  detailModalMode.value = 'edit'
  isDetailModalOpen.value = true
}

function handleImageUpdated() {
  loadImages()
}

function handleImagesDeleted() {
  loadImages()
}

function handlePageChange(page: number) {
  currentPage.value = page
  loadImages()
}

onMounted(() => {
  loadImages()
})
</script>

<template>
  <UDashboardPanel id="payment-code-images">
    <template #header>
      <UDashboardNavbar title="付款码图片管理" :ui="{ right: 'gap-3' }">
        <template #leading>
          <UDashboardSidebarCollapse />
        </template>
      </UDashboardNavbar>
    </template>

    <template #body>
      <div class="p-6">
        <PaymentCodeImageUpload @uploaded="loadImages" />

        <div class="mt-6">
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-lg font-semibold">付款码图片列表</h2>
          </div>

          <div v-if="isLoading" class="flex items-center justify-center py-12">
            <div class="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin" />
          </div>

          <PaymentCodeImageList
            v-else-if="images && images.length > 0"
            :images="images"
            :total="total"
            :page="currentPage"
            :page-size="pageSize"
            @view-detail="handleViewDetail"
            @edit-image="handleEditImage"
            @deleted="handleImagesDeleted"
            @page-change="handlePageChange"
          />

          <div
            v-else
            class="flex flex-col items-center justify-center py-12 text-default-500"
          >
            <UIcon name="i-lucide-image" class="size-12 mb-4" />
            <p>暂无付款码图片，请上传</p>
          </div>
        </div>
      </div>
    </template>
  </UDashboardPanel>

  <PaymentCodeImageDetailModal
    v-model:open="isDetailModalOpen"
    :image="selectedImage"
    :mode="detailModalMode"
    @saved="handleImageUpdated"
    @deleted="handleImagesDeleted"
  />
</template>
