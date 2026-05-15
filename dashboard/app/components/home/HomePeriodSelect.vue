<script setup lang="ts">
import { eachDayOfInterval } from 'date-fns'
import type { Period, Range } from '~/types'

const model = defineModel<Period>({ required: true })

const props = defineProps<{
  range: Range
}>()

const days = computed(() => eachDayOfInterval(props.range))

const periods = computed(() => {
  if (days.value.length <= 8) {
    return [
      { value: 'daily', label: '按日' }
    ]
  }

  if (days.value.length <= 31) {
    return [
      { value: 'daily', label: '按日' },
      { value: 'weekly', label: '按周' }
    ]
  }

  return [
    { value: 'weekly', label: '按周' },
    { value: 'monthly', label: '按月' }
  ]
})

watch(periods, () => {
  if (!periods.value.find(p => p.value === model.value)) {
    model.value = periods.value[0]!.value as Period
  }
})
</script>

<template>
  <USelect
    v-model="model"
    :items="periods"
    variant="ghost"
    class="data-[state=open]:bg-elevated"
    :ui="{ trailingIcon: 'group-data-[state=open]:rotate-180 transition-transform duration-200' }"
  />
</template>
