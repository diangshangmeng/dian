<script setup lang="ts">
import { ref, watch, computed } from 'vue'
import type { User } from '~/types/user'
import {
  AUTH_STATUS_UNVERIFIED,
  AUTH_STATUS_PENDING,
  AUTH_STATUS_VERIFIED,
  AUTH_STATUS_REJECTED,
  AUTH_STATUS_LABELS
} from '~/types/user'

const props = defineProps<{
  open: boolean
  user?: User | null
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'updated': [user: User]
}>()

const { updateUser } = useAdminApi()

const cityId = ref<number | undefined>(undefined)
const status = ref<number | undefined>(undefined)
const authStatus = ref<number | undefined>(undefined)
const auditRemark = ref('')
const idCardFront = ref('')
const idCardBack = ref('')
const businessLicense = ref('')
const paymentCode = ref('')
const isSubmitting = ref(false)

const authStatusOptions = [
  { label: AUTH_STATUS_LABELS[AUTH_STATUS_UNVERIFIED], value: AUTH_STATUS_UNVERIFIED },
  { label: AUTH_STATUS_LABELS[AUTH_STATUS_PENDING], value: AUTH_STATUS_PENDING },
  { label: AUTH_STATUS_LABELS[AUTH_STATUS_VERIFIED], value: AUTH_STATUS_VERIFIED },
  { label: AUTH_STATUS_LABELS[AUTH_STATUS_REJECTED], value: AUTH_STATUS_REJECTED }
]

const userStatusOptions = [
  { label: '正常', value: 1 },
  { label: '封禁', value: 0 }
]

const resetForm = () => {
  cityId.value = undefined
  status.value = undefined
  authStatus.value = undefined
  auditRemark.value = ''
  idCardFront.value = ''
  idCardBack.value = ''
  businessLicense.value = ''
  paymentCode.value = ''
}

watch(() => props.user, (newUser) => {
  if (newUser) {
    cityId.value = newUser.city_id
    status.value = newUser.status
    authStatus.value = newUser.auth_status
    auditRemark.value = newUser.audit_remark
    idCardFront.value = newUser.id_card_front
    idCardBack.value = newUser.id_card_back
    businessLicense.value = newUser.business_license
    paymentCode.value = newUser.payment_code
  } else {
    resetForm()
  }
}, { immediate: true })

watch(() => props.open, (isOpen) => {
  if (!isOpen) {
    resetForm()
  }
})

const formState = computed(() => ({
  cityId: cityId.value,
  status: status.value,
  authStatus: authStatus.value,
  auditRemark: auditRemark.value,
  idCardFront: idCardFront.value,
  idCardBack: idCardBack.value,
  businessLicense: businessLicense.value,
  paymentCode: paymentCode.value
}))

const onSubmit = async () => {
  if (isSubmitting.value || !props.user) return

  isSubmitting.value = true

  try {
    const userData: any = {}

    if (cityId.value !== undefined) {
      userData.city_id = cityId.value
    }
    if (status.value !== undefined) {
      userData.status = status.value
    }
    if (authStatus.value !== undefined) {
      userData.auth_status = authStatus.value
    }
    if (auditRemark.value !== undefined) {
      userData.audit_remark = auditRemark.value
    }
    if (idCardFront.value) {
      userData.id_card_front = idCardFront.value
    }
    if (idCardBack.value) {
      userData.id_card_back = idCardBack.value
    }
    if (businessLicense.value) {
      userData.business_license = businessLicense.value
    }
    if (paymentCode.value) {
      userData.payment_code = paymentCode.value
    }

    const result = await updateUser(props.user.id, userData) as User
    emit('updated', result)
    useToast().add({
      title: '更新成功',
      description: '用户信息已成功更新',
      color: 'success'
    })

    emit('update:open', false)
  } catch (error) {
    const err = error as { data?: { message?: string } }
    useToast().add({
      title: '操作失败',
      description: err.data?.message || '请稍后重试',
      color: 'error'
    })
  } finally {
    isSubmitting.value = false
  }
}

const onClose = () => {
  resetForm()
  emit('update:open', false)
}
</script>

<template>
  <UModal
    :open="open"
    title="编辑用户信息"
    class="max-w-lg"
    @update:open="emit('update:open', $event)"
  >
    <template #body>
      <div class="space-y-4">
        <div v-if="user" class="text-sm text-muted mb-4">
          用户ID: <span class="font-medium">{{ user.id }}</span> | 
          手机号: <span class="font-medium font-mono">{{ user.phone }}</span>
        </div>

        <UFormField label="城市ID" name="cityId">
          <UInput
            v-model="cityId"
            type="number"
            placeholder="请输入城市ID"
            class="w-full"
            :min="1"
          />
        </UFormField>

        <UFormField label="用户状态" name="status">
          <USelect
            v-model="status"
            :items="userStatusOptions"
            class="w-full"
          />
        </UFormField>

        <UFormField label="认证状态" name="authStatus">
          <USelect
            v-model="authStatus"
            :items="authStatusOptions"
            class="w-full"
          />
        </UFormField>

        <UFormField label="审核备注" name="auditRemark">
          <UTextarea
            v-model="auditRemark"
            placeholder="请输入审核备注"
            class="w-full"
            :rows="3"
          />
        </UFormField>

        <UFormField label="身份证正面" name="idCardFront">
          <UInput
            v-model="idCardFront"
            placeholder="请输入身份证正面图片路径"
            class="w-full"
          />
          <div v-if="idCardFront" class="mt-2">
            <img
              :src="idCardFront"
              alt="身份证正面"
              class="w-[120px] h-auto rounded-lg border border-gray-200"
              @error="($event.target as HTMLImageElement).style.display='none'"
            />
          </div>
        </UFormField>

        <UFormField label="身份证背面" name="idCardBack">
          <UInput
            v-model="idCardBack"
            placeholder="请输入身份证背面图片路径"
            class="w-full"
          />
          <div v-if="idCardBack" class="mt-2">
            <img
              :src="idCardBack"
              alt="身份证背面"
              class="w-[120px] h-auto rounded-lg border border-gray-200"
              @error="($event.target as HTMLImageElement).style.display='none'"
            />
          </div>
        </UFormField>

        <UFormField label="营业执照" name="businessLicense">
          <UInput
            v-model="businessLicense"
            placeholder="请输入营业执照图片路径"
            class="w-full"
          />
          <div v-if="businessLicense" class="mt-2">
            <img
              :src="businessLicense"
              alt="营业执照"
              class="w-[120px] h-auto rounded-lg border border-gray-200"
              @error="($event.target as HTMLImageElement).style.display='none'"
            />
          </div>
        </UFormField>

        <UFormField label="付款码" name="paymentCode">
          <UInput
            v-model="paymentCode"
            placeholder="请输入付款码图片路径"
            class="w-full"
          />
          <div v-if="paymentCode" class="mt-2">
            <img
              :src="paymentCode"
              alt="付款码"
              class="w-[120px] h-auto rounded-lg border border-gray-200"
              @error="($event.target as HTMLImageElement).style.display='none'"
            />
          </div>
        </UFormField>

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
            @click="onSubmit"
          >
            保存
          </UButton>
        </div>
      </div>
    </template>

    <template #footer />
  </UModal>
</template>
