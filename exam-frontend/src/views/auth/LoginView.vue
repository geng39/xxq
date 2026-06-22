<template>
  <div class="auth-root">
    <!-- Left Panel -->
    <div class="auth-panel-left">
      <div class="panel-inner">
        <!-- Logo -->
        <div class="logo-block">
          <div class="logo-icon">
            <svg viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
              <rect width="48" height="48" rx="14" fill="rgba(255,255,255,0.15)"/>
              <path d="M14 34L20 18L26 28L30 22L36 34H14Z" fill="none" stroke="white" stroke-width="2.2" stroke-linejoin="round"/>
              <circle cx="34" cy="14" r="5" fill="#38bdf8" opacity="0.9"/>
              <path d="M34 11V17M31 14H37" stroke="white" stroke-width="1.8" stroke-linecap="round"/>
            </svg>
          </div>
          <div class="logo-text">
            <h1>AI 智能考试系统</h1>
            <p>Intelligent Examination Platform</p>
          </div>
        </div>

        <!-- Feature cards -->
        <div class="feature-list">
          <div class="feature-card" v-for="(feat, i) in features" :key="i" :style="{ animationDelay: `${0.1 + i * 0.12}s` }">
            <div class="feat-icon-wrap">
              <component :is="feat.icon" class="feat-icon" />
            </div>
            <div class="feat-text">
              <span class="feat-title">{{ feat.title }}</span>
              <span class="feat-desc">{{ feat.desc }}</span>
            </div>
          </div>
        </div>

        <!-- Bottom badge -->
        <div class="panel-footer">
          <span>基于 Spring AI · 遗传算法 · Vue 3</span>
        </div>
      </div>

      <!-- Decorative grid -->
      <div class="grid-overlay"></div>
      <!-- Orbs -->
      <div class="orb orb-1"></div>
      <div class="orb orb-2"></div>
    </div>

    <!-- Right Panel -->
    <div class="auth-panel-right">
      <div class="login-card">
        <div class="card-header">
          <h2>欢迎回来</h2>
          <p>登录您的账户以继续</p>
        </div>

        <el-form
          ref="formRef"
          :model="form"
          :rules="rules"
          class="login-form"
          @keyup.enter="handleLogin"
        >
          <el-form-item prop="username">
            <div class="input-wrapper">
              <el-icon class="input-icon"><User /></el-icon>
              <el-input
                v-model="form.username"
                placeholder="请输入用户名"
                class="custom-input"
                :disabled="loading"
              />
            </div>
          </el-form-item>

          <el-form-item prop="password">
            <div class="input-wrapper">
              <el-icon class="input-icon"><Lock /></el-icon>
              <el-input
                v-model="form.password"
                type="password"
                placeholder="请输入密码"
                show-password
                class="custom-input"
                :disabled="loading"
              />
            </div>
          </el-form-item>

          <div class="form-options">
            <el-checkbox v-model="rememberMe">记住我</el-checkbox>
            <a class="forgot-link" href="#" @click.prevent="forgotDialogVisible = true">忘记密码？</a>
          </div>

          <button class="login-btn" :class="{ loading }" @click.prevent="handleLogin" :disabled="loading">
            <span v-if="!loading" class="btn-content">
              <el-icon><Right /></el-icon>
              登 录
            </span>
            <span v-else class="btn-content">
              <span class="spinner"></span>
              登录中…
            </span>
          </button>
        </el-form>

        <div class="card-footer">
          <span>还没有账号？</span>
          <router-link to="/register" class="register-link">立即注册</router-link>
        </div>

        <!-- Demo accounts hint -->
        <div class="demo-hint">
          <div class="hint-title">演示账号</div>
          <div class="hint-accounts">
            <span @click="fillDemo('admin')">管理员</span>
            <span @click="fillDemo('teacher01')">教师</span>
            <span @click="fillDemo('student01')">学生</span>
          </div>
        </div>
      </div>
    </div>

    <el-dialog v-model="forgotDialogVisible" title="忘记密码" width="420px">
      <el-form ref="forgotFormRef" :model="forgotForm" :rules="forgotRules" label-width="86px">
        <el-form-item label="用户名" prop="username">
          <el-input v-model="forgotForm.username" placeholder="请输入用户名" />
        </el-form-item>
        <el-form-item label="真实姓名" prop="realName">
          <el-input v-model="forgotForm.realName" placeholder="请输入真实姓名" />
        </el-form-item>
        <el-form-item label="新密码" prop="newPassword">
          <el-input v-model="forgotForm.newPassword" type="password" show-password placeholder="请输入新密码" />
        </el-form-item>
        <el-form-item label="确认密码" prop="confirmPassword">
          <el-input v-model="forgotForm.confirmPassword" type="password" show-password placeholder="请再次输入新密码" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="forgotDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="forgotLoading" @click="handleForgotPassword">重置密码</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, type FormInstance } from 'element-plus'
import { User, Lock, Right, TrendCharts, DataAnalysis, EditPen } from '@element-plus/icons-vue'
import { authApi } from '@/api/auth'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

const formRef = ref<FormInstance>()
const loading = ref(false)
const rememberMe = ref(false)
const forgotDialogVisible = ref(false)
const forgotLoading = ref(false)
const forgotFormRef = ref<FormInstance>()

const form = reactive({
  username: '',
  password: '',
})

const forgotForm = reactive({
  username: '',
  realName: '',
  newPassword: '',
  confirmPassword: '',
})

const rules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
}

const forgotRules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  realName: [{ required: true, message: '请输入真实姓名', trigger: 'blur' }],
  newPassword: [
    { required: true, message: '请输入新密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少 6 位', trigger: 'blur' },
  ],
  confirmPassword: [
    { required: true, message: '请再次输入新密码', trigger: 'blur' },
    {
      validator: (_rule: any, value: string, callback: (error?: Error) => void) => {
        if (value !== forgotForm.newPassword) {
          callback(new Error('两次输入的密码不一致'))
          return
        }
        callback()
      },
      trigger: 'blur',
    },
  ],
}

const features = [
  {
    icon: TrendCharts,
    title: 'AI 智能出题',
    desc: '基于大语言模型，按知识点自动生成高质量题目',
  },
  {
    icon: DataAnalysis,
    title: '遗传算法组卷',
    desc: '多目标优化，确保难度均衡与知识点全面覆盖',
  },
  {
    icon: EditPen,
    title: '智能批改答疑',
    desc: 'AI 自动批改主观题，提供个性化学习反馈',
  },
]

function fillDemo(type: string) {
  const map: Record<string, { u: string; p: string }> = {
    admin: { u: 'admin', p: '123456' },
    teacher01: { u: 'teacher01', p: '123456' },
    student01: { u: 'student01', p: '123456' },
  }
  if (map[type]) {
    form.username = map[type].u
    form.password = map[type].p
  }
}

async function handleLogin() {
  if (!formRef.value) return
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return

  loading.value = true
  try {
    const res = await authApi.login({ username: form.username, password: form.password })
    authStore.setAuth(res.data)
    ElMessage.success(`欢迎回来，${res.data.realName || res.data.username}！`)
    const redirect = route.query.redirect as string
    router.push(redirect || '/dashboard')
  } catch {
    // error handled in interceptor
  } finally {
    loading.value = false
  }
}

async function handleForgotPassword() {
  if (!forgotFormRef.value) return
  const valid = await forgotFormRef.value.validate().catch(() => false)
  if (!valid) return

  forgotLoading.value = true
  try {
    await authApi.forgotPassword({
      username: forgotForm.username.trim(),
      realName: forgotForm.realName.trim(),
      newPassword: forgotForm.newPassword,
    })
    ElMessage.success('密码已重置，请使用新密码登录')
    form.username = forgotForm.username.trim()
    form.password = forgotForm.newPassword
    forgotDialogVisible.value = false
    Object.assign(forgotForm, { username: '', realName: '', newPassword: '', confirmPassword: '' })
  } catch {
    // error handled in interceptor
  } finally {
    forgotLoading.value = false
  }
}
</script>

<style scoped lang="scss">
@import url('https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700&family=DM+Sans:wght@300;400;500&display=swap');

* { font-family: 'Sora', 'PingFang SC', sans-serif; }

.auth-root {
  display: flex;
  min-height: 100vh;
  background: #f0f4ff;
}

/* ---- LEFT PANEL ---- */
.auth-panel-left {
  position: relative;
  width: 48%;
  background: linear-gradient(145deg, #0f2460 0%, #1a56db 55%, #0ea5e9 100%);
  display: flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  flex-shrink: 0;

  @media (max-width: 900px) { display: none; }
}

.grid-overlay {
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(rgba(255,255,255,0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255,255,255,0.04) 1px, transparent 1px);
  background-size: 40px 40px;
  pointer-events: none;
}

.orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
  pointer-events: none;
  opacity: 0.35;
}
.orb-1 {
  width: 360px; height: 360px;
  background: #38bdf8;
  top: -80px; right: -80px;
}
.orb-2 {
  width: 280px; height: 280px;
  background: #6366f1;
  bottom: -60px; left: -40px;
}

.panel-inner {
  position: relative;
  z-index: 2;
  padding: 48px 40px;
  display: flex;
  flex-direction: column;
  gap: 36px;
  width: 100%;
  max-width: 420px;
}

.logo-block {
  display: flex;
  align-items: center;
  gap: 16px;
  animation: fadeSlideUp 0.6s ease both;
}

.logo-icon {
  width: 56px;
  height: 56px;
  flex-shrink: 0;
  filter: drop-shadow(0 4px 16px rgba(56,189,248,0.5));
}

.logo-text h1 {
  font-size: 22px;
  font-weight: 700;
  color: #fff;
  letter-spacing: -0.3px;
  line-height: 1.2;
}
.logo-text p {
  font-size: 11px;
  font-weight: 300;
  color: rgba(255,255,255,0.55);
  letter-spacing: 1px;
  text-transform: uppercase;
  margin-top: 2px;
}

.feature-list {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.feature-card {
  display: flex;
  align-items: flex-start;
  gap: 14px;
  background: rgba(255,255,255,0.08);
  backdrop-filter: blur(8px);
  border: 1px solid rgba(255,255,255,0.14);
  border-radius: 14px;
  padding: 16px 18px;
  animation: fadeSlideUp 0.6s ease both;
  transition: background 0.2s, transform 0.2s;

  &:hover {
    background: rgba(255,255,255,0.13);
    transform: translateX(4px);
  }
}

.feat-icon-wrap {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  background: rgba(56,189,248,0.2);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}
.feat-icon {
  font-size: 18px;
  color: #7dd3fc;
}
.feat-text {
  display: flex;
  flex-direction: column;
  gap: 3px;
}
.feat-title {
  font-size: 14px;
  font-weight: 600;
  color: #fff;
}
.feat-desc {
  font-size: 12px;
  color: rgba(255,255,255,0.6);
  line-height: 1.5;
}

.panel-footer {
  font-size: 11px;
  color: rgba(255,255,255,0.35);
  text-align: center;
  letter-spacing: 0.5px;
}

/* ---- RIGHT PANEL ---- */
.auth-panel-right {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 40px 24px;
  background: #f0f4ff;
}

.login-card {
  width: 100%;
  max-width: 420px;
  background: #fff;
  border-radius: 24px;
  box-shadow: 0 8px 40px rgba(26, 86, 219, 0.1), 0 2px 8px rgba(0,0,0,0.06);
  padding: 44px 40px 36px;
  animation: fadeSlideUp 0.5s ease 0.1s both;
}

.card-header {
  margin-bottom: 32px;

  h2 {
    font-size: 26px;
    font-weight: 700;
    color: #1e293b;
    letter-spacing: -0.5px;
  }
  p {
    font-size: 14px;
    color: #94a3b8;
    margin-top: 6px;
    font-weight: 400;
  }
}

.input-wrapper {
  position: relative;
  width: 100%;

  .input-icon {
    position: absolute;
    left: 14px;
    top: 50%;
    transform: translateY(-50%);
    color: #94a3b8;
    font-size: 16px;
    z-index: 1;
    pointer-events: none;
  }
}

:deep(.custom-input .el-input__wrapper) {
  padding-left: 40px;
  border-radius: 10px;
  box-shadow: 0 0 0 1px #e2e8f0;
  height: 48px;
  transition: box-shadow 0.2s;

  &:hover, &.is-focus {
    box-shadow: 0 0 0 2px #1a56db;
  }
}

:deep(.el-form-item) {
  margin-bottom: 18px;
}
:deep(.el-form-item__error) {
  font-size: 12px;
}

.form-options {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin: 4px 0 20px;
}

.forgot-link {
  font-size: 13px;
  color: #1a56db;
  text-decoration: none;
  &:hover { text-decoration: underline; }
}

.login-btn {
  width: 100%;
  height: 50px;
  border: none;
  border-radius: 12px;
  background: linear-gradient(135deg, #1a56db 0%, #0ea5e9 100%);
  color: #fff;
  font-size: 15px;
  font-weight: 600;
  font-family: 'Sora', sans-serif;
  cursor: pointer;
  transition: opacity 0.2s, transform 0.15s, box-shadow 0.2s;
  box-shadow: 0 4px 16px rgba(26, 86, 219, 0.35);
  position: relative;
  overflow: hidden;

  &:hover:not(:disabled) {
    opacity: 0.92;
    transform: translateY(-1px);
    box-shadow: 0 6px 24px rgba(26, 86, 219, 0.4);
  }
  &:active:not(:disabled) { transform: translateY(0); }
  &:disabled { opacity: 0.7; cursor: not-allowed; }

  &::before {
    content: '';
    position: absolute;
    inset: 0;
    background: linear-gradient(135deg, rgba(255,255,255,0.15) 0%, transparent 60%);
  }
}

.btn-content {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  position: relative;
}

.spinner {
  width: 16px;
  height: 16px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}

.card-footer {
  text-align: center;
  margin-top: 24px;
  font-size: 14px;
  color: #94a3b8;
}
.register-link {
  color: #1a56db;
  font-weight: 600;
  margin-left: 6px;
  text-decoration: none;
  &:hover { text-decoration: underline; }
}

.demo-hint {
  margin-top: 20px;
  padding: 14px 16px;
  background: #f8faff;
  border: 1px dashed #c7d7f7;
  border-radius: 10px;
}
.hint-title {
  font-size: 11px;
  color: #94a3b8;
  margin-bottom: 8px;
  text-transform: uppercase;
  letter-spacing: 0.8px;
}
.hint-accounts {
  display: flex;
  gap: 8px;

  span {
    padding: 4px 12px;
    background: #dbeafe;
    color: #1d4ed8;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 500;
    cursor: pointer;
    transition: background 0.15s;
    &:hover { background: #bfdbfe; }
  }
}

@keyframes fadeSlideUp {
  from { opacity: 0; transform: translateY(20px); }
  to   { opacity: 1; transform: translateY(0); }
}
@keyframes spin {
  to { transform: rotate(360deg); }
}
</style>
