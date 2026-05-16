<script setup lang="ts">
import type { Product, ProductImage } from '~/types'
import { PRODUCT_STATUS_NOT_LISTED, PRODUCT_STATUS_WAITING_PAYMENT, PRODUCT_STATUS_LOCKED, PRODUCT_STATUS_WAITING_CONFIRMATION, PRODUCT_STATUS_LABELS } from '~/utils'

const props = withDefaults(defineProps<{
  open: boolean
  product: Product | null
  currentAdminPhone: string
}>(), {
  currentAdminPhone: ''
})

const emit = defineEmits<{
  'update:open': [value: boolean]
  'updated': []
  'deleted': []
}>()

const { getProductImageDetail, deleteProduct, unlockProduct, onShelfProduct, offShelfProduct } = useAdminApi()
const toast = useToast()
const { handleError } = useErrorHandler()

const displayImage = ref<ProductImage | null>(null)
const paymentImage = ref<ProductImage | null>(null)
const loadingDisplayImage = ref(false)
const loadingPaymentImage = ref(false)

const runtimeConfig = useRuntimeConfig()
const apiBase = (runtimeConfig.public as any).apiBase || 'http://localhost:8080'

const isOwner = computed(() => {
  if (!props.product) return false
  return props.product.OwnerPhone === props.currentAdminPhone
})

const displayImageUrl = computed(() => {
  if (!props.product) return null
  if (props.product.DisplayImageURL) {
    return getFullImageUrl(props.product.DisplayImageURL)
  }
  return null
})

const paymentImageUrl = computed(() => {
  if (!props.product) return null
  if (props.product.PaymentImageURL) {
    return getFullImageUrl(props.product.PaymentImageURL)
  }
  return null
})

function getFullImageUrl(path: string): string {
  if (path.startsWith('http')) return path
  return `${apiBase}${path}`
}

watch(() => props.product, async (newProduct) => {
  if (newProduct) {
    if (newProduct.DisplayImageURL) {
      displayImage.value = null
      loadingDisplayImage.value = false
    } else {
      await Promise.all([
        fetchDisplayImage(newProduct.DisplayImageID),
        fetchPaymentImage(newProduct.PaymentImageID)
      ])
    }
  }
}, { immediate: true })

async function fetchDisplayImage(imageId: number) {
  if (!imageId) {
    displayImage.value = null
    return
  }
  
  loadingDisplayImage.value = true
  try {
    const result = await getProductImageDetail(imageId)
    displayImage.value = result as ProductImage
  } catch (error) {
    console.error('获取展示图片失败:', error)
    displayImage.value = null
  } finally {
    loadingDisplayImage.value = false
  }
}

async function fetchPaymentImage(imageId: number) {
  if (!imageId) {
    paymentImage.value = null
    return
  }
  
  loadingPaymentImage.value = true
  try {
    const result = await getProductImageDetail(imageId)
    paymentImage.value = result as ProductImage
  } catch (error) {
    console.error('获取付款码失败:', error)
    paymentImage.value = null
  } finally {
    loadingPaymentImage.value = false
  }
}

function formatPrice(price: number): string {
  return (price / 100).toFixed(2) + '元'
}

function formatDate(dateStr: string): string {
  return new Date(dateStr).toLocaleString('zh-CN')
}

function handleClose() {
  emit('update:open', false)
}

function handleEdit() {
  emit('updated')
  emit('update:open', false)
}

async function handleDelete() {
  if (!props.product) return
  
  if (!confirm('确定要删除这个商品吗？')) {
    return
  }
  
  try {
    await deleteProduct(props.product.ID)
    toast.add({
      title: '删除成功',
      description: '商品已删除',
      color: 'success'
    })
    emit('deleted')
    emit('update:open', false)
  } catch (error) {
    handleError(error)
  }
}

async function handleUnlock() {
  if (!props.product) return
  
  if (!confirm('确定要解锁这个商品吗？')) {
    return
  }
  
  try {
    await unlockProduct(props.product.ID)
    toast.add({
      title: '解锁成功',
      description: '商品已解锁',
      color: 'success'
    })
    emit('deleted')
    emit('update:open', false)
  } catch (error) {
    handleError(error)
  }
}

async function handleOnShelf() {
  if (!props.product) return
  
  if (!confirm('确定要上架这个商品吗？')) {
    return
  }
  
  try {
    await onShelfProduct(props.product.ID)
    toast.add({
      title: '上架成功',
      description: '商品已上架',
      color: 'success'
    })
    emit('deleted')
    emit('update:open', false)
  } catch (error) {
    handleError(error)
  }
}

async function handleOffShelf() {
  if (!props.product) return
  
  if (!confirm('确定要下架这个商品吗？')) {
    return
  }
  
  try {
    await offShelfProduct(props.product.ID)
    toast.add({
      title: '下架成功',
      description: '商品已下架',
      color: 'success'
    })
    emit('deleted')
    emit('update:open', false)
  } catch (error) {
    handleError(error)
  }
}
</script>

<template>
  <UModal
    :open="open"
    title="商品详情"
    class="max-w-2xl"
    @update:open="emit('update:open', $event)"
  >
    <template #body>
      <div v-if="product" class="space-y-6">
        <div class="bg-elevated rounded-lg p-4 space-y-4">
          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">商品ID</div>
              <div class="font-medium">#{{ product.ID }}</div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">价格</div>
              <div class="font-semibold text-lg text-success">
                {{ formatPrice(product.Price) }}
              </div>
            </div>
          </div>

          <div>
            <div class="text-sm text-muted mb-1">商品标题</div>
            <div class="font-semibold">{{ product.Title }}</div>
          </div>

          <div>
            <div class="text-sm text-muted mb-1">商品描述</div>
            <div class="text-sm whitespace-pre-wrap">{{ product.Description || '暂无描述' }}</div>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">商品状态</div>
              <div class="font-medium">
                {{ PRODUCT_STATUS_LABELS[product.Status] || '未知状态' }}
              </div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">所有人电话</div>
              <div class="font-mono">{{ product.OwnerPhone }}</div>
            </div>
          </div>
          
          <div v-if="product.OrderTime" class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">下单时间</div>
              <div class="font-medium text-sm">
                {{ formatDate(product.OrderTime) }}
              </div>
            </div>
            <div v-if="product.PayTime">
              <div class="text-sm text-muted mb-1">支付时间</div>
              <div class="font-medium text-sm">
                {{ formatDate(product.PayTime) }}
              </div>
            </div>
          </div>
          
          <div v-if="product.LockReason">
            <div class="text-sm text-muted mb-1">锁定原因</div>
            <div class="text-sm whitespace-pre-wrap text-error">{{ product.LockReason }}</div>
          </div>
          
          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">创建时间</div>
              <div class="font-medium text-sm">
                {{ formatDate(product.CreatedAt) }}
              </div>
            </div>
          </div>
        </div>

        <div class="grid grid-cols-2 gap-4">
          <div>
            <div class="text-sm text-muted mb-2">展示图片</div>
            <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
              <div v-if="loadingDisplayImage" class="flex items-center justify-center h-40">
                <UIcon name="i-lucide-loader-2" class="size-8 animate-spin text-muted" />
              </div>
              <img
                v-else-if="displayImageUrl"
                :src="displayImageUrl"
                alt="展示图片"
                class="w-full h-auto object-contain"
              >
              <img
                v-else-if="displayImage?.Path"
                :src="displayImage.Path"
                alt="展示图片"
                class="w-full h-auto object-contain"
              >
              <div v-else class="flex items-center justify-center h-40 text-muted">
                <UIcon name="i-lucide-image-off" class="size-8" />
                <span class="ml-2">暂无图片</span>
              </div>
            </div>
            <div v-if="product?.DisplayImageURL" class="mt-2 text-xs text-muted truncate">
              URL: {{ product.DisplayImageURL }}
            </div>
          </div>

          <div>
            <div class="text-sm text-muted mb-2">付款码</div>
            <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
              <div v-if="loadingPaymentImage" class="flex items-center justify-center h-40">
                <UIcon name="i-lucide-loader-2" class="size-8 animate-spin text-muted" />
              </div>
              <img
                v-else-if="paymentImageUrl"
                :src="paymentImageUrl"
                alt="付款码"
                class="w-full h-auto object-contain"
              >
              <img
                v-else-if="paymentImage?.Path"
                :src="paymentImage.Path"
                alt="付款码"
                class="w-full h-auto object-contain"
              >
              <div v-else class="flex items-center justify-center h-40 text-muted">
                <UIcon name="i-lucide-image-off" class="size-8" />
                <span class="ml-2">暂无付款码</span>
              </div>
            </div>
            <div v-if="product?.PaymentImageURL" class="mt-2 text-xs text-muted truncate">
              URL: {{ product.PaymentImageURL }}
            </div>
          </div>
        </div>
      </div>
    </template>

    <template #footer>
      <div class="flex justify-end gap-3">
        <UButton variant="subtle" color="neutral" @click="handleClose">
          关闭
        </UButton>
        <UButton
          v-if="product?.Status === PRODUCT_STATUS_NOT_LISTED"
          color="success"
          @click="handleOnShelf"
        >
          上架
        </UButton>
        <UButton
          v-if="product?.Status === PRODUCT_STATUS_LOCKED"
          color="info"
          @click="handleUnlock"
        >
          解锁
        </UButton>
        <UButton
          v-if="isOwner && (product?.Status === PRODUCT_STATUS_WAITING_PAYMENT || product?.Status === PRODUCT_STATUS_WAITING_CONFIRMATION)"
          color="warning"
          @click="handleOffShelf"
        >
          下架
        </UButton>
        <UButton
          color="warning"
          @click="handleEdit"
        >
          编辑
        </UButton>
        <UButton
          v-if="isOwner"
          color="error"
          @click="handleDelete"
        >
          删除
        </UButton>
      </div>
    </template>
  </UModal>
</template>
