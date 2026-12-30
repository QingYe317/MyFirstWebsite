<script setup>
import { computed } from 'vue'
import { useRoute } from 'vue-router'
import './admin.css'
import { logout } from '../../api/auth'
import { showToast } from './ui'

async function signOut() {
  try {
    await logout()
    window.location.replace('/admin/login')
  } catch {
    showToast('退出失败，请重试', 'error')
  }
}

import AdminToast from './AdminToast.vue'
import AdminConfirm from './AdminConfirm.vue'

const route = useRoute()
const title = computed(() => route.meta.title || '后台管理')

const nav = [
  { to: '/admin/dashboard', label: '数据概览', icon: '◫' },
  { to: '/admin/profile', label: '个人信息', icon: '◉' },
  { to: '/admin/projects', label: '作品管理', icon: '▤' },
  { to: '/admin/articles', label: '文章管理', icon: '≡' },
]
</script>

<template>
  <div class="adm-root">
    <aside class="adm-sidebar">
      <router-link to="/admin/dashboard" class="adm-brand">
        <span class="adm-brand-icon">✦</span>
        <span class="adm-brand-text">
          QingYe
          <span>管理台</span>
        </span>
      </router-link>

      <nav class="adm-nav">
        <router-link v-for="item in nav" :key="item.to" :to="item.to">
          <span class="adm-nav-icon">{{ item.icon }}</span>
          {{ item.label }}
        </router-link>
      </nav>

      <div class="adm-sidebar-foot">
        <router-link to="/" class="adm-back-link">← 返回前台</router-link>
      </div>
    </aside>

    <div class="adm-main">
      <header class="adm-topbar">
        <h1 class="adm-page-title">{{ title }}</h1>
        <button class="adm-btn adm-btn-ghost adm-btn-sm" @click="signOut">退出登录</button>
      </header>

      <main class="adm-content">
        <router-view />
      </main>
    </div>

    <AdminToast />
    <AdminConfirm />
  </div>
</template>
