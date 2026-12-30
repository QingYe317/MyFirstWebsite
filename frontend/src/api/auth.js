import axios from 'axios'

const auth = axios.create({ baseURL: '/api/auth', timeout: 10000 })

export async function getSession() {
  const { data } = await auth.get('/session')
  if (!data?.csrfToken || typeof data.authenticated !== 'boolean') {
    throw new Error('登录服务响应异常')
  }
  return data
}

// Spring 在登录和退出后都会更换 CSRF 令牌，每次写入前获取当前会话的令牌。
export async function csrfHeaders() {
  const { csrfToken } = await getSession()
  return { 'X-CSRF-TOKEN': csrfToken }
}

export async function login(username, password) {
  await auth.post('/login', new URLSearchParams({ username, password }), {
    headers: await csrfHeaders(),
  })
}

export async function logout() {
  await auth.post('/logout', null, { headers: await csrfHeaders() })
}
