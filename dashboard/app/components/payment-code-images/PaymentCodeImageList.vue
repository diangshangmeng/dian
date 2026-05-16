<script setup lang="ts">
import { h, resolveComponent } from 'vue'
import type { TableColumn } from '@nuxt/ui'
import type { PaymentCodeImage } from '~/types'

interface Props {
  images: PaymentCodeImage[]
  total: number
  page: number
  pageSize: number
}

const emit = defineEmits<{
  'view-detail': [image: PaymentCodeImage]
  'edit-image': [image: PaymentCodeImage]
  'deleted': []
  'page-change': [page: number]
}>()

const props = defineProps<Props>()

const toast = useToast()
const { deletePaymentCodeImage } = useAdminApi()
const { handleError } = useErrorHandler()

const UButton = resolveComponent('UButton')

const runtimeConfig = useRuntimeConfig()
const apiBase = (runtimeConfig.public as any).apiBase || 'http://localhost:8080'

function getImageUrl(path: string) {
  if (path.startsWith('http')) return path
  return `${apiBase}${path}`
}

function formatSize(bytes: number): string {
  if (bytes === 0) return '0 Bytes'
  const k = 1024
  const sizes = ['Bytes', 'KB', 'MB', 'GB']
  const i = Math.floor(Math.log(bytes) / Math.log(k))
  return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i]
}

const columns: TableColumn<PaymentCodeImage>[] = [
  {
    accessorKey: 'ID',
    header: '图片ID',
    cell: ({ row }) => {
      return h('span', { class: 'font-mono text-sm' }, row.getValue('ID'))
    }
  },
  {
    accessorKey: 'CompanyName',
    header: '公司名称'
  },
  {
    accessorKey: 'CreatedAt',
    header: '上传时间',
    cell: ({ row }) => {
      return h('span', { class: 'text-gray-600' }, row.getValue('CreatedAt'))
    }
  },
  {
    accessorKey: 'Size',
    header: '文件大小',
    cell: ({ row }) => {
      return h('span', { class: 'text-gray-600' }, formatSize(row.getValue('Size')))
    }
  },
  {
    id: 'actions',
    header: '操作',
    cell: ({ row }) => {
      const image = row.original
      const buttons = [
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'primary',
            onClick: () => emit('view-detail', image)
          },
          () => '查看'
        ),
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'warning',
            onClick: () => emit('edit-image', image)
          },
          () => '编辑'
        ),
        h(
          UButton,
          {
            size: 'sm',
            variant: 'outline',
            color: 'error',
            onClick: () => handleDelete(image)
          },
          () => '删除'
        )
      ]
      return h('div', { class: 'flex items-center justify-center gap-2' }, buttons)
    }
  }
]

async function handleDelete(image: PaymentCodeImage) {
  if (confirm('确定要删除这张付款码图片吗？')) {
    try {
      await deletePaymentCodeImage(image.ID)
      toast.add({
        title: '删除成功',
        description: '付款码图片已删除',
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
      :data="images"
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
          <UIcon name="i-lucide-image" class="size-12 mb-3 opacity-50" />
          <p>暂无付款码图片</p>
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
