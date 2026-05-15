<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
import type { Coupon, CouponStatus } from '~/types'

const props = defineProps<{
  coupons: Coupon[]
}>()

const emit = defineEmits<{
  view: [coupon: Coupon]
}>()

const UBadge = resolveComponent('UBadge')
const UButton = resolveComponent('UButton')

const statusMap: Record<CouponStatus, string> = {
  available: '可用',
  locked: '已锁定',
  sold: '已售出'
}

const statusColorMap: Record<CouponStatus, 'success' | 'warning' | 'neutral'> = {
  available: 'success',
  locked: 'warning',
  sold: 'neutral'
}

const columns: TableColumn<Coupon>[] = [
  {
    accessorKey: 'id',
    header: '券码(ID)',
    cell: ({ row }) => {
      const coupon = row.original
      return h('div', { class: 'flex flex-col' }, [
        h('span', { class: 'font-medium' }, row.getValue('code')),
        h('span', { class: 'text-xs text-muted' }, `#${coupon.id}`)
      ])
    }
  },
  {
    accessorKey: 'originalPrice',
    header: '面值',
    cell: ({ row }) => {
      const price = Number.parseFloat(row.getValue('originalPrice'))
      return h('div', { class: 'font-medium' }, new Intl.NumberFormat('zh-CN', {
        style: 'currency',
        currency: 'CNY'
      }).format(price))
    }
  },
  {
    accessorKey: 'status',
    header: '状态',
    cell: ({ row }) => {
      const status = row.getValue('status') as CouponStatus
      return h(UBadge, {
        variant: 'subtle',
        color: statusColorMap[status]
      }, () => statusMap[status])
    }
  },
  {
    accessorKey: 'owner',
    header: '持有者'
  },
  {
    accessorKey: 'createdAt',
    header: '创建时间',
    cell: ({ row }) => {
      return new Date(row.getValue('createdAt')).toLocaleString('zh-CN', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit',
        hour12: false
      })
    }
  },
  {
    id: 'actions',
    cell: ({ row }) => {
      const coupon = row.original
      return h('div', { class: 'flex items-center gap-2' }, [
        h(UButton, {
          size: 'sm',
          variant: 'ghost',
          color: 'primary',
          icon: 'i-lucide-eye',
          onClick: () => emit('view', coupon)
        })
      ])
    }
  }
]
</script>

<template>
  <UTable
    :data="coupons"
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
