<script setup lang="ts">
import type { PaymentCodeImage } from '~/types'

const props = withDefaults(defineProps<{
  open: boolean
}>(), {})

const emit = defineEmits<{
  'update:open': [value: boolean]
  'selected': [image: PaymentCodeImage]
  'cancel': []
}>()

const { getPaymentCodeImageList } = useAdminApi()
const { handleError } = useErrorHandler()

const images = ref<PaymentCodeImage[]>([])
const loading = ref(false)
const selectedImage = ref<PaymentCodeImage | null>(null)
const currentPage = ref(1)
const pageSize = ref(20)
const total = ref(0)

const runtimeConfig = useRuntimeConfig()
const apiBase = (runtimeConfig.public as any).apiBase || 'http://localhost:8080'

function getImageUrl(path: string) {
  if (path.startsWith('http')) return path
  return `${apiBase}${path}`
}

async function fetchImages() {
  loading.value = true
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
    loading.value = false
  }
}

function handleSelect(image: PaymentCodeImage) {
  selectedImage.value = image
}

function handleConfirm() {
  if (selectedImage.value) {
    emit('selected', selectedImage.value)
    emit('update:open', false)
  }
}

function handleClose() {
  emit('update:open', false)
  emit('cancel')
}

watch(() => props.open, async (isOpen) => {
  if (isOpen) {
    selectedImage.value = null
    currentPage.value = 1
    await fetchImages()
  }
})
</script>

<template>
  <UModal
    :open="open"
    title="选择付款码图片"
    class="max-w-4xl"
    @update:open="emit('update:open', $event)"
  >
    <template #body>
      <div class="space-y-4">
        <div v-if="loading" class="flex items-center justify-center h-64">
          <UIcon name="i-lucide-loader-2" class="size-8 animate-spin text-muted" />
          <span class="ml-2 text-muted">加载中...</span>
        </div>
        
        <div v-else-if="images.length === 0" class="flex flex-col items-center justify-center h-64 text-muted">
          <UIcon name="i-lucide-image-off" class="size-12 mb-2" />
          <p>暂无可用的付款码图片</p>
        </div>
        
        <div v-else class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
          <div
            v-for="image in images"
            :key="image.ID"
            class="relative bg-muted rounded-lg overflow-hidden aspect-square cursor-pointer transition-all hover:ring-2 hover:ring-primary"
            :class="{
              'ring-2 ring-primary': selectedImage?.ID === image.ID
            }"
            @click="handleSelect(image)"
          >
            <img
              :src="getImageUrl(image.Path)"
              :alt="image.CompanyName"
              class="w-full h-full object-cover"
            >
            
            <div
              v-if="selectedImage?.ID === image.ID"
              class="absolute inset-0 bg-primary/20 flex items-center justify-center"
            >
              <div class="bg-primary text-white rounded-full p-2">
                <UIcon name="i-lucide-check" class="size-6" />
              </div>
            </div>
            
            <div class="absolute bottom-0 left-0 right-0 bg-gradient-to-t from-black/70 to-transparent p-2">
              <p class="text-white text-xs truncate">{{ image.CompanyName }}</p>
            </div>
          </div>
        </div>
      </div>
    </template>

    <template #footer>
      <div class="flex justify-between items-center">
        <div class="text-sm text-muted">
          共 {{ total }} 张付款码图片
        </div>
        <div class="flex gap-3">
          <UButton variant="subtle" color="neutral" @click="handleClose">
            取消
          </UButton>
          <UButton
            color="primary"
            :disabled="!selectedImage"
            @click="handleConfirm"
          >
            确认选择
          </UButton>
        </div>
      </div>
    </template>
  </UModal>
</template>
