<script setup lang="ts">
import type { User } from '~/types/user'
import {
  USER_STATUS_BANNED,
  USER_STATUS_NORMAL,
  AUTH_STATUS_UNVERIFIED,
  AUTH_STATUS_PENDING,
  AUTH_STATUS_VERIFIED,
  AUTH_STATUS_REJECTED,
  USER_STATUS_LABELS,
  AUTH_STATUS_LABELS
} from '~/types/user'

const props = withDefaults(defineProps<{
  open: boolean
  user: User | null
}>(), {
  open: false,
  user: null
})

const emit = defineEmits<{
  'update:open': [value: boolean]
  edit: []
}>()

function formatDate(dateStr: string): string {
  return new Date(dateStr).toLocaleString('zh-CN')
}

function getUserStatusColor(status: number) {
  switch (status) {
    case USER_STATUS_NORMAL:
      return 'success'
    case USER_STATUS_BANNED:
      return 'error'
    default:
      return 'neutral'
  }
}

function getAuthStatusColor(status: number) {
  switch (status) {
    case AUTH_STATUS_UNVERIFIED:
      return 'neutral'
    case AUTH_STATUS_PENDING:
      return 'warning'
    case AUTH_STATUS_VERIFIED:
      return 'success'
    case AUTH_STATUS_REJECTED:
      return 'error'
    default:
      return 'neutral'
  }
}
</script>

<template>
  <UModal
    :open="open"
    title="用户详情"
    class="max-w-3xl"
    @update:open="emit('update:open', $event)"
  >
    <template #body>
      <div v-if="user" class="space-y-6">
        <div class="bg-elevated rounded-lg p-4 space-y-4">
          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">用户ID</div>
              <div class="font-medium">#{{ user.id }}</div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">手机号</div>
              <div class="font-mono font-medium">{{ user.phone }}</div>
            </div>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">认证状态</div>
              <UBadge
                :color="getAuthStatusColor(user.auth_status)"
                size="md"
              >
                {{ AUTH_STATUS_LABELS[user.auth_status] || '未知' }}
              </UBadge>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">用户状态</div>
              <UBadge
                :color="getUserStatusColor(user.status)"
                size="md"
              >
                {{ USER_STATUS_LABELS[user.status] || '未知' }}
              </UBadge>
            </div>
          </div>

          <div v-if="user.audit_remark">
            <div class="text-sm text-muted mb-1">审核备注</div>
            <div class="text-sm whitespace-pre-wrap">{{ user.audit_remark }}</div>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-1">创建时间</div>
              <div class="font-medium text-sm">
                {{ formatDate(user.created_at) }}
              </div>
            </div>
            <div>
              <div class="text-sm text-muted mb-1">更新时间</div>
              <div class="font-medium text-sm">
                {{ formatDate(user.updated_at) }}
              </div>
            </div>
          </div>
        </div>

        <div class="space-y-4">
          <h3 class="font-semibold text-lg">认证信息</h3>
          
          <div class="grid grid-cols-2 gap-4">
            <div>
              <div class="text-sm text-muted mb-2">身份证正面</div>
              <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
                <img
                  v-if="user.id_card_front"
                  :src="user.id_card_front"
                  alt="身份证正面"
                  class="w-full h-auto object-contain"
                  @error="($event.target as HTMLImageElement).style.display='none'"
                >
                <div v-else class="flex items-center justify-center h-40 text-muted">
                  <UIcon name="i-lucide-image-off" class="size-8" />
                  <span class="ml-2">暂无照片</span>
                </div>
              </div>
            </div>

            <div>
              <div class="text-sm text-muted mb-2">身份证背面</div>
              <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
                <img
                  v-if="user.id_card_back"
                  :src="user.id_card_back"
                  alt="身份证背面"
                  class="w-full h-auto object-contain"
                  @error="($event.target as HTMLImageElement).style.display='none'"
                >
                <div v-else class="flex items-center justify-center h-40 text-muted">
                  <UIcon name="i-lucide-image-off" class="size-8" />
                  <span class="ml-2">暂无照片</span>
                </div>
              </div>
            </div>
          </div>

          <div v-if="user.business_license">
            <div class="text-sm text-muted mb-2">营业执照</div>
            <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
              <img
                :src="user.business_license"
                alt="营业执照"
                class="w-full h-auto object-contain max-h-64"
                @error="($event.target as HTMLImageElement).style.display='none'"
              >
            </div>
          </div>
        </div>

        <div v-if="user.payment_code">
          <div class="text-sm text-muted mb-2">付款码</div>
          <div class="border border-default rounded-lg overflow-hidden bg-muted/30">
            <img
              :src="user.payment_code"
              alt="付款码"
              class="w-full h-auto object-contain max-h-48"
              @error="($event.target as HTMLImageElement).style.display='none'"
            >
          </div>
        </div>
      </div>
    </template>

    <template #footer>
      <div class="flex justify-end gap-3">
        <UButton variant="outline" color="primary" @click="emit('edit')">
          编辑
        </UButton>
        <UButton variant="subtle" color="neutral" @click="emit('update:open', false)">
          关闭
        </UButton>
      </div>
    </template>
  </UModal>
</template>
