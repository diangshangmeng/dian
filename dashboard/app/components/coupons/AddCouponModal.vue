<script setup lang="ts">
import { ref } from 'vue'

const props = defineProps<{
  open: boolean
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  success: []
}>()

const code = ref('')
const originalPrice = ref<number | undefined>(undefined)
const isSubmitting = ref(false)

const formState = computed(() => ({
  code: code.value,
  originalPrice: originalPrice.value
}))

const validate = (state: { code: string; originalPrice: number | undefined }) => {
  const errors = []

  if (!state.code) {
    errors.push({ name: 'code', message: '券码不能为空' })
  }

  if (!state.originalPrice || state.originalPrice <= 0) {
    errors.push({ name: 'originalPrice', message: '面值必须是大于0的数字' })
  }

  return errors
}

const onSubmit = async () => {
  if (isSubmitting.value) return

  isSubmitting.value = true

  try {
    await $fetch('/api/coupons', {
      method: 'POST',
      body: {
        code: code.value,
        originalPrice: originalPrice.value
      }
    })

    useToast().add({
      title: '添加成功',
      description: '代金券已成功添加',
      color: 'success'
    })

    code.value = ''
    originalPrice.value = undefined
    emit('update:open', false)
    emit('success')
  } catch (error: any) {
    useToast().add({
      title: '添加失败',
      description: error.data?.message || '请稍后重试',
      color: 'error'
    })
  } finally {
    isSubmitting.value = false
  }
}

const onClose = () => {
  code.value = ''
  originalPrice.value = undefined
  emit('update:open', false)
}
</script>

<template>
  <UModal v-model:open="open" title="添加代金券" class="max-w-md">
    <UForm
      :state="formState"
      :validate="validate"
      @submit="onSubmit"
    >
      <div class="space-y-4">
        <UFormField label="券码" name="code" required>
          <UInput
            v-model="code"
            placeholder="请输入券码"
            class="w-full"
          />
        </UFormField>

        <UFormField label="面值" name="originalPrice" required>
          <UInput
            v-model="originalPrice"
            type="number"
            placeholder="请输入面值"
            class="w-full"
            :min="0"
          >
            <template #trailing>
              <span class="text-sm text-muted">元</span>
            </template>
          </UInput>
        </UFormField>
      </div>

      <div class="flex justify-end gap-3 mt-6">
        <UButton
          variant="subtle"
          color="neutral"
          @click="onClose"
        >
          取消
        </UButton>
        <UButton
          type="submit"
          :loading="isSubmitting"
          :disabled="!code || !originalPrice"
        >
          添加
        </UButton>
      </div>
    </UForm>

    <template #footer />
  </UModal>
</template>
