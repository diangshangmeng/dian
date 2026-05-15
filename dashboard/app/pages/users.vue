<script setup lang="ts">
import type { User } from '~/types/user'

const toast = useToast()
const { getAllUsers, setUserStatus, resetUserPassword } = useAdminApi()
const { handleError } = useErrorHandler()

const searchQuery = ref('')
const statusFilter = ref<string>('all')
const isLoading = ref(false)

const selectedUser = ref<User | null>(null)
const statusModalOpen = ref(false)
const statusModalAction = ref<'disable' | 'enable'>('disable')
const resetPasswordModalOpen = ref(false)

const statusOptions = [
  { label: '全部状态', value: 'all' },
  { label: '未认证', value: 'unverified' },
  { label: '审核中', value: 'pending' },
  { label: '已认证', value: 'verified' },
  { label: '已驳回', value: 'rejected' },
  { label: '已禁用', value: 'disabled' }
]

const usersData = ref<User[]>([])

async function loadUsers() {
  isLoading.value = true
  try {
    const params: any = {}
    if (statusFilter.value !== 'all') {
      params.status = statusFilter.value
    }
    if (searchQuery.value) {
      params.search = searchQuery.value
    }
    usersData.value = await getAllUsers(params)
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

await loadUsers()

const users = computed(() => usersData.value || [])

watch([searchQuery, statusFilter], useDebounceFn(() => {
  loadUsers()
}, 300))

function handleDisable(user: User) {
  selectedUser.value = user
  statusModalAction.value = 'disable'
  statusModalOpen.value = true
}

function handleEnable(user: User) {
  selectedUser.value = user
  statusModalAction.value = 'enable'
  statusModalOpen.value = true
}

function handleResetPassword(user: User) {
  selectedUser.value = user
  resetPasswordModalOpen.value = true
}

async function handleStatusConfirm(user: User) {
  try {
    const newStatus = user.status === 'disabled' ? 1 : 0
    await setUserStatus(user.id, newStatus)
    const message = user.status === 'disabled' ? '商家已启用' : '商家已禁用'
    toast.add({
      title: '操作成功',
      description: message,
      color: 'success'
    })
    await loadUsers()
  } catch (error) {
    handleError(error)
  }
}

async function handleResetPasswordSuccess(password: string) {
  try {
    if (selectedUser.value) {
      await resetUserPassword(selectedUser.value.id)
    }
    toast.add({
      title: '密码重置成功',
      description: `默认密码：${password}`,
      color: 'success'
    })
    await loadUsers()
  } catch (error) {
    handleError(error)
  }
}
</script>

<template>
  <UDashboardPanel id="users">
    <template #header>
      <UDashboardNavbar title="用户管理">
        <template #leading>
          <UDashboardSidebarCollapse />
        </template>
      </UDashboardNavbar>

      <UDashboardToolbar>
        <template #left>
          <UInput
            v-model="searchQuery"
            icon="i-lucide-search"
            placeholder="搜索手机号或地区..."
            class="w-64"
          />

          <USelect
            v-model="statusFilter"
            :items="statusOptions"
            class="w-40"
          />
        </template>
      </UDashboardToolbar>
    </template>

    <template #body>
      <div class="p-6">
        <UserList
          :users="users"
          :loading="isLoading"
          @disable="handleDisable"
          @enable="handleEnable"
          @reset-password="handleResetPassword"
        />
      </div>
    </template>
  </UDashboardPanel>

  <UserStatusModal
    v-model:open="statusModalOpen"
    :user="selectedUser"
    :action="statusModalAction"
    @confirm="handleStatusConfirm"
  />

  <ResetPasswordModal
    v-model:open="resetPasswordModalOpen"
    :user="selectedUser"
    @success="handleResetPasswordSuccess"
  />
</template>
