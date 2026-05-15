<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
import type { Order, OrderStatus } from '~/types'

interface Props {
  orders: Order[]
  loading?: boolean
}

defineProps<Props>()

const emit = defineEmits<{
  viewDetail: [order: Order]
  cancelOrder: [order: Order]
}>()

const UBadge = resolveComponent('UBadge')
const UButton = resolveComponent('UButton')

const statusConfig = {
  0: { label: '待付款', color: 'warning' as const },
  1: { label: '待审核', color: 'info' as const },
  2: { label: '已完成', color: 'success' as const },
  3: { label: '已取消', color: 'neutral' as const }
}

const columns: TableColumn<Order>[] = [
  {
    accessorKey: 'orderNo',
    header: '订单号',
    cell: ({ row }) => {
      return h('span', { class: 'font-mono text-sm' }, row.getValue('orderNo'))
    }
  },
  {
    accessorKey: 'buyerPhone',
    header: '买家手机号'
  },
  {
    accessorKey: 'sellerPhone',
    header: '卖家手机号'
  },
  {
    accessorKey: 'amount',
    header: '金额',
    cell: ({ row }) => {
      const amount = Number.parseFloat(row.getValue('amount'))
      return h('span', { class: 'font-semibold text-lg' }, `¥${amount.toFixed(2)}`)
    }
  },
  {
    accessorKey: 'status',
    header: '状态',
    cell: ({ row }) => {
      const status = row.getValue('status') as OrderStatus
      const config = statusConfig[status]
      return h(UBadge, { variant: 'subtle', color: config.color }, () => config.label)
    }
  },
  {
    accessorKey: 'createdAt',
    header: '下单时间',
    cell: ({ row }) => {
      return h('span', { class: 'text-gray-600' }, row.getValue('createdAt'))
    }
  },
  {
    id: 'actions',
    header: '操作',
    cell: ({ row }) => {
      const order = row.original
      const canCancel = order.status === 0 || order.status === 1
      return h('div', { class: 'flex items-center justify-center gap-2' }, [
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'primary',
            onClick: () => emit('viewDetail', order)
          },
          () => '查看详情'
        ),
        canCancel
          ? h(
              UButton,
              {
                size: 'sm',
                variant: 'outline',
                color: 'error',
                onClick: () => emit('cancelOrder', order)
              },
              () => '取消订单'
            )
          : null
      ])
    }
  }
]
</script>

<template>
  <UTable
    :data="orders"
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
        <UIcon name="i-lucide-inbox" class="size-12 mb-3 opacity-50" />
        <p>暂无订单数据</p>
      </div>
    </template>
  </UTable>
</template>
