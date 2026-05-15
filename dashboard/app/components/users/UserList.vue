<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { User, UserStatus } from '~/types/user'

defineProps<{
  users: User[]
  loading?: boolean
}>()

const emit = defineEmits<{
  disable: [user: User]
  enable: [user: User]
  resetPassword: [user: User]
}>()

const UBadge = resolveComponent('UBadge')
const UButton = resolveComponent('UButton')

const statusConfig: Record<UserStatus, {
  label: string
  color: 'neutral' | 'warning' | 'success' | 'error' | 'info'
}> = {
  unverified: { label: '未认证', color: 'neutral' },
  pending: { label: '审核中', color: 'warning' },
  verified: { label: '已认证', color: 'success' },
  rejected: { label: '已驳回', color: 'error' },
  disabled: { label: '已禁用', color: 'error' }
}

function getStatusConfig(status: UserStatus) {
  return statusConfig[status] || { label: status, color: 'neutral' as const }
}
</script>

<template>
  <div class="w-full">
    <UTable
      :data="users"
      :loading="loading"
      :columns="[
        {
          header: '手机号',
          accessorKey: 'phone'
        },
        {
          header: '认证状态',
          accessorKey: 'status',
          cell: ({ row }) => {
            const config = getStatusConfig(row.original.status)
            return h(UBadge, { color: config.color, variant: 'subtle' }, () => config.label)
          }
        },
        {
          header: '所在地区',
          accessorKey: 'region'
        },
        {
          header: '注册时间',
          accessorKey: 'registeredAt'
        },
        {
          header: '操作',
          id: 'actions',
          cell: ({ row }) => {
            const user = row.original
            const isDisabled = user.status === 'disabled'
            return h('div', { class: 'flex items-center gap-2' }, [
              h(
                UButton,
                {
                  size: 'sm',
                  color: isDisabled ? 'success' : 'error',
                  variant: 'outline',
                  onClick: () => {
                    if (isDisabled) {
                      emit('enable', user)
                    }
                    else {
                      emit('disable', user)
                    }
                  }
                },
                () => isDisabled ? '启用' : '禁用'
              ),
              h(
                UButton,
                {
                  size: 'sm',
                  color: 'neutral',
                  variant: 'outline',
                  onClick: () => emit('resetPassword', user)
                },
                () => '重置密码'
              )
            ])
          }
        }
      ]"
      class="w-full"
    />
  </div>
</template>
