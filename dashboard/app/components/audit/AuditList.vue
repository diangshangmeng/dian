<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
import type { Merchant } from '~/types'
import { getCityName, getAccountStatus, getAuthStatus } from '~/utils/city'

const emit = defineEmits<{
  viewDetail: [merchant: Merchant]
}>()

const UBadge = resolveComponent('UBadge')
const UButton = resolveComponent('UButton')

const columns: TableColumn<Merchant>[] = [
  {
    accessorKey: 'ID',
    header: '用户ID'
  },
  {
    accessorKey: 'Phone',
    header: '手机号'
  },
  {
    accessorKey: 'CityID',
    header: '城市',
    cell: ({ row }) => {
      return h('span', getCityName(row.original.CityID))
    }
  },
  {
    accessorKey: 'Status',
    header: '账号状态',
    cell: ({ row }) => {
      const status = getAccountStatus(row.original.Status)
      return h(UBadge, { variant: 'subtle', color: status.color }, () => status.label)
    }
  },
  {
    accessorKey: 'AuthStatus',
    header: '认证状态',
    cell: ({ row }) => {
      const status = getAuthStatus(row.original.AuthStatus)
      return h(UBadge, { variant: 'subtle', color: status.color }, () => status.label)
    }
  },
  {
    accessorKey: 'AuditRemark',
    header: '审核备注',
    cell: ({ row }) => {
      const remark = row.original.AuditRemark
      return h('span', { class: 'text-sm' }, remark || '-')
    }
  },
  {
    accessorKey: 'CreatedAt',
    header: '创建时间',
    cell: ({ row }) => {
      return new Date(row.getValue('CreatedAt')).toLocaleString('zh-CN', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
      })
    }
  },
  {
    accessorKey: 'UpdatedAt',
    header: '更新时间',
    cell: ({ row }) => {
      return new Date(row.getValue('UpdatedAt')).toLocaleString('zh-CN', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
      })
    }
  },
  {
    id: 'actions',
    header: '操作',
    cell: ({ row }) => h(UButton, {
      label: '查看详情',
      color: 'primary',
      variant: 'outline',
      size: 'sm',
      onClick: () => emit('viewDetail', row.original)
    })
  }
]

defineProps<{
  data: Merchant[]
}>()
</script>

<template>
  <UTable
    :data="data"
    :columns="columns"
    class="shrink-0"
    :ui="{
      base: 'table-fixed border-separate border-spacing-0',
      thead: '[&>tr]:bg-elevated/50 [&>tr]:after:content-none',
      tbody: '[&>tr]:last:[&>td]:border-b-0',
      th: 'first:rounded-l-lg last:rounded-r-lg border-y border-default first:border-l last:border-r',
      td: 'border-b border-default'
    }"
  />
</template>
