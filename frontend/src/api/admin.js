import axios from 'axios'
import { csrfHeaders } from './auth'

// 管理端请求实例：不走兜底数据，失败直接抛错交给页面提示
const http = axios.create({
  baseURL: '/api/admin',
  timeout: 10000,
})

http.interceptors.request.use(async (config) => {
  if (config.method !== 'get') Object.assign(config.headers, await csrfHeaders())
  return config
})

http.interceptors.response.use(
  (res) => {
    const body = res.data
    if (body && body.code === 200) {
      return body.data
    }
    const msg = (body && body.message) || '请求失败'
    return Promise.reject(new Error(msg))
  },
  (err) => {
    let msg = '网络异常，请稍后重试'
    if ([401, 403].includes(err.response?.status)) {
      window.location.replace('/admin/login')
      msg = '登录已失效，请重新登录'
    } else if (err.code === 'ECONNABORTED') {
      msg = '请求超时，请检查后端服务'
    } else if (err.response) {
      msg = (err.response.data && err.response.data.message) || `请求失败（${err.response.status}）`
    } else {
      msg = '无法连接后端服务，请确认后端已启动'
    }
    return Promise.reject(new Error(msg))
  }
)

// 统计
export const getStats = () => http.get('/stats')

// 个人信息
export const getProfile = () => http.get('/profile')
export const updateProfile = (data) => http.put('/profile', data)

// 作品
export const getProjects = () => http.get('/projects')
export const createProject = (data) => http.post('/projects', data)
export const updateProject = (id, data) => http.put(`/projects/${id}`, data)
export const deleteProject = (id) => http.delete(`/projects/${id}`)

// 文章
export const getArticles = (keyword) => http.get('/articles', { params: { keyword } })
export const getArticle = (id) => http.get(`/articles/${id}`)
export const createArticle = (data) => http.post('/articles', data)
export const updateArticle = (id, data) => http.put(`/articles/${id}`, data)
export const deleteArticle = (id) => http.delete(`/articles/${id}`)
