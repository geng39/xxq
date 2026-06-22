import request from './request'

export interface UserInfo {
  id: number
  username: string
  realName: string
  email?: string
  phone?: string
  avatar?: string
  gender?: number
  role: string
  status: number
  lastLogin?: string
  createTime: string
}

export interface PageResult<T> {
  total: number
  current: number
  size: number
  pages: number
  records: T[]
}

export interface CreateUserParams {
  username: string
  password: string
  realName: string
  email?: string
  phone?: string
  role: string
}

export const userApi = {
  getInfo: () =>
    request.get<any, { data: UserInfo }>('/user/info'),

  updateInfo: (data: Partial<UserInfo>) =>
    request.put('/user/info', data),

  changePassword: (oldPassword: string, newPassword: string) =>
    request.put('/user/password', { oldPassword, newPassword }),

  listUsers: (params: { current?: number; size?: number; keyword?: string; role?: string }) =>
    request.get<any, { data: PageResult<UserInfo> }>('/user/list', { params }),

  listStudents: (params?: { current?: number; size?: number; keyword?: string }) =>
    request.get<any, { data: PageResult<UserInfo> }>('/user/students', { params }),

  updateStatus: (userId: number, status: number) =>
    request.put(`/user/${userId}/status/${status}`),

  resetPassword: (userId: number, newPassword: string) =>
    request.put(`/user/${userId}/reset-password`, { newPassword }),

  createUser: (data: CreateUserParams) =>
    request.post('/user', data),
}
