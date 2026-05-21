<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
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

interface Props {
  users: User[]
  loading?: boolean
}

const props = defineProps<Props>()

const emit = defineEmits<{
  'view-detail': [user: User]
  edit: [user: User]
  disable: [user: User]
  enable: [user: User]
  resetPassword: [user: User]
}>()

const UButton = resolveComponent('UButton')
const UBadge = resolveComponent('UBadge')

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

const columns: TableColumn<User>[] = [
  {
    accessorKey: 'id',
    header: 'ID',
    cell: ({ row }) => {
      return h('span', { class: 'font-mono text-sm' }, row.getValue('id'))
    }
  },
  {
    accessorKey: 'phone',
    header: '手机号',
    cell: ({ row }) => {
      return h('span', { class: 'font-mono' }, row.getValue('phone'))
    }
  },
  {
    accessorKey: 'auth_status',
    header: '认证状态',
    cell: ({ row }) => {
      const status = row.getValue('auth_status') as number
      return h(
        UBadge,
        {
          color: getAuthStatusColor(status),
          size: 'sm'
        },
        () => AUTH_STATUS_LABELS[status] || '未知'
      )
    }
  },
  {
    accessorKey: 'status',
    header: '用户状态',
    cell: ({ row }) => {
      const status = row.getValue('status') as number
      return h(
        UBadge,
        {
          color: getUserStatusColor(status),
          size: 'sm'
        },
        () => USER_STATUS_LABELS[status] || '未知'
      )
    }
  },
  {
    accessorKey: 'created_at',
    header: '注册时间',
    cell: ({ row }) => {
      return h('span', { class: 'text-sm text-gray-600' }, row.getValue('created_at'))
    }
  },
  {
    id: 'actions',
    header: '操作',
    cell: ({ row }) => {
      const user = row.original
      const isBanned = user.status === USER_STATUS_BANNED
      const buttons = [
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'primary',
            onClick: () => emit('view-detail', user)
          },
          () => '查看'
        ),
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'info',
            onClick: () => emit('edit', user)
          },
          () => '编辑'
        ),
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: isBanned ? 'success' : 'error',
            onClick: () => {
              if (isBanned) {
                emit('enable', user)
              } else {
                emit('disable', user)
              }
            }
          },
          () => isBanned ? '解封' : '封禁'
        ),
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'warning',
            onClick: () => emit('resetPassword', user)
          },
          () => '重置密码'
        )
      ]
      return h('div', { class: 'flex items-center justify-center gap-2 flex-wrap' }, buttons)
    }
  }
]
</script>

<template>
  <div class="w-full">
    <UTable
      :data="users"
      :columns="columns"
      :loading="loading"
      class="shrink-0"
      :ui="{
        base: 'table-fixed border-separate border-spacing-0',
        thead: '[&>tr]:bg-elevated/50 [&>tr]:after:content-none',
        tbody: '[&>tr]:last:[&>td]:border-b-0',
        th: 'first:rounded-l-lg last:rounded-r-lg border-y border-default first:border-l last:border-r',
        td: 'border-b border-default'
      }"
    >
      <template #empty-state>
        <div class="flex flex-col items-center justify-center py-12 text-gray-500">
          <UIcon name="i-lucide-users" class="size-12 mb-3 opacity-50" />
          <p>暂无用户数据</p>
        </div>
      </template>
    </UTable>
  </div>
</template>
