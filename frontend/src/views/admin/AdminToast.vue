<script setup>
import { toastState } from './ui'
</script>

<template>
  <div class="adm-toasts" aria-live="polite">
    <transition-group name="adm-toast">
      <div
        v-for="t in toastState.list"
        :key="t.id"
        class="adm-toast"
        :class="`is-${t.type}`"
      >
        <span class="adm-toast-icon">{{ t.type === 'error' ? '!' : '✓' }}</span>
        <span>{{ t.message }}</span>
      </div>
    </transition-group>
  </div>
</template>
