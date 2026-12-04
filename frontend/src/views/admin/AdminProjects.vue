<script setup>
import { ref, reactive, onMounted } from 'vue'
import { getProjects, createProject, updateProject, deleteProject } from '../../api/admin'
import { showToast, confirmDialog } from './ui'
import AdminModal from './AdminModal.vue'

const list = ref([])
const loading = ref(true)
const error = ref('')

const modalOpen = ref(false)
const saving = ref(false)
const editingId = ref(null)

const form = reactive({
  name: '',
  description: '',
  techStack: '',
  link: '',
  sortOrder: 0,
})

async function load() {
  loading.value = true
  error.value = ''
  try {
    list.value = await getProjects()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

onMounted(load)

function openCreate() {
  editingId.value = null
  Object.assign(form, {
    name: '',
    description: '',
    techStack: '',
    link: '',
    sortOrder: list.value.length + 1,
  })
  modalOpen.value = true
}

function openEdit(p) {
  editingId.value = p.id
  Object.assign(form, {
    name: p.name || '',
    description: p.description || '',
    techStack: p.techStack || '',
    link: p.link || '',
    sortOrder: p.sortOrder ?? 0,
  })
  modalOpen.value = true
}

async function submit() {
  if (!form.name.trim()) {
    showToast('作品名称不能为空', 'error')
    return
  }
  saving.value = true
  const payload = {
    name: form.name.trim(),
    description: form.description,
    techStack: form.techStack,
    link: form.link,
    sortOrder: Number(form.sortOrder) || 0,
  }
  try {
    if (editingId.value == null) {
      await createProject(payload)
      showToast('作品已新增')
    } else {
      await updateProject(editingId.value, payload)
      showToast('作品已更新')
    }
    modalOpen.value = false
    await load()
  } catch (e) {
    showToast(e.message, 'error')
  } finally {
    saving.value = false
  }
}

async function remove(p) {
  const ok = await confirmDialog({
    title: '删除作品',
    message: `确定要删除「${p.name}」吗？删除后前台将不再显示，且无法撤销。`,
  })
  if (!ok) return
  try {
    await deleteProject(p.id)
    showToast('作品已删除')
    await load()
  } catch (e) {
    showToast(e.message, 'error')
  }
}
</script>

<template>
  <div>
    <div class="adm-toolbar">
      <p class="adm-hint">共 {{ list.length }} 个作品，前台按排序号升序展示</p>
      <button type="button" class="adm-btn adm-btn-primary" @click="openCreate">+ 新增作品</button>
    </div>

    <div class="adm-card">
      <div v-if="loading" class="adm-loading">正在加载作品列表…</div>

      <div v-else-if="error" class="adm-empty">
        <strong>加载失败</strong>
        {{ error }}
        <div style="margin-top: 14px">
          <button type="button" class="adm-btn adm-btn-ghost" @click="load">重试</button>
        </div>
      </div>

      <div v-else-if="!list.length" class="adm-empty">
        <strong>还没有作品</strong>
        点击右上角「新增作品」添加第一个项目
      </div>

      <div v-else class="adm-table-wrap">
        <table class="adm-table">
          <thead>
            <tr>
              <th style="width: 56px">ID</th>
              <th>作品名称 / 描述</th>
              <th style="width: 220px">技术栈</th>
              <th style="width: 200px">链接</th>
              <th style="width: 72px">排序</th>
              <th style="width: 140px">操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="p in list" :key="p.id">
              <td class="adm-mono">{{ p.id }}</td>
              <td>
                <div class="is-strong">{{ p.name }}</div>
                <div class="adm-clip" style="font-size: 12px; color: var(--ink-3)">
                  {{ p.description || '暂无描述' }}
                </div>
              </td>
              <td>
                <div style="display: flex; flex-wrap: wrap; gap: 4px">
                  <span
                    v-for="t in (p.techStack || '').split(',').filter(Boolean)"
                    :key="t"
                    class="adm-badge is-gray"
                  >
                    {{ t }}
                  </span>
                </div>
              </td>
              <td class="adm-mono">
                <a
                  v-if="p.link"
                  :href="p.link"
                  target="_blank"
                  rel="noopener noreferrer"
                  class="adm-clip"
                  style="color: var(--accent)"
                >
                  {{ p.link }}
                </a>
                <span v-else>—</span>
              </td>
              <td class="adm-mono">{{ p.sortOrder ?? 0 }}</td>
              <td>
                <div class="adm-actions">
                  <button type="button" class="adm-btn adm-btn-ghost adm-btn-sm" @click="openEdit(p)">
                    编辑
                  </button>
                  <button type="button" class="adm-btn adm-btn-danger adm-btn-sm" @click="remove(p)">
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
      :title="editingId == null ? '新增作品' : '编辑作品'"
      @close="modalOpen = false"
    >
      <div class="adm-form-grid">
        <label class="adm-field">
          <span class="adm-label">作品名称 <em>*</em></span>
          <input v-model="form.name" class="adm-input" placeholder="例如：个人网站" />
        </label>

        <label class="adm-field">
          <span class="adm-label">作品描述</span>
          <textarea v-model="form.description" class="adm-textarea" rows="3" placeholder="一句话说明项目做了什么"></textarea>
        </label>

        <div class="adm-form-grid cols-2">
          <label class="adm-field">
            <span class="adm-label">技术栈</span>
            <input v-model="form.techStack" class="adm-input" placeholder="英文逗号分隔" />
          </label>
          <label class="adm-field">
            <span class="adm-label">排序号</span>
            <input v-model.number="form.sortOrder" type="number" class="adm-input" placeholder="越小越靠前" />
          </label>
        </div>

        <label class="adm-field">
          <span class="adm-label">作品链接</span>
          <input v-model="form.link" class="adm-input" placeholder="https://..." />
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
