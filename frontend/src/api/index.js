import axios from 'axios'

const http = axios.create({ baseURL: '/api', timeout: 8000 })
const demo = import.meta.env.DEV && import.meta.env.VITE_DEMO === 'true'

async function read(url, selectDemo) {
  if (demo) return selectDemo(await import('../data/fallback'))
  const { data } = await http.get(url)
  if (data?.code !== 200 || !('data' in data)) {
    const error = new Error('接口响应异常')
    error.status = data?.code
    throw error
  }
  return data.data
}

export const getProfile = async () => (await read('/profile', d => d.fallbackProfile)) ?? {}
export const getProjects = () => read('/projects', d => d.fallbackProjects)
export const getArticles = () => read('/articles', d => d.fallbackArticles)

export async function getArticle(id) {
  if (!/^[1-9]\d*$/.test(id)) return null
  try {
    return await read(`/articles/${id}`, d => d.fallbackArticles.find(a => a.id === Number(id)))
  } catch (error) {
    if ((error.response?.status ?? error.status) === 404) return null
    throw error
  }
}
