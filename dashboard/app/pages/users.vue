<script setup lang="ts">
import type { User } from '~/types/user'
import { USER_STATUS_BANNED } from '~/types/user'
import UserList from '~/components/users/UserList.vue'
import UserDetailModal from '~/components/users/UserDetailModal.vue'
import UserStatusModal from '~/components/users/UserStatusModal.vue'
import ResetPasswordModal from '~/components/users/ResetPasswordModal.vue'
import UserEditModal from '~/components/users/UserEditModal.vue'

const toast = useToast()
const { searchUser, banUser, unbanUser, updateUser, resetUserPassword } = useAdminApi()
const { handleError } = useErrorHandler()

const searchQuery = ref('')
const statusFilter = ref<string>('all')
const isLoading = ref(false)

const selectedUser = ref<User | null>(null)
const detailModalOpen = ref(false)
const statusModalOpen = ref(false)
const statusModalAction = ref<'disable' | 'enable'>('disable')
const resetPasswordModalOpen = ref(false)
const editModalOpen = ref(false)

const statusOptions = [
  { label: '全部状态', value: 'all' },
  { label: '正常', value: '1' },
  { label: '封禁', value: '0' }
]

const usersData = ref<User[]>([])
const totalUsers = ref(0)
const currentPage = ref(1)
const pageSize = ref(20)

async function loadUsers() {
  isLoading.value = true
  try {
    const params: any = {
      page: currentPage.value,
      page_size: pageSize.value
    }

    if (statusFilter.value !== 'all') {
      params.status = parseInt(statusFilter.value)
    }

    if (searchQuery.value) {
      params.phone = searchQuery.value
    }

    const response = await searchUser(params)
    usersData.value = response.data.users
    totalUsers.value = response.data.total
  } catch (error) {
    handleError(error)
  } finally {
    isLoading.value = false
  }
}

await loadUsers()

const users = computed(() => usersData.value || [])

watch([searchQuery, statusFilter, currentPage], useDebounceFn(() => {
  loadUsers()
}, 300))

function handleViewDetail(user: User) {
  selectedUser.value = user
  detailModalOpen.value = true
}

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
    if (statusModalAction.value === 'disable') {
      await banUser(user.id)
      toast.add({
        title: '封禁成功',
        description: '用户已被封禁',
        color: 'success'
      })
    } else {
      await unbanUser(user.id)
      toast.add({
        title: '解封成功',
        description: '用户已恢复',
        color: 'success'
      })
    }
    await loadUsers()
  } catch (error) {
    handleError(error)
  }
}

async function handleResetPasswordSuccess(password: string) {
  await loadUsers()
}

function handleEdit(user: User) {
  selectedUser.value = user
  editModalOpen.value = true
}

function handleDetailEdit() {
  editModalOpen.value = true
}

async function handleUserUpdated(updatedUser: User) {
  await loadUsers()
  editModalOpen.value = false
  detailModalOpen.value = false
}

function handlePageChange(page: number) {
  currentPage.value = page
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
            placeholder="搜索手机号..."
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
          @view-detail="handleViewDetail"
          @edit="handleEdit"
          @disable="handleDisable"
          @enable="handleEnable"
          @reset-password="handleResetPassword"
        />

        <div v-if="totalUsers > 0" class="flex items-center justify-between px-4 py-4 border-t border-default">
          <div class="text-sm text-gray-600">
            共 {{ totalUsers }} 条记录
          </div>
          <div class="flex items-center gap-2">
            <UPagination
              :page="currentPage"
              :page-count="Math.ceil(totalUsers / pageSize)"
              :total="totalUsers"
              :page-size="pageSize"
              @update:page="handlePageChange"
            />
          </div>
        </div>
      </div>
    </template>
  </UDashboardPanel>

  <UserDetailModal
    v-model:open="detailModalOpen"
    :user="selectedUser"
    @edit="handleDetailEdit"
  />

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

  <UserEditModal
    v-model:open="editModalOpen"
    :user="selectedUser"
    @updated="handleUserUpdated"
  />
</template>
