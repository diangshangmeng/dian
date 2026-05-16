<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
import type { Product } from '~/types'
import {
  PRODUCT_STATUS_NOT_LISTED,
  PRODUCT_STATUS_WAITING_PAYMENT,
  PRODUCT_STATUS_LOCKED,
  PRODUCT_STATUS_WAITING_CONFIRMATION,
  PRODUCT_STATUS_LABELS
} from '~/utils'

interface Props {
  products: Product[]
  total: number
  page: number
  pageSize: number
  currentAdminPhone: string
}

const emit = defineEmits<{
  'view-detail': [product: Product]
  updated: [product: Product]
  deleted: []
  'page-change': [page: number]
}>()

const props = defineProps<Props>()


const toast = useToast()
const { deleteProduct, unlockProduct, onShelfProduct, offShelfProduct } = useAdminApi()
const { handleError } = useErrorHandler()

const UButton = resolveComponent('UButton')
const UBadge = resolveComponent('UBadge')

function getStatusColor(status: number) {
  switch (status) {
    case PRODUCT_STATUS_NOT_LISTED:
      return 'gray'
    case PRODUCT_STATUS_WAITING_PAYMENT:
      return 'warning'
    case PRODUCT_STATUS_LOCKED:
      return 'error'
    case PRODUCT_STATUS_WAITING_CONFIRMATION:
      return 'primary'
    default:
      return 'gray'
  }
}

const columns: TableColumn<Product>[] = [
  {
    accessorKey: 'ID',
    header: 'ID',
    cell: ({ row }) => {
      return h('span', { class: 'font-mono text-sm' }, row.getValue('ID'))
    }
  },
  {
    accessorKey: 'Title',
    header: '标题'
  },
  {
    accessorKey: 'Price',
    header: '价格',
    cell: ({ row }) => {
      const price = Number.parseFloat(row.getValue('Price')) / 100
      return h('span', { class: 'font-semibold text-lg' }, `¥${price.toFixed(2)}`)
    }
  },
  {
    accessorKey: 'Status',
    header: '状态',
    cell: ({ row }) => {
      const status = row.getValue('Status') as number
      return h(
        UBadge,
        {
          color: getStatusColor(status),
          size: 'sm'
        },
        () => PRODUCT_STATUS_LABELS[status] || '未知'
      )
    }
  },
  {
    accessorKey: 'OwnerPhone',
    header: '所有人电话',
    cell: ({ row }) => {
      return h('span', { class: 'font-mono' }, row.getValue('OwnerPhone'))
    }
  },
  {
    accessorKey: 'CreatedAt',
    header: '创建时间',
    cell: ({ row }) => {
      return h('span', { class: 'text-gray-600' }, row.getValue('CreatedAt'))
    }
  },
  {
    id: 'actions',
    header: '操作',
    cell: ({ row }) => {
      const product = row.original
      const isOwner = product.OwnerPhone === props.currentAdminPhone
      const buttons = [
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'primary',
            onClick: () => emit('view-detail', product)
          },
          () => '查看'
        ),
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'warning',
            onClick: () => emit('updated', product)
          },
          () => '编辑'
        )
      ]
      if (product.Status === PRODUCT_STATUS_NOT_LISTED) {
        buttons.push(
          h(
            UButton,
            {
              size: 'sm',
              variant: 'outline',
              color: 'success',
              onClick: () => handleOnShelf(product)
            },
            () => '上架'
          )
        )
      }
      if (product.Status === PRODUCT_STATUS_LOCKED) {
        buttons.push(
          h(
            UButton,
            {
              size: 'sm',
              variant: 'outline',
              color: 'info',
              onClick: () => handleUnlock(product)
            },
            () => '解锁'
          )
        )
      }
      if (isOwner && product.Status !== PRODUCT_STATUS_NOT_LISTED && product.Status !== PRODUCT_STATUS_LOCKED) {
        buttons.push(
          h(
            UButton,
            {
              size: 'sm',
              variant: 'outline',
              color: 'error',
              onClick: () => handleOffShelf(product)
            },
            () => '下架'
          )
        )
      }
      if (isOwner) {
        buttons.push(
          h(
            UButton,
            {
              size: 'sm',
              variant: 'outline',
              color: 'error',
              onClick: () => handleDelete(product)
            },
            () => '删除'
          )
        )
      }
      return h('div', { class: 'flex items-center justify-center gap-2 flex-wrap' }, buttons)
    }
  }
]

async function handleDelete(product: Product) {
  if (confirm('确定要删除这个商品吗？')) {
    try {
      await deleteProduct(product.ID)
      toast.add({
        title: '删除成功',
        description: '商品已删除',
        color: 'success',
        icon: 'i-lucide-check'
      })
      emit('deleted')
    } catch (error) {
      handleError(error)
    }
  }
}

async function handleUnlock(product: Product) {
  if (confirm('确定要解锁这个商品吗？')) {
    try {
      await unlockProduct(product.ID)
      toast.add({
        title: '解锁成功',
        description: '商品已解锁',
        color: 'success',
        icon: 'i-lucide-check'
      })
      emit('deleted')
    } catch (error) {
      handleError(error)
    }
  }
}

async function handleOnShelf(product: Product) {
  if (confirm('确定要上架这个商品吗？')) {
    try {
      await onShelfProduct(product.ID)
      toast.add({
        title: '上架成功',
        description: '商品已上架',
        color: 'success',
        icon: 'i-lucide-check'
      })
      emit('deleted')
    } catch (error) {
      handleError(error)
    }
  }
}

async function handleOffShelf(product: Product) {
  if (confirm('确定要下架这个商品吗？')) {
    try {
      await offShelfProduct(product.ID)
      toast.add({
        title: '下架成功',
        description: '商品已下架',
        color: 'success',
        icon: 'i-lucide-check'
      })
      emit('deleted')
    } catch (error) {
      handleError(error)
    }
  }
}
</script>

<template>
  <div>
    <UTable
      :data="products"
      :columns="columns"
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
          <UIcon name="i-lucide-package" class="size-12 mb-3 opacity-50" />
          <p>暂无商品数据</p>
        </div>
      </template>
    </UTable>

    <div v-if="total > 0" class="flex items-center justify-between px-4 py-4 border-t border-default">
      <div class="text-sm text-gray-600">
        共 {{ total }} 条记录
      </div>
      <div class="flex items-center gap-2">
        <UPagination
          :page="page"
          :page-count="Math.ceil(total / pageSize)"
          :total="total"
          :page-size="pageSize"
          @update:page="$emit('page-change', $event)"
        />
      </div>
    </div>
  </div>
</template>
