import { onMounted, ref } from 'vue'

// 切换文章时，忽略较早发出的请求，防止旧内容覆盖新页面。
export function useLoad(fetchData, initial) {
  const data = ref(initial)
  const loading = ref(true)
  const failed = ref(false)
  let request = 0

  async function load() {
    const current = ++request
    loading.value = true
    failed.value = false
    try {
      const result = await fetchData()
      if (current === request) data.value = result
    } catch {
      if (current === request) failed.value = true
    } finally {
      if (current === request) loading.value = false
    }
  }

  onMounted(load)
  return { data, loading, failed, load }
}
