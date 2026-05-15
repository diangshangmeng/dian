<script setup lang="ts">
import type { User } from '~/types/user'

const props = defineProps<{
  open: boolean
  user: User | null
  action: 'disable' | 'enable'
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'confirm': [user: User]
}>()

const isLoading = ref(false)

const isDisable = computed(() => props.action === 'disable')

const title = computed(() => isDisable.value ? '禁用商家' : '启用商家')

const description = computed(() => {
  if (!props.user) return ''
  if (isDisable.value) {
    return `确定要禁用商家 ${props.user.phone} 吗？禁用后该商家将无法登录系统。`
  }
  return `确定要启用商家 ${props.user.phone} 吗？启用后该商家将恢复登录功能。`
})

async function handleConfirm() {
  if (!props.user) return

  isLoading.value = true
  try {
    await $fetch('/api/users', {
      method: 'PATCH',
      body: {
        id: props.user.id,
        action: 'toggleStatus'
      }
    })

    emit('confirm', props.user)
    emit('update:open', false)
  } catch (error) {
    console.error('操作失败:', error)
  } finally {
    isLoading.value = false
  }
}

watch(() => props.open, (newVal) => {
  if (newVal) {
    isLoading.value = false
  }
})
</script>

<template>
  <UModal
    :open="open"
    :title="title"
    @update:open="emit('update:open', $event)"
  >
    <div class="p-4">
      <div class="flex gap-3 p-4 bg-muted/50 rounded-lg mb-4">
        <div class="flex-1">
          <div class="text-sm text-muted">
            手机号
          </div>
          <div class="font-medium">
            {{ user?.phone }}
          </div>
        </div>
        <div class="flex-1">
          <div class="text-sm text-muted">
            所在地区
          </div>
          <div class="font-medium">
            {{ user?.region }}
          </div>
        </div>
      </div>

      <p class="text-sm text-muted mb-6">
        {{ description }}
      </p>

      <div class="flex justify-end gap-3">
        <UButton
          color="neutral"
          variant="outline"
          @click="emit('update:open', false)"
        >
          取消
        </UButton>
        <UButton
          :color="isDisable ? 'error' : 'success'"
          :loading="isLoading"
          @click="handleConfirm"
        >
          确认{{ isDisable ? '禁用' : '启用' }}
        </UButton>
      </div>
    </div>
  </UModal>
</template>
