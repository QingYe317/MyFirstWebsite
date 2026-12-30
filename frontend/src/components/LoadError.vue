<script setup>
defineEmits(['retry'])
</script>

<template>
  <div class="load-error" role="alert">
    <p>暂时无法加载内容，请检查网络或稍后重试。</p>
    <button class="btn btn-ghost" @click="$emit('retry')">重新加载</button>
  </div>
</template>

<style scoped>
.load-error { padding: 48px 12px; text-align: center; }
.load-error p { margin-bottom: 16px; }
</style>
