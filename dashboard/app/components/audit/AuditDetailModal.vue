<script setup lang="ts">
import * as z from 'zod'
import type { FormSubmitEvent } from '@nuxt/ui'
import type { Merchant } from '~/types'
import { getCityName } from '~/utils/city'

const props = withDefaults(defineProps<{
  merchant: Merchant | null
  open: boolean
}>(), {
  merchant: null,
  open: false
})

const emit = defineEmits<{
  'update:open': [value: boolean]
  approved: [merchantId: number]
  rejected: [merchantId: number, reason: string]
}>()

const config = useRuntimeConfig()
const rejectReason = ref('')
const isSubmitting = ref(false)
const previewImage = ref<string | null>(null)

const rejectSchema = z.object({
  rejectReason: z.string().min(5, '驳回原因至少5个字符')
})

type RejectSchema = z.output<typeof rejectSchema>

const showRejectForm = ref(false)

watch(() => props.open, (newVal) => {
  if (newVal) {
    rejectReason.value = ''
    showRejectForm.value = false
  }
})

function handleApprove() {
  if (props.merchant) {
    emit('approved', props.merchant.ID)
  }
}

function handleShowReject() {
  showRejectForm.value = true
}

function handleHideReject() {
  showRejectForm.value = false
}

async function handleReject(event: FormSubmitEvent<RejectSchema>) {
  if (!props.merchant) return

  isSubmitting.value = true
  try {
    emit('rejected', props.merchant.ID, event.data.rejectReason)
  } finally {
    isSubmitting.value = false
  }
}

function handleClose() {
  emit('update:open', false)
}

function handleImageClick(url: string) {
  previewImage.value = url
}

function getImageUrl(path: string) {
  if (!path) return ''
  return `${config.public.apiBase}${path}`
}
</script>

<template>
  <UModal
    :open="open"
    title="商家认证详情"
    :close="false"
    class="max-w-5xl"
    @update:open="(val) => emit('update:open', val)"
  >

    <template #body>
      <div v-if="merchant" class="space-y-6">
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          <div class="space-y-1">
            <span class="text-sm text-default-500">用户ID</span>
            <p class="font-medium">{{ merchant.ID }}</p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-default-500">手机号</span>
            <p class="font-medium">{{ merchant.Phone }}</p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-default-500">城市</span>
            <p class="font-medium">{{ getCityName(merchant.CityID) }}</p>
          </div>
          <div class="space-y-1">
            <span class="text-sm text-default-500">提交时间</span>
            <p class="font-medium">
              {{ new Date(merchant.CreatedAt).toLocaleString('zh-CN') }}
            </p>
          </div>
        </div>

        <USeparator />

        <div class="space-y-4">
          <h3 class="font-semibold text-lg">认证材料</h3>

          <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <div class="space-y-2">
              <span class="text-sm text-default-500">身份证正面</span>
              <div
                class="border border-default rounded-lg overflow-hidden cursor-pointer hover:border-primary transition-colors"
                @click="handleImageClick(getImageUrl(merchant.IDCardFront))"
              >
                <img
                  :src="getImageUrl(merchant.IDCardFront)"
                  alt="身份证正面"
                  class="w-full h-auto object-cover"
                />
                <div class="p-2 bg-default/5 text-center">
                  <span class="text-xs text-primary">查看大图</span>
                </div>
              </div>
            </div>

            <div class="space-y-2">
              <span class="text-sm text-default-500">身份证背面</span>
              <div
                class="border border-default rounded-lg overflow-hidden cursor-pointer hover:border-primary transition-colors"
                @click="handleImageClick(getImageUrl(merchant.IDCardBack))"
              >
                <img
                  :src="getImageUrl(merchant.IDCardBack)"
                  alt="身份证背面"
                  class="w-full h-auto object-cover"
                />
                <div class="p-2 bg-default/5 text-center">
                  <span class="text-xs text-primary">查看大图</span>
                </div>
              </div>
            </div>

            <div class="space-y-2">
              <span class="text-sm text-default-500">营业执照</span>
              <div
                class="border border-default rounded-lg overflow-hidden cursor-pointer hover:border-primary transition-colors"
                @click="handleImageClick(getImageUrl(merchant.BusinessLicense))"
              >
                <img
                  :src="getImageUrl(merchant.BusinessLicense)"
                  alt="营业执照"
                  class="w-full h-auto object-cover"
                />
                <div class="p-2 bg-default/5 text-center">
                  <span class="text-xs text-primary">查看大图</span>
                </div>
              </div>
            </div>

            <div class="space-y-2">
              <span class="text-sm text-default-500">收款码</span>
              <div
                class="border border-default rounded-lg overflow-hidden cursor-pointer hover:border-primary transition-colors"
                @click="handleImageClick(getImageUrl(merchant.PaymentCode))"
              >
                <img
                  :src="getImageUrl(merchant.PaymentCode)"
                  alt="收款码"
                  class="w-full h-auto object-cover"
                />
                <div class="p-2 bg-default/5 text-center">
                  <span class="text-xs text-primary">查看大图</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <USeparator />
        <div v-if="!showRejectForm" class="flex justify-end gap-3">
          <UButton
            label="驳回认证"
            color="error"
            @click="handleShowReject"
          />
          <UButton
            label="通过认证"
            color="success"
            @click="handleApprove"
            :loading="isSubmitting"
          />
        </div>
        <UForm
          v-if="showRejectForm"
          :schema="rejectSchema"
          :state="{ rejectReason }"
          class="space-y-4"
          @submit="handleReject"
        >
          <UFormField
            label="驳回原因"
            name="rejectReason"
            required
          >
            <UTextarea
              v-model="rejectReason"
              placeholder="请输入驳回原因..."
              :rows="3"
              class="w-full"
            />
          </UFormField>

          <div class="flex justify-end gap-3">
            <UButton
              label="确认驳回"
              color="error"
              type="submit"
              :loading="isSubmitting"
              />
              <UButton
            label="关闭"
            color="neutral"
            variant="outline"
            @click="handleHideReject"
          />
            </div>
          </UForm>

        <div class="flex justify-end">
          <UButton
            label="取消"
            color="neutral"
            variant="outline"
            @click="handleClose"
          />
        </div>
      </div>
    </template>
  </UModal>

  <!-- 图片预览模态框 -->
  <UModal
    :open="!!previewImage"
    class="max-w-4xl"
    :close-button="true"
    @update:open="(val) => { if (!val) previewImage = null }"
  >
    <template #body>
      <img
        v-if="previewImage"
        :src="previewImage"
        alt="大图预览"
        class="w-full h-auto"
      />
    </template>
  </UModal>
</template>
