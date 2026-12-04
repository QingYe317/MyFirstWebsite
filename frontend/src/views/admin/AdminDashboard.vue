<script setup>
import { ref, computed, onMounted } from 'vue'
import { getStats } from '../../api/admin'

const stats = ref(null)
const loading = ref(true)
const error = ref('')

async function load() {
  loading.value = true
  error.value = ''
  try {
    stats.value = await getStats()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

onMounted(load)

const cards = computed(() => {
  const s = stats.value
  if (!s) return []
  return [
    { label: '作品总数', value: s.projectCount, icon: '▤', sub: `覆盖 ${s.techDistribution.length} 项技术栈` },
    { label: '文章总数', value: s.articleCount, icon: '≡', sub: `合计 ${fmtNum(s.totalWords)} 字` },
    { label: '标签数量', value: s.tagCount, icon: '◈', sub: '按文章标签去重统计' },
    { label: '技能标签', value: s.skillCount, icon: '◇', sub: '来自个人信息配置' },
  ]
})

const maxMonthly = computed(() =>
  Math.max(1, ...(stats.value?.monthly || []).map((m) => m.count))
)
const maxTag = computed(() =>
  Math.max(1, ...(stats.value?.tagDistribution || []).map((t) => t.count))
)
const maxTech = computed(() =>
  Math.max(1, ...(stats.value?.techDistribution || []).map((t) => t.count))
)

function barHeight(count) {
  if (!count) return 4
  return Math.max(8, Math.round((count / maxMonthly.value) * 96))
}

function pct(count, max) {
  return `${Math.round((count / Math.max(1, max)) * 100)}%`
}

function fmtNum(n) {
  return Number(n || 0).toLocaleString('zh-CN')
}

function fmtDate(v) {
  if (!v) return '—'
  return String(v).replace('T', ' ').slice(0, 10)
}
</script>

<template>
  <div>
    <!-- 加载失败 -->
    <div v-if="error" class="adm-card">
      <div class="adm-empty">
        <strong>数据加载失败</strong>
        {{ error }}
        <div style="margin-top: 14px">
          <button type="button" class="adm-btn adm-btn-primary" @click="load">重新加载</button>
        </div>
      </div>
    </div>

    <!-- 加载中 -->
    <div v-else-if="loading" class="adm-card">
      <div class="adm-loading">正在加载统计数据…</div>
    </div>

    <template v-else-if="stats">
      <!-- 概览卡 -->
      <section class="adm-stats">
        <div v-for="c in cards" :key="c.label" class="adm-stat">
          <div class="adm-stat-top">
            <span class="adm-stat-label">{{ c.label }}</span>
            <span class="adm-stat-icon">{{ c.icon }}</span>
          </div>
          <div class="adm-stat-num">{{ fmtNum(c.value) }}</div>
          <div class="adm-stat-sub">{{ c.sub }}</div>
        </div>
      </section>

      <div class="adm-grid-2">
        <!-- 近 6 个月发文量 -->
        <section class="adm-card">
          <div class="adm-card-head">
            <div>
              <h2 class="adm-card-title">近 6 个月发文量</h2>
              <p class="adm-card-desc">按发布时间统计，含本月</p>
            </div>
          </div>
          <div class="adm-chart">
            <div v-for="m in stats.monthly" :key="m.month" class="adm-col">
              <span class="adm-col-count">{{ m.count }}</span>
              <div class="adm-col-bar" :style="{ height: barHeight(m.count) + 'px' }"></div>
              <span class="adm-col-label">{{ m.month.slice(5) }}月</span>
            </div>
          </div>
        </section>

        <!-- 标签分布 -->
        <section class="adm-card">
          <div class="adm-card-head">
            <div>
              <h2 class="adm-card-title">标签分布</h2>
              <p class="adm-card-desc">共 {{ stats.tagCount }} 个标签</p>
            </div>
          </div>
          <div v-if="stats.tagDistribution.length" class="adm-bars">
            <div v-for="t in stats.tagDistribution" :key="t.name" class="adm-bar-row">
              <span class="adm-bar-name">{{ t.name }}</span>
              <div class="adm-bar-track">
                <div class="adm-bar-fill" :style="{ width: pct(t.count, maxTag) }"></div>
              </div>
              <span class="adm-bar-count">{{ t.count }}</span>
            </div>
          </div>
          <div v-else class="adm-empty">暂无标签数据</div>
        </section>
      </div>

      <div class="adm-grid-2">
        <!-- 技术栈分布 -->
        <section class="adm-card">
          <div class="adm-card-head">
            <div>
              <h2 class="adm-card-title">技术栈分布</h2>
              <p class="adm-card-desc">统计被作品引用的次数</p>
            </div>
          </div>
          <div v-if="stats.techDistribution.length" class="adm-bars">
            <div v-for="t in stats.techDistribution" :key="t.name" class="adm-bar-row">
              <span class="adm-bar-name">{{ t.name }}</span>
              <div class="adm-bar-track">
                <div class="adm-bar-fill" :style="{ width: pct(t.count, maxTech) }"></div>
              </div>
              <span class="adm-bar-count">{{ t.count }}</span>
            </div>
          </div>
          <div v-else class="adm-empty">暂无作品技术栈</div>
        </section>

        <!-- 最近文章 -->
        <section class="adm-card">
          <div class="adm-card-head">
            <div>
              <h2 class="adm-card-title">最近文章</h2>
              <p class="adm-card-desc">最新发布的 5 篇</p>
            </div>
            <router-link to="/admin/articles" class="adm-btn adm-btn-ghost adm-btn-sm">管理文章</router-link>
          </div>
          <div v-if="stats.recentArticles.length" class="adm-recent">
            <div v-for="a in stats.recentArticles" :key="a.id" class="adm-recent-item">
              <div class="adm-recent-main">
                <div class="adm-recent-title">{{ a.title }}</div>
                <div class="adm-recent-meta">{{ fmtDate(a.createdAt) }}</div>
              </div>
              <span class="adm-badge">{{ a.tag || '未分类' }}</span>
            </div>
          </div>
          <div v-else class="adm-empty">还没有文章</div>
        </section>
      </div>
    </template>
  </div>
</template>
