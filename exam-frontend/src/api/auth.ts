import request from './request'

export interface LoginRequest {
  username: string
  password: string
}

export interface RegisterRequest {
  username: string
  password: string
  realName: string
  email?: string
  role?: string
}

export interface ForgotPasswordRequest {
  username: string
  realName: string
  newPassword: string
}

export interface LoginResponse {
  token: string
  refreshToken: string
  userId: number
  username: string
  realName: string
  role: string
  avatar?: string
  expiresIn: number
}

export const authApi = {
  login: (data: LoginRequest) =>
    request.post<any, { data: LoginResponse }>('/auth/login', data),

  register: (data: RegisterRequest) =>
    request.post('/auth/register', data),

  logout: () =>
    request.post('/auth/logout'),

  forgotPassword: (data: ForgotPasswordRequest) =>
    request.post('/auth/forgot-password', data),

  refreshToken: (refreshToken: string) =>
    request.post<any, { data: LoginResponse }>('/auth/refresh', null, {
      params: { refreshToken },
    }),
}
