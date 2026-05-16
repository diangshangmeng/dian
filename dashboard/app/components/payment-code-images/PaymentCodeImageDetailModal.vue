<script setup lang="ts">
import type { PaymentCodeImage } from '~/types'

const props = withDefaults(defineProps<{
  open: boolean
  image: PaymentCodeImage | null
  mode: 'view' | 'edit'
}>(), {
  mode: 'view'
})

const emit = defineEmits<{
  'update:open': [value: boolean]
  'saved': []
  'deleted': []
}>()

const { updatePaymentCodeImage, deletePaymentCodeImage } = useAdminApi()
const toast = useToast()
const { handleError } = useErrorHandler()

const isEditing = ref(false)
const editCompanyName = ref('')
const isSaving = ref(false)
const isDeleting = ref(false)

const runtimeConfig = useRuntimeConfig()
const apiBase = (runtimeConfig.public as any).apiBase || 'http://localhost:8080'

function getImageUrl(path: string) {
  if (path.startsWith('http')) return path
  return `${apiBase}${path}`
}

function formatSize(bytes: number): string {
  if (bytes === 0) return '0 Bytes'
  const k = 1024
  const sizes = ['Bytes', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i]
}

function formatDate(dateStr: string): string {
  return new Date(dateStr).toLocaleString('zh-CN')
}

watch(() => props.open, (newOpen) => {
  if (newOpen) {
    isEditing.value = props.mode === 'edit'
    if (props.image) {
      editCompanyName.value = props.image.CompanyName
    }
  }
})

watch(() => props.image, (newImage) => {
  if (newImage) {
    editCompanyName.value = newImage.CompanyName
  }
})

function handleClose() {
  emit('update:open', false)
}

function handleStartEdit() {
  isEditing.value = true
  if (props.image) {
    editCompanyName.value = props.image.CompanyName
  }
}

async function handleSave() {
  if (!props.image) return
  if (!editCompanyName.value.trim()) {
    toast.add({
      title: '请填写公司名称',
      description: '公司名称不能为空',
      color: 'warning',
      icon: 'i-lucide-alert-triangle'
    })
    return
  }

  isSaving.value = true
  try {
    await updatePaymentCodeImage(props.image.ID, {
      company_name: editCompanyName.value.trim()
    })
    toast.add({
      title: '保存成功',
      description: '付款码图片信息已更新',
      color: 'success',
      icon: 'i-lucide-check'
    })
    isEditing.value = false
    emit('saved')
  } catch (error) {
    handleError(error)
  } finally {
    isSaving.value = false
  }
}

function handleCancelEdit() {
  isEditing.value = false
  if (props.image) {
    editCompanyName.value = props.image.CompanyName
  }
}

async function handleDelete() {
  if (!props.image) return
  if (!confirm('确定要删除这张付款码图片吗？')) {
    return
  }

  isDeleting.value = true
  try {
    await deletePaymentCodeImage(props.image.ID)
    toast.add({
      title: '删除成功',
      description: '付款码图片已删除',
      color: 'success',
      icon: 'i-lucide-check'
    })
    emit('deleted')
    emit('update:open', false)
  } catch (error) {
    handleError(error)
  } finally {
    isDeleting.value = false
  }
}
</script>

<template>
  <UModal
    :open="open"
    :title="isEditing ? '编辑付款码图片' : '付款码图片详情'"
    class="max-w-2xl"
    @update:open="emit('update:open', $event)"
  >
    <template #body>
      <div v-if="image" class="space-y-6">
        <div class="bg-elevated rounded-lg p-4 space-y-4">
          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">图片ID</div>
              <div class="font-medium">#{{ image.ID }}</div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">文件大小</div>
              <div class="font-medium">{{ formatSize(image.Size) }}</div>
            </div>
          </div>

          <div>
            <div class="text-sm text-muted mb-1">公司名称</div>
            <div v-if="!isEditing" class="font-semibold">{{ image.CompanyName }}</div>
            <UInput
              v-else
              v-model="editCompanyName"
              placeholder="请输入公司名称"
              :disabled="isSaving"
            />
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">上传时间</div>
              <div class="font-medium text-sm">{{ formatDate(image.CreatedAt) }}</div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">更新时间</div>
              <div class="font-medium text-sm">{{ formatDate(image.UpdatedAt) }}</div>
            </div>
          </div>
        </div>

        <div>
          <div class="text-sm text-muted mb-2">图片预览</div>
          <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
            <img
              :src="getImageUrl(image.Path)"
              :alt="image.CompanyName"
              class="w-full h-auto object-contain"
            />
          </div>
        </div>
      </div>
    </template>

    <template #footer>
      <div v-if="image" class="flex justify-end gap-3">
        <UButton
          v-if="isEditing"
          variant="subtle"
          color="neutral"
          @click="handleCancelEdit"
          :disabled="isSaving"
        >
          取消
        </UButton>
        <UButton
          v-else
          variant="subtle"
          color="neutral"
          @click="handleClose"
        >
          关闭
        </UButton>
        <UButton
          v-if="isEditing"
          color="primary"
          @click="handleSave"
          :loading="isSaving"
        >
          保存
        </UButton>
        <UButton
          v-else
          color="warning"
          @click="handleStartEdit"
        >
          编辑
        </UButton>
        <UButton
          color="error"
          @click="handleDelete"
          :loading="isDeleting"
        >
          删除
        </UButton>
      </div>
    </template>
  </UModal>
</template>
