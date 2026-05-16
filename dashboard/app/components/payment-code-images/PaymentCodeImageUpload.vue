<script setup lang="ts">
const toast = useToast()
const { uploadPaymentCodeImage } = useAdminApi()
const { handleError } = useErrorHandler()

const fileInput = ref<HTMLInputElement | null>(null)
const isUploading = ref(false)
const selectedFile = ref<File | null>(null)
const preview = ref<string | null>(null)
const companyName = ref('')

const emit = defineEmits<{
  uploaded: []
}>()

function onFileSelect(event: Event) {
  const input = event.target as HTMLInputElement
  if (input.files && input.files.length > 0) {
    const file = input.files[0]
    if (file.size > 2 * 1024 * 1024) {
      toast.add({
        title: '文件过大',
        description: '单张图片最大 2MB',
        color: 'error',
        icon: 'i-lucide-alert-circle'
      })
      return
    }
    selectedFile.value = file
    preview.value = URL.createObjectURL(file)
  }
}

function onDrop(event: DragEvent) {
  event.preventDefault()
  if (event.dataTransfer && event.dataTransfer.files.length > 0) {
    const file = event.dataTransfer.files[0]
    if (file.size > 2 * 1024 * 1024) {
      toast.add({
        title: '文件过大',
        description: '单张图片最大 2MB',
        color: 'error',
        icon: 'i-lucide-alert-circle'
      })
      return
    }
    selectedFile.value = file
    preview.value = URL.createObjectURL(file)
  }
}

function onDragOver(event: DragEvent) {
  event.preventDefault()
}

function clearFile() {
  selectedFile.value = null
  preview.value = null
  companyName.value = ''
  if (fileInput.value) {
    fileInput.value.value = ''
  }
}

async function uploadFile() {
  if (!selectedFile.value) {
    toast.add({
      title: '请选择图片',
      description: '请先选择要上传的付款码图片',
      color: 'warning',
      icon: 'i-lucide-alert-triangle'
    })
    return
  }
  if (!companyName.value.trim()) {
    toast.add({
      title: '请填写公司名称',
      description: '请填写公司名称后再上传',
      color: 'warning',
      icon: 'i-lucide-alert-triangle'
    })
    return
  }

  isUploading.value = true
  try {
    const formData = new FormData()
    formData.append('image', selectedFile.value)
    formData.append('company_name', companyName.value.trim())

    await uploadPaymentCodeImage(formData)
    toast.add({
      title: '上传成功',
      description: '付款码图片已上传',
      color: 'success',
      icon: 'i-lucide-check'
    })
    clearFile()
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
    <h3 class="text-lg font-semibold mb-4">上传付款码图片</h3>

    <div class="space-y-4">
      <div>
        <label class="block text-sm font-medium mb-2">公司名称</label>
        <UInput
          v-model="companyName"
          placeholder="请输入公司名称"
          :disabled="isUploading"
        />
      </div>

      <div v-if="preview" class="relative aspect-video bg-muted rounded-lg overflow-hidden">
        <img :src="preview" class="w-full h-full object-contain" />
        <button
          @click="clearFile"
          class="absolute top-2 right-2 bg-red-500 text-white rounded-full p-1 hover:bg-red-600"
          :disabled="isUploading"
        >
          <UIcon name="i-lucide-x" class="size-4" />
        </button>
      </div>

      <div
        v-else
        @drop="onDrop"
        @dragover="onDragOver"
        class="border-2 border-dashed border-muted rounded-lg p-8 text-center"
        :class="{ 'opacity-50 pointer-events-none': isUploading }"
      >
        <input
          ref="fileInput"
          type="file"
          accept="image/*"
          class="hidden"
          @change="onFileSelect"
        />

        <UIcon name="i-lucide-upload-cloud" class="size-12 mx-auto mb-4 text-muted" />
        <p class="mb-2 font-medium">拖拽图片到这里，或点击选择</p>
        <p class="text-sm text-muted mb-6">支持 JPG、PNG、GIF、WEBP，单张最大 2MB</p>

        <UButton
          color="primary"
          size="lg"
          @click="fileInput?.click()"
          :disabled="isUploading"
        >
          选择图片
        </UButton>
      </div>

      <div v-if="selectedFile" class="flex gap-2">
        <UButton
          color="primary"
          @click="uploadFile"
          :loading="isUploading"
          class="flex-1"
        >
          {{ isUploading ? '上传中...' : '上传' }}
        </UButton>
        <UButton
          color="neutral"
          @click="clearFile"
          :disabled="isUploading"
        >
          取消
        </UButton>
      </div>
    </div>
  </div>
</template>
