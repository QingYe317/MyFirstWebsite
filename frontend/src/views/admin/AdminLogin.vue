<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { login } from '../../api/auth'

const router = useRouter()
const route = useRoute()
const username = ref('admin')
const password = ref('')
const pending = ref(false)
const error = ref(route.query.unavailable ? '登录服务暂时不可用，请稍后重试' : '')

async function submit() {
  if (pending.value) return
  pending.value = true
  error.value = ''
  try {
    await login(username.value.trim(), password.value)
    await router.replace('/admin/dashboard')
    if (router.currentRoute.value.name === 'login') {
      error.value = '未建立会话，请检查 HTTPS 和 Cookie 设置'
    }
  } catch (e) {
    error.value = e.response?.status === 401 ? '账号或密码错误' : '暂时无法登录，请稍后重试'
  } finally {
    password.value = ''
    pending.value = false
  }
}
</script>

<template>
  <main class="login-page">
    <form class="login-card" @submit.prevent="submit">
      <router-link to="/">← 返回 QingYe 首页</router-link>
      <h1>管理台登录</h1>
      <label>账号<input v-model="username" name="username" autocomplete="username" required /></label>
      <label>密码<input v-model="password" type="password" name="password" autocomplete="current-password" required /></label>
      <p v-if="error" role="alert">{{ error }}</p>
      <button class="btn btn-primary" :disabled="pending">{{ pending ? '正在登录…' : '登录' }}</button>
    </form>
  </main>
</template>

<style scoped>
.login-page { min-height: 100dvh; display: grid; place-items: center; padding: 20px; }
.login-card {
  display: grid;
  gap: 20px;
  width: min(100%, 390px);
  padding: clamp(24px, 6vw, 40px);
  background: var(--surface);
  border: 1px solid var(--border);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-md);
}
h1 { font-size: var(--text-title); }
label { display: grid; gap: 6px; }
input { width: 100%; padding: 12px; border: 1px solid var(--border-strong); border-radius: 8px; font-size: 16px; }
p { color: #b42318; }
</style>
