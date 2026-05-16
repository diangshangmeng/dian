<script setup lang="ts">
import type { Product } from '~/types'
import ProductList from '~/components/products/ProductList.vue'
import ProductFormModal from '~/components/products/ProductFormModal.vue'
import ProductDetailModal from '~/components/products/ProductDetailModal.vue'

const { getProductList } = useAdminApi()
const { handleError } = useErrorHandler()
const authStore = useAuthStore()

const isLoading = ref(false)
const products = ref<Product[]>([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(20)

const selectedProduct = ref<Product | null>(null)
const isDetailModalOpen = ref(false)
const isFormModalOpen = ref(false)
const editingProduct = ref<Product | null>(null)

async function loadProducts() {
  isLoading.value = true
  try {
    const response = await getProductList({
      page: currentPage.value,
      page_size: pageSize.value
    })
    products.value = response.list
    total.value = response.total
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

function handleViewDetail(product: Product) {
  selectedProduct.value = product
  isDetailModalOpen.value = true
}

function handleEdit(product: Product) {
  editingProduct.value = product
  isFormModalOpen.value = true
}

function handleProductUpdated() {
  editingProduct.value = null
  isFormModalOpen.value = false
  loadProducts()
}

function handleProductDeleted() {
  loadProducts()
}

function handlePageChange(page: number) {
  currentPage.value = page
  loadProducts()
}

function openCreateModal() {
  editingProduct.value = null
  isFormModalOpen.value = true
}

onMounted(() => {
  loadProducts()
})
</script>

<template>
  <UDashboardPanel id="products">
    <template #header>
      <UDashboardNavbar title="商品管理" :ui="{ right: 'gap-3' }">
        <template #leading>
          <UDashboardSidebarCollapse />
        </template>
      </UDashboardNavbar>
    </template>

    <template #body>
      <div class="p-6">
        <div class="flex items-center justify-between mb-6">
          <h2 class="text-lg font-semibold">商品列表</h2>
          <UButton
            color="primary"
            icon="i-lucide-plus"
            @click="openCreateModal"
          >
            添加商品
          </UButton>
        </div>

        <div v-if="isLoading" class="flex items-center justify-center py-12">
          <div class="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin" />
        </div>

        <ProductList
          v-else-if="products && products.length > 0"
          :products="products"
          :total="total"
          :page="currentPage"
          :page-size="pageSize"
          :current-admin-phone="authStore.user?.phone || ''"
          @view-detail="handleViewDetail"
          @updated="handleEdit"
          @deleted="handleProductDeleted"
          @page-change="handlePageChange"
        />

        <div
          v-else
          class="flex flex-col items-center justify-center py-12 text-default-500"
        >
          <UIcon name="i-lucide-package" class="size-12 mb-4" />
          <p>暂无商品，请添加商品</p>
        </div>
      </div>
    </template>
  </UDashboardPanel>

  <ProductFormModal
    v-model:open="isFormModalOpen"
    :product="editingProduct"
    @created="handleProductUpdated"
    @updated="handleProductUpdated"
  />

  <ProductDetailModal
    v-model:open="isDetailModalOpen"
    :product="selectedProduct"
    :current-admin-phone="authStore.user?.phone || ''"
    @updated="() => { isDetailModalOpen.value = false; isFormModalOpen.value = true; editingProduct.value = selectedProduct.value }"
    @deleted="handleProductDeleted"
  />
</template>
