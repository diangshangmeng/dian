<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
import type { Order } from '~/types/order'
import { ORDER_STATUS_LABELS, ORDER_STATUS_UNPAID, ORDER_STATUS_PAID, ORDER_STATUS_COMPLETED, ORDER_STATUS_CANCELLED, ORDER_STATUS_TIMEOUT } from '~/types/order'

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

function getStatusColor(status: number): 'warning' | 'info' | 'success' | 'neutral' | 'gray' {
  switch (status) {
    case ORDER_STATUS_UNPAID:
      return 'warning'
    case ORDER_STATUS_PAID:
      return 'info'
    case ORDER_STATUS_COMPLETED:
      return 'success'
    case ORDER_STATUS_CANCELLED:
      return 'neutral'
    case ORDER_STATUS_TIMEOUT:
      return 'gray'
    default:
      return 'neutral'
  }
}

const columns: TableColumn<Order>[] = [
  {
    accessorKey: 'order_no',
    header: '订单号',
    cell: ({ row }) => {
      return h('span', { class: 'font-mono text-sm' }, row.getValue('order_no'))
    }
  },
  {
    accessorKey: 'product_title',
    header: '商品标题'
  },
  {
    accessorKey: 'buyer_phone',
    header: '买家手机号'
  },
  {
    accessorKey: 'seller_phone',
    header: '卖家手机号'
  },
  {
    accessorKey: 'price',
    header: '金额',
    cell: ({ row }) => {
      const price = Number.parseInt(row.getValue('price').toString()) / 100
      return h('span', { class: 'font-semibold text-lg' }, `¥${price.toFixed(2)}`)
    }
  },
  {
    accessorKey: 'status',
    header: '状态',
    cell: ({ row }) => {
      const status = row.getValue('status') as number
      return h(
        UBadge,
        {
          variant: 'subtle',
          color: getStatusColor(status)
        },
        () => ORDER_STATUS_LABELS[status] || '未知'
      )
    }
  },
  {
    accessorKey: 'created_at',
    header: '创建时间',
    cell: ({ row }) => {
      return h('span', { class: 'text-gray-600' }, row.getValue('created_at'))
    }
  },
  {
    id: 'actions',
    header: '操作',
    cell: ({ row }) => {
      const order = row.original
      const canCancel = order.status === ORDER_STATUS_UNPAID || order.status === ORDER_STATUS_PAID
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
