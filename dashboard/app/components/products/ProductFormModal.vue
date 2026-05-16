<script setup lang="ts">
import { ref, watch, computed } from 'vue'
import type { Product, ProductImage, PaymentCodeImage } from '~/types'
import ProductImageSelector from './ProductImageSelector.vue'
import PaymentCodeImageSelector from './PaymentCodeImageSelector.vue'

const props = defineProps<{
  open: boolean
  product?: Product | null
}>()

const emit = defineEmits<{
  'update:open': [value: boolean]
  'created': [product: Product]
  'updated': [product: Product]
}>()

const { createProduct, updateProduct } = useAdminApi()

const title = ref('')
const description = ref('')
const price = ref<number | undefined>(undefined)
const displayImageId = ref<number | undefined>(undefined)
const paymentImageId = ref<number | undefined>(undefined)
const displayImageUrl = ref('')
const paymentImageUrl = ref('')
const isSubmitting = ref(false)
const imageSelectorOpen = ref(false)
const paymentCodeImageSelectorOpen = ref(false)

const runtimeConfig = useRuntimeConfig()
const apiBase = (runtimeConfig.public as any).apiBase || 'http://localhost:8080'

function getImageUrl(path: string) {
  if (path.startsWith('http')) return path
  return `${apiBase}${path}`
}

function openImageSelector() {
  imageSelectorOpen.value = true
}

function handleImageSelected(image: ProductImage) {
  displayImageId.value = image.ID
  displayImageUrl.value = getImageUrl(image.Path)
}

function openPaymentCodeImageSelector() {
  paymentCodeImageSelectorOpen.value = true
}

function handlePaymentCodeImageSelected(image: PaymentCodeImage) {
  paymentImageId.value = image.ID
  paymentImageUrl.value = getImageUrl(image.Path)
}

const isEditMode = computed(() => !!props.product)

const resetForm = () => {
  title.value = ''
  description.value = ''
  price.value = undefined
  displayImageId.value = undefined
  paymentImageId.value = undefined
  displayImageUrl.value = ''
  paymentImageUrl.value = ''
}

watch(() => props.product, (newProduct) => {
  if (newProduct) {
    title.value = newProduct.Title
    description.value = newProduct.Description
    price.value = newProduct.Price / 100
    displayImageId.value = newProduct.DisplayImageID
    paymentImageId.value = newProduct.PaymentImageID
    displayImageUrl.value = newProduct.DisplayImageURL || ''
    paymentImageUrl.value = newProduct.PaymentImageURL || ''
  } else {
    resetForm()
  }
}, { immediate: true })

watch(() => props.open, (isOpen) => {
  if (!isOpen) {
    resetForm()
  }
})

const formState = computed(() => ({
  title: title.value,
  description: description.value,
  price: price.value,
  displayImageId: displayImageId.value,
  paymentImageId: paymentImageId.value,
  displayImageUrl: displayImageUrl.value,
  paymentImageUrl: paymentImageUrl.value
}))

const validate = (state: typeof formState.value) => {
  const errors = []

  if (!state.title) {
    errors.push({ name: 'title', message: '标题不能为空' })
  } else if (state.title.length > 100) {
    errors.push({ name: 'title', message: '标题不能超过100个字符' })
  }

  if (!state.description) {
    errors.push({ name: 'description', message: '描述不能为空' })
  }

  if (state.price === undefined || state.price === null) {
    errors.push({ name: 'price', message: '价格不能为空' })
  }

  const hasDisplayImage = state.displayImageId !== undefined && state.displayImageId !== null
  const hasDisplayUrl = state.displayImageUrl && state.displayImageUrl.trim().length > 0
  if (!hasDisplayImage && !hasDisplayUrl) {
    errors.push({ name: 'displayImageId', message: '请提供展示图片ID或URL' })
  }

  const hasPaymentImage = state.paymentImageId !== undefined && state.paymentImageId !== null
  const hasPaymentUrl = state.paymentImageUrl && state.paymentImageUrl.trim().length > 0
  if (!hasPaymentImage && !hasPaymentUrl) {
    errors.push({ name: 'paymentImageId', message: '请提供付款码图片ID或URL' })
  }

  return errors
}

const onSubmit = async () => {
  if (isSubmitting.value) return

  isSubmitting.value = true

  try {
    const productData: any = {
      title: title.value,
      description: description.value,
      price: price.value! * 100
    }

    if (displayImageId.value !== undefined) {
      productData.display_image_id = displayImageId.value
    }
    if (paymentImageId.value !== undefined) {
      productData.payment_image_id = paymentImageId.value
    }
    if (displayImageUrl.value.trim()) {
      productData.display_image_url = displayImageUrl.value.trim()
    }
    if (paymentImageUrl.value.trim()) {
      productData.payment_image_url = paymentImageUrl.value.trim()
    }

    let result: Product

    if (isEditMode.value) {
      result = await updateProduct(props.product!.ID, productData) as Product
      emit('updated', result)
      useToast().add({
        title: '更新成功',
        description: '商品已成功更新',
        color: 'success'
      })
    } else {
      result = await createProduct(productData) as Product
      emit('created', result)
      useToast().add({
        title: '创建成功',
        description: '商品已成功创建',
        color: 'success'
      })
    }

    emit('update:open', false)
  } catch (error) {
    const err = error as { data?: { message?: string } }
    useToast().add({
      title: '操作失败',
      description: err.data?.message || '请稍后重试',
      color: 'error'
    })
  } finally {
    isSubmitting.value = false
  }
}

const onClose = () => {
  resetForm()
  emit('update:open', false)
}
</script>

<template>
  <UModal
    :open="open"
    :title="isEditMode ? '编辑商品' : '创建商品'"
    class="max-w-lg"
    @update:open="emit('update:open', $event)"
  >
    <template #body>
      <UForm
        :state="formState"
        :validate="validate"
        @submit="onSubmit"
      >
        <div class="space-y-4">
          <UFormField label="标题" name="title" required>
            <UInput
              v-model="title"
              placeholder="请输入商品标题"
              class="w-full"
              :maxlength="100"
            />
          </UFormField>

          <UFormField label="描述" name="description" required>
            <UTextarea
              v-model="description"
              placeholder="请输入商品描述"
              class="w-full"
              :rows="4"
            />
          </UFormField>

          <UFormField label="价格" name="price" required>
            <UInput
              v-model="price"
              type="number"
              placeholder="请输入价格"
              class="w-full"
              :min="0"
              :step="0.01"
            >
              <template #trailing>
                <span class="text-sm text-muted">元</span>
              </template>
            </UInput>
          </UFormField>

          <UFormField label="展示图片ID" name="displayImageId">
            <div class="flex gap-2">
              <UInput
                v-model="displayImageId"
                type="number"
                placeholder="请输入展示图片ID"
                class="flex-1"
                :min="1"
              />
              <UButton @click="openImageSelector">
                选择图片
              </UButton>
            </div>
          </UFormField>

          <UFormField label="展示图片URL" name="displayImageUrl">
            <UInput
              v-model="displayImageUrl"
              placeholder="或输入展示图片URL"
              class="w-full"
            />
          </UFormField>

          <div v-if="displayImageUrl" class="mt-2">
            <img
              :src="displayImageUrl"
              alt="预览图片"
              class="w-[180px] h-auto rounded-lg border border-gray-200"
            />
          </div>

          <UFormField label="付款码图片ID" name="paymentImageId">
            <div class="flex gap-2">
              <UInput
                v-model="paymentImageId"
                type="number"
                placeholder="请输入付款码图片ID"
                class="flex-1"
                :min="1"
              />
              <UButton @click="openPaymentCodeImageSelector">
                选择图片
              </UButton>
            </div>
          </UFormField>

          <UFormField label="付款码图片URL" name="paymentImageUrl">
            <UInput
              v-model="paymentImageUrl"
              placeholder="或输入付款码图片URL"
              class="w-full"
            />
          </UFormField>

          <div v-if="paymentImageUrl" class="mt-2">
            <img
              :src="paymentImageUrl"
              alt="预览付款码"
              class="w-[180px] h-auto rounded-lg border border-gray-200"
            />
          </div>
        </div>

        <div class="flex justify-end gap-3 mt-6">
          <UButton
            variant="subtle"
            color="neutral"
            @click="onClose"
          >
            取消
          </UButton>
          <UButton
            type="submit"
            :loading="isSubmitting"
          >
            保存
          </UButton>
        </div>
      </UForm>
    </template>

    <template #footer />
  </UModal>

  <ProductImageSelector
    v-model:open="imageSelectorOpen"
    @selected="handleImageSelected"
  />
  
  <PaymentCodeImageSelector
    v-model:open="paymentCodeImageSelectorOpen"
    @selected="handlePaymentCodeImageSelected"
  />
</template>
