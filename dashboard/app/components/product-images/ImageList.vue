<script setup lang="ts">
import type { ProductImage } from '~/types'

const toast = useToast()
const { deleteProductImage } = useAdminApi()
const { handleError } = useErrorHandler()

const props = defineProps<{
  images: ProductImage[]
  selectedIds: number[]
}>()

const emit = defineEmits<{
  'view-detail': [image: ProductImage]
  'updated': []
  'deleted': []
}>()

const runtimeConfig = useRuntimeConfig()
const apiBase = (runtimeConfig.public as any).apiBase || 'http://localhost:8080'

function getImageUrl(path: string) {
  if (path.startsWith('http')) return path
  return `${apiBase}${path}`
}

async function handleDelete(image: ProductImage) {
  if (image.IsUsed) {
    toast.add({
      title: '无法删除',
      description: '已使用的图片不能删除',
      color: 'warning',
      icon: 'i-lucide-alert-triangle'
    })
    return
  }

  if (confirm('确定要删除这张图片吗？')) {
    try {
      await deleteProductImage(image.ID)
      toast.add({
        title: '删除成功',
        description: '图片已删除',
        color: 'success',
        icon: 'i-lucide-check'
      })
      emit('deleted')
    } catch (error) {
      handleError(error)
    }
  }
}
</script>

<template>
  <div>
    <div class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 xl:grid-cols-6 gap-4">
      <div
        v-for="image in images"
        :key="image.ID"
        class="group relative bg-muted rounded-lg overflow-hidden aspect-square"
      >
        <img
          :src="getImageUrl(image.Path)"
          :alt="image.Name"
          class="w-full h-full object-cover"
          @click="emit('view-detail', image)"
        >

        <div class="absolute inset-0 bg-black/50 opacity-0 group-hover:opacity-100 transition-opacity flex flex-col justify-end p-3">
          <div class="flex gap-2 mt-2 justify-center">
            <UButton
              v-if="!image.IsUsed"
              size="sm"
              color="error"
              variant="solid"
              @click="handleDelete(image)"
            >
              删除
            </UButton>
          </div>
        </div>

        <div
          v-if="image.IsUsed"
          class="absolute top-2 right-2 bg-green-500 text-white text-xs px-2 py-1 rounded-full"
        >
          已使用
        </div>
      </div>
    </div>
  </div>
</template>
