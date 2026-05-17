<script setup lang="ts">
import type { User } from '~/types/user'
import { USER_STATUS_BANNED } from '~/types/user'

const props = defineProps<{
  open: boolean
  user: User | null
  action: 'disable' | 'enable'
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'confirm': [user: User]
}>()

const toast = useToast()
const { banUser, unbanUser } = useAdminApi()
const { handleError } = useErrorHandler()

const isLoading = ref(false)

const isDisable = computed(() => props.action === 'disable')

const title = computed(() => isDisable.value ? '封禁用户' : '解封用户')

const description = computed(() => {
  if (!props.user) return ''
  if (isDisable.value) {
    return `确定要封禁用户 ${props.user.phone} 吗？封禁后该用户将无法登录和使用APP。`
  }
  return `确定要解封用户 ${props.user.phone} 吗？解封后该用户将恢复登录功能。`
})

async function handleConfirm() {
  if (!props.user) return

  isLoading.value = true
  try {
    if (isDisable.value) {
      await banUser(props.user.id)
      toast.add({
        title: '封禁成功',
        description: '用户已被封禁',
        color: 'success'
      })
    } else {
      await unbanUser(props.user.id)
      toast.add({
        title: '解封成功',
        description: '用户已恢复',
        color: 'success'
      })
    }
    
    emit('confirm', props.user)
    emit('update:open', false)
  } catch (error) {
    handleError(error)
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
            用户ID
          </div>
          <div class="font-medium">
            #{{ user?.id }}
          </div>
        </div>
        <div class="flex-1">
          <div class="text-sm text-muted">
            手机号
          </div>
          <div class="font-mono font-medium">
            {{ user?.phone }}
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
          确认{{ isDisable ? '封禁' : '解封' }}
        </UButton>
      </div>
    </div>
  </UModal>
</template>
