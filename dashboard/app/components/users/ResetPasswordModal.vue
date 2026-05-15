<script setup lang="ts">
import type { User } from '~/types/user'

const props = defineProps<{
  open: boolean
  user: User | null
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'success': [defaultPassword: string]
}>()

const isLoading = ref(false)
const defaultPassword = ref('')
const isCopied = ref(false)

async function handleReset() {
  if (!props.user) return

  isLoading.value = true
  try {
    const response = await $fetch<{
      success: boolean
      data: {
        userId: number
        defaultPassword: string
      }
    }>('/api/users', {
      method: 'PATCH',
      body: {
        id: props.user.id,
        action: 'resetPassword'
      }
    })

    defaultPassword.value = response.data.defaultPassword
    emit('success', response.data.defaultPassword)
  } catch (error) {
    console.error('重置密码失败:', error)
  } finally {
    isLoading.value = false
  }
}

async function copyPassword() {
  if (!defaultPassword.value) return

  try {
    await navigator.clipboard.writeText(defaultPassword.value)
    isCopied.value = true
    setTimeout(() => {
      isCopied.value = false
    }, 2000)
  } catch (error) {
    console.error('复制失败:', error)
  }
}

watch(() => props.open, (newVal) => {
  if (newVal) {
    isLoading.value = false
    defaultPassword.value = ''
    isCopied.value = false
  }
})
</script>

<template>
  <UModal
    :open="open"
    title="重置密码"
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

      <div v-if="defaultPassword" class="mb-4">
        <label class="text-sm text-muted mb-2 block">默认密码</label>
        <div class="flex gap-2">
          <UInput
            :model-value="defaultPassword"
            readonly
            class="flex-1 font-mono"
          />
          <UButton
            :icon="isCopied ? 'i-lucide-check' : 'i-lucide-copy'"
            :color="isCopied ? 'success' : 'neutral'"
            variant="outline"
            @click="copyPassword"
          >
            {{ isCopied ? '已复制' : '复制' }}
          </UButton>
        </div>
        <p class="text-xs text-muted mt-2">
          请将此密码告知商家，并提醒其尽快修改密码。
        </p>
      </div>

      <p v-else class="text-sm text-muted mb-4">
        确定要重置商家 {{ user?.phone }} 的密码吗？重置后系统将生成新的默认密码。
      </p>

      <div class="flex justify-end gap-3">
        <UButton
          color="neutral"
          variant="outline"
          @click="emit('update:open', false)"
        >
          {{ defaultPassword ? '关闭' : '取消' }}
        </UButton>
        <UButton
          v-if="!defaultPassword"
          color="primary"
          :loading="isLoading"
          @click="handleReset"
        >
          重置密码
        </UButton>
      </div>
    </div>
  </UModal>
</template>
