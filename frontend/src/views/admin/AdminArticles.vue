<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { getArticles, createArticle, updateArticle, deleteArticle } from '../../api/admin'
import { showToast, confirmDialog } from './ui'
import AdminModal from './AdminModal.vue'

const list = ref([])
const loading = ref(true)
const error = ref('')
const keyword = ref('')

const modalOpen = ref(false)
const saving = ref(false)
const editingId = ref(null)

const form = reactive({
  title: '',
  summary: '',
  tag: '',
  createdAt: '',
  content: '',
})

// 本地过滤：标题 / 摘要 / 标签
const filtered = computed(() => {
  const kw = keyword.value.trim().toLowerCase()
  if (!kw) return list.value
  return list.value.filter(
    (a) =>
      (a.title || '').toLowerCase().includes(kw) ||
      (a.summary || '').toLowerCase().includes(kw) ||
      (a.tag || '').toLowerCase().includes(kw)
  )
})

const allTags = computed(() => [...new Set(list.value.map((a) => a.tag).filter(Boolean))])

async function load() {
  loading.value = true
  error.value = ''
  try {
    list.value = await getArticles()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

onMounted(load)

function pad(n) {
  return String(n).padStart(2, '0')
}

function nowInput() {
  const d = new Date()
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`
}

// 后端 ISO 时间 → datetime-local 需要的格式
function toInput(v) {
  return v ? String(v).slice(0, 16) : ''
}

// datetime-local → 带秒的 ISO，便于后端解析为 LocalDateTime
function fromInput(v) {
  return v ? (v.length === 16 ? `${v}:00` : v) : null
}

function openCreate() {
  editingId.value = null
  Object.assign(form, {
    title: '',
    summary: '',
    tag: '',
    createdAt: nowInput(),
    content: '',
  })
  modalOpen.value = true
}

function openEdit(a) {
  editingId.value = a.id
  Object.assign(form, {
    title: a.title || '',
    summary: a.summary || '',
    tag: a.tag || '',
    createdAt: toInput(a.createdAt),
    content: a.content || '',
  })
  modalOpen.value = true
}

async function submit() {
  if (!form.title.trim()) {
    showToast('文章标题不能为空', 'error')
    return
  }
  saving.value = true
  const payload = {
    title: form.title.trim(),
    summary: form.summary,
    tag: form.tag,
    content: form.content,
    createdAt: fromInput(form.createdAt),
  }
  try {
    if (editingId.value == null) {
      await createArticle(payload)
      showToast('文章已发布')
    } else {
      await updateArticle(editingId.value, payload)
      showToast('文章已更新')
    }
    modalOpen.value = false
    await load()
  } catch (e) {
    showToast(e.message, 'error')
  } finally {
    saving.value = false
  }
}

async function remove(a) {
  const ok = await confirmDialog({
    title: '删除文章',
    message: `确定要删除「${a.title}」吗？删除后无法恢复。`,
  })
  if (!ok) return
  try {
    await deleteArticle(a.id)
    showToast('文章已删除')
    await load()
  } catch (e) {
    showToast(e.message, 'error')
  }
}

function fmtDate(v) {
  if (!v) return '—'
  return String(v).replace('T', ' ').slice(0, 16)
}
</script>

<template>
  <div>
    <div class="adm-toolbar">
      <div class="adm-search">
        <input v-model="keyword" class="adm-input" placeholder="搜索标题、摘要或标签" />
      </div>
      <button type="button" class="adm-btn adm-btn-primary" @click="openCreate">+ 写新文章</button>
    </div>

    <div class="adm-card">
      <div v-if="loading" class="adm-loading">正在加载文章列表…</div>

      <div v-else-if="error" class="adm-empty">
        <strong>加载失败</strong>
        {{ error }}
        <div style="margin-top: 14px">
          <button type="button" class="adm-btn adm-btn-ghost" @click="load">重试</button>
        </div>
      </div>

      <div v-else-if="!list.length" class="adm-empty">
        <strong>还没有文章</strong>
        点击右上角「写新文章」发布第一篇
      </div>

      <div v-else-if="!filtered.length" class="adm-empty">
        <strong>没有匹配的文章</strong>
        换个关键词试试
      </div>

      <div v-else class="adm-table-wrap">
        <table class="adm-table">
          <thead>
            <tr>
              <th style="width: 56px">ID</th>
              <th>标题 / 摘要</th>
              <th style="width: 96px">标签</th>
              <th style="width: 150px">发布时间</th>
              <th style="width: 80px">字数</th>
              <th style="width: 140px">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="a in filtered" :key="a.id">
              <td class="adm-mono">{{ a.id }}</td>
              <td>
                <div class="is-strong">{{ a.title }}</div>
                <div class="adm-clip" style="font-size: 12px; color: var(--ink-3)">
                  {{ a.summary || '暂无摘要' }}
                </div>
              </td>
              <td>
                <span v-if="a.tag" class="adm-badge">{{ a.tag }}</span>
                <span v-else class="adm-badge is-gray">未分类</span>
              </td>
              <td class="adm-mono">{{ fmtDate(a.createdAt) }}</td>
              <td class="adm-mono">{{ (a.content || '').length }}</td>
              <td>
                <div class="adm-actions">
                  <button type="button" class="adm-btn adm-btn-ghost adm-btn-sm" @click="openEdit(a)">
                    编辑
                  </button>
                  <button type="button" class="adm-btn adm-btn-danger adm-btn-sm" @click="remove(a)">
                    删除
                  </button>
                </div>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <AdminModal
      :open="modalOpen"
      :title="editingId == null ? '写新文章' : '编辑文章'"
      wide
      @close="modalOpen = false"
    >
      <div class="adm-form-grid">
        <label class="adm-field">
          <span class="adm-label">标题 <em>*</em></span>
          <input v-model="form.title" class="adm-input" placeholder="文章标题" />
        </label>

        <label class="adm-field">
          <span class="adm-label">摘要</span>
          <textarea v-model="form.summary" class="adm-textarea" rows="2" placeholder="列表页展示的一句话摘要"></textarea>
        </label>

        <div class="adm-form-grid cols-2">
          <label class="adm-field">
            <span class="adm-label">标签</span>
            <input v-model="form.tag" class="adm-input" list="adm-tag-options" placeholder="例如：后端" />
            <datalist id="adm-tag-options">
              <option v-for="t in allTags" :key="t" :value="t" />
            </datalist>
          </label>
          <label class="adm-field">
            <span class="adm-label">发布时间</span>
            <input v-model="form.createdAt" type="datetime-local" class="adm-input" />
          </label>
        </div>

        <label class="adm-field">
          <span class="adm-label">正文</span>
          <textarea
            v-model="form.content"
            class="adm-textarea"
            rows="14"
            placeholder="正文内容，空行分段"
          ></textarea>
          <span class="adm-hint">共 {{ form.content.length }} 字，前台按空行自动分段</span>
        </label>
      </div>

      <template #footer>
        <button type="button" class="adm-btn adm-btn-ghost" @click="modalOpen = false">取消</button>
        <button type="button" class="adm-btn adm-btn-primary" :disabled="saving" @click="submit">
          {{ saving ? '保存中…' : '保存' }}
        </button>
      </template>
    </AdminModal>
  </div>
</template>
