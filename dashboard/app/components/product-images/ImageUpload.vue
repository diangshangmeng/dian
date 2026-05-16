<script setup lang="ts">
const toast = useToast()
const { batchUploadImages } = useAdminApi()
const { handleError } = useErrorHandler()

const fileInput = ref<HTMLInputElement | null>(null)
const isUploading = ref(false)
const selectedFiles = ref<File[]>([])
const previews = ref<string[]>([])

const emit = defineEmits<{
  uploaded: []
}>()

function onFileSelect(event: Event) {
  const input = event.target as HTMLInputElement
  if (input.files && input.files.length > 0) {
    const files = Array.from(input.files)
    if (files.length > 20) {
      toast.add({
        title: '错误',
        description: '最多只能上传 20 张图片',
        color: 'error',
        icon: 'i-lucide-alert-circle'
      })
      return
    }
    
    selectedFiles.value = files
    previews.value = files.map(file => URL.createObjectURL(file))
  }
}

function onDrop(event: DragEvent) {
  event.preventDefault()
  if (event.dataTransfer && event.dataTransfer.files.length > 0) {
    const files = Array.from(event.dataTransfer.files)
    if (files.length > 20) {
      toast.add({
        title: '错误',
        description: '最多只能上传 20 张图片',
        color: 'error',
        icon: 'i-lucide-alert-circle'
      })
      return
    }
    
    selectedFiles.value = files
    previews.value = files.map(file => URL.createObjectURL(file))
  }
}

function onDragOver(event: DragEvent) {
  event.preventDefault()
}

function clearFiles() {
  selectedFiles.value = []
  previews.value = []
}

async function uploadFiles() {
  if (selectedFiles.value.length === 0) return
  
  isUploading.value = true
  try {
    const formData = new FormData()
    selectedFiles.value.forEach(file => {
      formData.append('images', file)
    })
    
    const response = await batchUploadImages(formData)
    toast.add({
      title: '上传成功',
      description: `成功上传 ${response.success_count} 张图片`,
      color: 'success',
      icon: 'i-lucide-check'
    })
    clearFiles()
    emit('uploaded')
  } catch (error) {
    handleError(error)
  } finally {
    isUploading.value = false
  }
}
</script>

<template>
  <div class="bg-muted/30 rounded-lg p-6">
    <h3 class="text-lg font-semibold mb-4">上传图片</h3>
    
    <!-- 图片预览 -->
    <div
      v-if="previews.length > 0"
      class="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4 mb-4"
    >
      <div
        v-for="(preview, index) in previews"
        :key="index"
        class="relative aspect-square bg-muted rounded-lg overflow-hidden"
      >
        <img :src="preview" class="w-full h-full object-cover" />
        <button
          @click.prevent.stop="selectedFiles.splice(index, 1); previews.splice(index, 1)"
          class="absolute top-2 right-2 bg-red-500 text-white rounded-full p-1 hover:bg-red-600"
        >
          <UIcon name="i-lucide-x" class="size-4" />
        </button>
      </div>
    </div>
    
    <!-- 上传区域 -->
    <div
      @drop="onDrop"
      @dragover="onDragOver"
      class="border-2 border-dashed border-muted rounded-lg p-8 text-center"
      :class="{ 'opacity-50 pointer-events-none': isUploading }"
    >
      <input
        ref="fileInput"
        type="file"
        accept="image/*"
        multiple
        class="hidden"
        @change="onFileSelect"
      >
      
      <UIcon name="i-lucide-upload-cloud" class="size-12 mx-auto mb-4 text-muted" />
      <p class="mb-2 font-medium">拖拽图片到这里，或点击选择</p>
      <p class="text-sm text-muted mb-6">支持 JPG、PNG、GIF、WEBP，单张最大 2MB，最多 20 张</p>
      
      <div class="flex justify-center gap-3">
        <UButton
          color="primary"
          size="lg"
          @click="fileInput?.click()"
          :disabled="isUploading"
        >
          选择图片
        </UButton>
        <UButton
          v-if="selectedFiles.length > 0"
          color="neutral"
          size="lg"
          @click="clearFiles"
          :disabled="isUploading"
        >
          清除
        </UButton>
      </div>
    </div>
    
    <!-- 上传按钮 -->
    <div v-if="selectedFiles.length > 0" class="mt-4">
      <UButton
        color="primary"
        @click="uploadFiles"
        :loading="isUploading"
        class="w-full"
      >
        {{ isUploading ? '上传中...' : `上传 ${selectedFiles.length} 张图片` }}
      </UButton>
    </div>
  </div>
</template>