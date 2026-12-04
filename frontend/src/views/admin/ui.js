import { reactive } from 'vue'

/* ---------- 轻量 Toast ---------- */
export const toastState = reactive({ list: [] })
let toastSeed = 0

export function showToast(message, type = 'success') {
  const id = ++toastSeed
  toastState.list.push({ id, message, type })
  setTimeout(() => {
    const index = toastState.list.findIndex((t) => t.id === id)
    if (index > -1) toastState.list.splice(index, 1)
  }, 2600)
}

/* ---------- 确认框 ---------- */
export const confirmState = reactive({
  open: false,
  title: '确认操作',
  message: '',
  danger: true,
  _resolve: null,
})

export function confirmDialog({ title = '确认操作', message = '', danger = true } = {}) {
  confirmState.open = true
  confirmState.title = title
  confirmState.message = message
  confirmState.danger = danger
  return new Promise((resolve) => {
    confirmState._resolve = resolve
  })
}

export function resolveConfirm(value) {
  confirmState.open = false
  const resolve = confirmState._resolve
  confirmState._resolve = null
  if (resolve) resolve(value)
}
