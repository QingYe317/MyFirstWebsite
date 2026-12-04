<script setup>
defineProps({
  open: { type: Boolean, default: false },
  title: { type: String, default: '' },
  wide: { type: Boolean, default: false },
})

const emit = defineEmits(['close'])
</script>

<template>
  <transition name="adm-fade">
    <div v-if="open" class="adm-overlay" @click.self="emit('close')">
      <div class="adm-dialog" :class="{ 'is-wide': wide }" role="dialog" aria-modal="true">
        <div class="adm-dialog-head">
          <h3>{{ title }}</h3>
          <button type="button" class="adm-icon-btn" aria-label="关闭" @click="emit('close')">×</button>
        </div>
        <div class="adm-dialog-body">
          <slot />
        </div>
        <div class="adm-dialog-foot">
          <slot name="footer" />
        </div>
      </div>
    </div>
  </transition>
</template>
