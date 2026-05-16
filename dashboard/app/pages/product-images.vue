<script setup lang="ts">
import type { ProductImage } from '~/types'
import ImageUpload from '~/components/product-images/ImageUpload.vue'
import ImageList from '~/components/product-images/ImageList.vue'

const { getProductImageList } = useAdminApi()
const { handleError } = useErrorHandler()

const isLoading = ref(false)
const images = ref<ProductImage[]>([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(200)
const isUsedFilter = ref<boolean | null>(null)

const selectedImage = ref<ProductImage | null>(null)
const isDetailModalOpen = ref(false)
const selectedImageIds = ref<number[]>([])

async function loadImages() {
  isLoading.value = true
  try {
    const params: any = {
      page: currentPage.value,
      page_size: pageSize.value
    }
    if (isUsedFilter.value !== null) {
      params.is_used = isUsedFilter.value
    }
    const response = await getProductImageList(params)
    images.value = response.list
    total.value = response.total
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

function handleViewDetail(image: ProductImage) {
  selectedImage.value = image
  isDetailModalOpen.value = true
}

function handleImageUpdated() {
  loadImages()
}

function handleImagesDeleted() {
  selectedImageIds.value = []
  loadImages()
}

onMounted(() => {
  loadImages()
})
</script>

<template>
  <UDashboardPanel id="product-images">
    <template #header>
      <UDashboardNavbar title="商品图片管理" :ui="{ right: 'gap-3' }">
        <template #leading>
          <UDashboardSidebarCollapse />
        </template>
      </UDashboardNavbar>
    </template>

    <template #body>
      <ImageUpload @uploaded="loadImages" />
      <div class="p-6">
        <div class="mt-6">
          <div class="flex items-center justify-between mb-4">
            <h2 class="text-lg font-semibold">图片列表</h2>
          </div>

          <div v-if="isLoading" class="flex items-center justify-center py-12">
            <div class="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin" />
          </div>

          <ImageList
            v-else-if="images && images.length > 0"
            :images="images"
            :selected-ids="selectedImageIds"
            @view-detail="handleViewDetail"
            @updated="handleImageUpdated"
            @deleted="handleImagesDeleted"
          />

          <div
            v-else
            class="flex flex-col items-center justify-center py-12 text-default-500"
          >
            <UIcon name="i-lucide-image" class="size-12 mb-4" />
            <p>暂无图片，请上传</p>
          </div>
        </div>
      </div>
    </template>
  </UDashboardPanel>
</template>
