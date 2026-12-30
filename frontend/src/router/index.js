import { getSession } from '../api/auth'
import { createRouter, createWebHistory } from 'vue-router'

// 路由配置：前台 5 个页面 + 后台管理台（/admin）
const routes = [
  { path: '/', component: () => import('../views/HomeView.vue') },
  { path: '/projects', component: () => import('../views/ProjectsView.vue') },
  { path: '/articles', component: () => import('../views/ArticlesView.vue') },
  { path: '/articles/:id', component: () => import('../views/ArticleDetailView.vue') },
  { path: '/about', component: () => import('../views/AboutView.vue') },
  { path: '/admin/login', name: 'login', component: () => import('../views/admin/AdminLogin.vue') },
  {
    path: '/admin',
    meta: { requiresAdmin: true },
    component: () => import('../views/admin/AdminLayout.vue'),
    children: [
      { path: '', redirect: '/admin/dashboard' },
      {
        path: 'dashboard',
        component: () => import('../views/admin/AdminDashboard.vue'),
        meta: { title: '数据概览' },
      },
      {
        path: 'profile',
        component: () => import('../views/admin/AdminProfile.vue'),
        meta: { title: '个人信息' },
      },
      {
        path: 'projects',
        component: () => import('../views/admin/AdminProjects.vue'),
        meta: { title: '作品管理' },
      },
      {
        path: 'articles',
        component: () => import('../views/admin/AdminArticles.vue'),
        meta: { title: '文章管理' },
      },
    ],
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  // 切换页面时回到顶部
  scrollBehavior() {
    return { top: 0 }
  },
})

router.beforeEach(async (to) => {
  if (!to.meta.requiresAdmin) return
  try {
    if ((await getSession()).authenticated) return
  } catch {
    return { name: 'login', query: { unavailable: '1' } }
  }
  return { name: 'login' }
})

export default router
