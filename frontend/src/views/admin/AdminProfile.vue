<script setup>
import { ref, reactive, onMounted } from 'vue'
import { getProfile, updateProfile } from '../../api/admin'
import { showToast } from './ui'

const form = reactive({
  name: '',
  title: '',
  avatar: '',
  bio: '',
  email: '',
  github: '',
  location: '',
  skills: '',
})

const loading = ref(true)
const saving = ref(false)
const error = ref('')

function normalize(data) {
  return {
    name: data.name || '',
    title: data.title || '',
    avatar: data.avatar || '',
    bio: data.bio || '',
    email: data.email || '',
    github: data.github || '',
    location: data.location || '',
    skills: data.skills || '',
  }
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const data = await getProfile()
    if (data) Object.assign(form, normalize(data))
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

async function save() {
  if (!form.name.trim()) {
    showToast('姓名不能为空', 'error')
    return
  }
  saving.value = true
  try {
    const data = await updateProfile({ ...form })
    if (data) Object.assign(form, normalize(data))
    showToast('个人信息已保存')
  } catch (e) {
    showToast(e.message, 'error')
  } finally {
    saving.value = false
  }
}

onMounted(load)
</script>

<template>
  <div class="adm-card" style="max-width: 880px">
    <div class="adm-card-head">
      <div>
        <h2 class="adm-card-title">个人信息</h2>
        <p class="adm-card-desc">展示在首页、关于我与页脚，保存后刷新前台即可看到</p>
      </div>
      <button
        type="button"
        class="adm-btn adm-btn-primary"
        :disabled="saving || loading"
        @click="save"
      >
        {{ saving ? '保存中…' : '保存修改' }}
      </button>
    </div>

    <div v-if="loading" class="adm-loading">正在加载个人信息…</div>

    <div v-else-if="error" class="adm-empty">
      <strong>加载失败</strong>
      {{ error }}
      <div style="margin-top: 14px">
        <button type="button" class="adm-btn adm-btn-ghost" @click="load">重试</button>
      </div>
    </div>

    <div v-else class="adm-card-pad">
      <div class="adm-form-grid cols-2">
        <label class="adm-field">
          <span class="adm-label">姓名 <em>*</em></span>
          <input v-model="form.name" class="adm-input" placeholder="展示在首页大标题" />
        </label>

        <label class="adm-field">
          <span class="adm-label">头衔 / 身份</span>
          <input v-model="form.title" class="adm-input" placeholder="例如：计算机科学与技术专业 · 大二学生" />
        </label>

        <label class="adm-field">
          <span class="adm-label">头像（emoji）</span>
          <input v-model="form.avatar" class="adm-input" placeholder="例如 🧑‍💻" />
        </label>

        <label class="adm-field">
          <span class="adm-label">所在城市</span>
          <input v-model="form.location" class="adm-input" placeholder="选填" />
        </label>

        <label class="adm-field">
          <span class="adm-label">邮箱</span>
          <input v-model="form.email" class="adm-input" placeholder="留空则前台不显示邮箱" />
        </label>

        <label class="adm-field">
          <span class="adm-label">GitHub 主页</span>
          <input v-model="form.github" class="adm-input" placeholder="https://github.com/..." />
        </label>

        <label class="adm-field" style="grid-column: 1 / -1">
          <span class="adm-label">技能标签</span>
          <input v-model="form.skills" class="adm-input" placeholder="用英文逗号分隔，例如：Java,Spring Boot,Vue" />
          <span class="adm-hint">首页技能胶囊和「掌握技能」统计都来自这里，务必用英文逗号分隔</span>
        </label>

        <label class="adm-field" style="grid-column: 1 / -1">
          <span class="adm-label">个人简介</span>
          <textarea v-model="form.bio" class="adm-textarea" rows="4" placeholder="一句话介绍自己"></textarea>
        </label>
      </div>
    </div>
  </div>
</template>
