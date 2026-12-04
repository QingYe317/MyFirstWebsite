<script setup>
// 应用根组件：导航栏 + 页面内容（带切换过渡）+ 页脚 + 回到顶部按钮
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRoute } from 'vue-router'
import NavBar from './components/NavBar.vue'
import Footer from './components/Footer.vue'

// 后台使用独立布局，不渲染前台导航与页脚
const route = useRoute()
const isAdmin = computed(() => route.path.startsWith('/admin'))

// 滚动超过一屏后显示「回到顶部」按钮
const showTop = ref(false)

function onScroll() {
  showTop.value = window.scrollY > 400
}

function toTop() {
  window.scrollTo({ top: 0, behavior: 'smooth' })
}

onMounted(() => window.addEventListener('scroll', onScroll))
onUnmounted(() => window.removeEventListener('scroll', onScroll))
</script>

<template>
  <!-- 后台：独立布局 -->
  <template v-if="isAdmin">
    <router-view />
  </template>

  <!-- 前台：导航 + 内容 + 页脚 -->
  <template v-else>
    <NavBar />
    <main class="main">
      <router-view v-slot="{ Component }">
        <transition name="page" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>
    <Footer />

    <!-- 回到顶部 -->
    <transition name="page">
      <button v-if="showTop" class="back-top" aria-label="回到顶部" @click="toTop">↑</button>
    </transition>
  </template>
</template>
