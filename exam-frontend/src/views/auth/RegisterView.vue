<template>
  <div class="auth-root">
    <!-- Left Panel (same as login) -->
    <div class="auth-panel-left">
      <div class="panel-inner">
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

        <div class="join-block">
          <div class="join-number">10,000+</div>
          <div class="join-label">师生正在使用</div>
          <div class="join-avatars">
            <div class="avatar-dot" v-for="i in 5" :key="i" :style="{ background: avatarColors[i-1], left: (i-1)*22 + 'px' }">{{ avatarInitials[i-1] }}</div>
          </div>
        </div>

        <div class="steps-block">
          <div class="step-title">三步开始使用</div>
          <div class="step-item" v-for="(s, i) in steps" :key="i">
            <div class="step-num">{{ i + 1 }}</div>
            <span>{{ s }}</span>
          </div>
        </div>

        <div class="panel-footer">基于 Spring AI · 遗传算法 · Vue 3</div>
      </div>
      <div class="grid-overlay"></div>
      <div class="orb orb-1"></div>
      <div class="orb orb-2"></div>
    </div>

    <!-- Right Panel -->
    <div class="auth-panel-right">
      <div class="register-card">
        <div class="card-header">
          <h2>创建账户</h2>
          <p>加入 AI 智能考试系统，开始智能学习之旅</p>
        </div>

        <el-form
          ref="formRef"
          :model="form"
          :rules="rules"
          class="reg-form"
          label-position="top"
        >
          <!-- Row 1: username + realName -->
          <div class="form-row">
            <el-form-item label="用户名" prop="username">
              <div class="input-wrapper">
                <el-icon class="input-icon"><User /></el-icon>
                <el-input v-model="form.username" placeholder="3-20位字母数字" class="custom-input" />
              </div>
            </el-form-item>
            <el-form-item label="真实姓名" prop="realName">
              <div class="input-wrapper">
                <el-icon class="input-icon"><Avatar /></el-icon>
                <el-input v-model="form.realName" placeholder="请输入真实姓名" class="custom-input" />
              </div>
            </el-form-item>
          </div>

          <!-- Row 2: password + confirm -->
          <div class="form-row">
            <el-form-item label="密码" prop="password">
              <div class="input-wrapper">
                <el-icon class="input-icon"><Lock /></el-icon>
                <el-input v-model="form.password" type="password" placeholder="至少6位" show-password class="custom-input" />
              </div>
            </el-form-item>
            <el-form-item label="确认密码" prop="confirmPassword">
              <div class="input-wrapper">
                <el-icon class="input-icon"><Lock /></el-icon>
                <el-input v-model="form.confirmPassword" type="password" placeholder="再次输入密码" show-password class="custom-input" />
              </div>
            </el-form-item>
          </div>

          <!-- Email -->
          <el-form-item label="邮箱（选填）" prop="email">
            <div class="input-wrapper">
              <el-icon class="input-icon"><Message /></el-icon>
              <el-input v-model="form.email" placeholder="your@email.com" class="custom-input" />
            </div>
          </el-form-item>

          <!-- Role -->
          <el-form-item label="注册身份" prop="role">
            <div class="role-selector">
              <div
                v-for="r in roles"
                :key="r.value"
                class="role-option"
                :class="{ active: form.role === r.value }"
                @click="form.role = r.value"
              >
                <div class="role-icon">
                  <component :is="r.icon" />
                </div>
                <div class="role-info">
                  <div class="role-name">{{ r.label }}</div>
                  <div class="role-desc">{{ r.desc }}</div>
                </div>
                <div class="role-check" v-if="form.role === r.value">
                  <el-icon><Check /></el-icon>
                </div>
              </div>
            </div>
          </el-form-item>

          <button class="register-btn" :class="{ loading }" @click.prevent="handleRegister" :disabled="loading">
            <span v-if="!loading" class="btn-content">
              <el-icon><Plus /></el-icon>
              创建账户
            </span>
            <span v-else class="btn-content">
              <span class="spinner"></span>
              注册中…
            </span>
          </button>
        </el-form>

        <div class="card-footer">
          <span>已有账户？</span>
          <router-link to="/login" class="login-link">立即登录</router-link>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, type FormInstance } from 'element-plus'
import { User, Lock, Avatar, Message, Check, Plus, Reading, UserFilled } from '@element-plus/icons-vue'
import { authApi } from '@/api/auth'

const router = useRouter()
const formRef = ref<FormInstance>()
const loading = ref(false)

const form = reactive({
  username: '',
  password: '',
  confirmPassword: '',
  realName: '',
  email: '',
  role: 'STUDENT',
})

const validateConfirmPassword = (_rule: unknown, value: string, callback: (err?: Error) => void) => {
  if (value !== form.password) {
    callback(new Error('两次输入的密码不一致'))
  } else {
    callback()
  }
}

const rules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 20, message: '用户名长度为3-20位', trigger: 'blur' },
    { pattern: /^[a-zA-Z0-9_]+$/, message: '只能包含字母、数字和下划线', trigger: 'blur' },
  ],
  realName: [{ required: true, message: '请输入真实姓名', trigger: 'blur' }],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码至少6位', trigger: 'blur' },
  ],
  confirmPassword: [
    { required: true, message: '请确认密码', trigger: 'blur' },
    { validator: validateConfirmPassword, trigger: 'blur' },
  ],
  email: [{ type: 'email' as const, message: '请输入有效的邮箱地址', trigger: 'blur' }],
}

const roles = [
  { value: 'STUDENT', label: '学生', desc: '参加考试、查看错题、AI答疑', icon: Reading },
  { value: 'TEACHER', label: '教师', desc: '出题组卷、发布考试、批改成绩', icon: UserFilled },
]

const avatarColors = ['#3b82f6', '#10b981', '#f59e0b', '#ef4444', '#8b5cf6']
const avatarInitials = ['李', '王', '张', '刘', '陈']

const steps = [
  '注册账户，选择学生或教师身份',
  '教师出题组卷，学生参加考试',
  'AI 智能批改，查看详细分析报告',
]

async function handleRegister() {
  if (!formRef.value) return
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return

  loading.value = true
  try {
    await authApi.register({
      username: form.username,
      password: form.password,
      realName: form.realName,
      email: form.email || undefined,
      role: form.role,
    })
    ElMessage.success('注册成功！请登录')
    router.push('/login')
  } catch {
    // handled in interceptor
  } finally {
    loading.value = false
  }
}
</script>

<style scoped lang="scss">
@import url('https://fonts.googleapis.com/css2?family=Sora:wght@300;400;500;600;700&display=swap');
* { font-family: 'Sora', 'PingFang SC', sans-serif; }

.auth-root {
  display: flex;
  min-height: 100vh;
  background: #f0f4ff;
}

.auth-panel-left {
  position: relative;
  width: 42%;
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
}
.orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(60px);
  opacity: 0.35;
}
.orb-1 { width: 320px; height: 320px; background: #38bdf8; top: -60px; right: -60px; }
.orb-2 { width: 240px; height: 240px; background: #6366f1; bottom: -40px; left: -30px; }

.panel-inner {
  position: relative;
  z-index: 2;
  padding: 48px 40px;
  display: flex;
  flex-direction: column;
  gap: 32px;
  width: 100%;
  max-width: 400px;
}

.logo-block {
  display: flex;
  align-items: center;
  gap: 16px;
  animation: fadeSlideUp 0.6s ease both;
}
.logo-icon { width: 52px; height: 52px; filter: drop-shadow(0 4px 16px rgba(56,189,248,0.5)); }
.logo-text h1 { font-size: 20px; font-weight: 700; color: #fff; letter-spacing: -0.3px; }
.logo-text p { font-size: 11px; font-weight: 300; color: rgba(255,255,255,0.5); letter-spacing: 1px; text-transform: uppercase; margin-top: 2px; }

.join-block {
  background: rgba(255,255,255,0.1);
  border: 1px solid rgba(255,255,255,0.15);
  border-radius: 16px;
  padding: 20px 22px;
  animation: fadeSlideUp 0.6s ease 0.1s both;
}
.join-number { font-size: 32px; font-weight: 700; color: #fff; }
.join-label { font-size: 13px; color: rgba(255,255,255,0.6); margin-top: 2px; }
.join-avatars { position: relative; height: 32px; margin-top: 14px; }
.avatar-dot {
  position: absolute;
  width: 30px;
  height: 30px;
  border-radius: 50%;
  border: 2px solid rgba(255,255,255,0.3);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 11px;
  font-weight: 600;
  color: #fff;
}

.steps-block { animation: fadeSlideUp 0.6s ease 0.2s both; }
.step-title { font-size: 12px; color: rgba(255,255,255,0.5); text-transform: uppercase; letter-spacing: 0.8px; margin-bottom: 12px; }
.step-item { display: flex; align-items: center; gap: 12px; margin-bottom: 10px; font-size: 13px; color: rgba(255,255,255,0.8); }
.step-num {
  width: 24px; height: 24px; border-radius: 50%;
  background: rgba(56,189,248,0.3);
  border: 1px solid rgba(56,189,248,0.5);
  color: #7dd3fc;
  display: flex; align-items: center; justify-content: center;
  font-size: 11px; font-weight: 700; flex-shrink: 0;
}

.panel-footer { font-size: 11px; color: rgba(255,255,255,0.3); text-align: center; }

/* ---- RIGHT ---- */
.auth-panel-right {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 32px 24px;
  overflow-y: auto;
}

.register-card {
  width: 100%;
  max-width: 520px;
  background: #fff;
  border-radius: 24px;
  box-shadow: 0 8px 40px rgba(26, 86, 219, 0.1), 0 2px 8px rgba(0,0,0,0.06);
  padding: 40px 40px 32px;
  animation: fadeSlideUp 0.5s ease 0.1s both;
}

.card-header {
  margin-bottom: 28px;
  h2 { font-size: 24px; font-weight: 700; color: #1e293b; letter-spacing: -0.5px; }
  p { font-size: 13px; color: #94a3b8; margin-top: 5px; }
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
}

.input-wrapper {
  position: relative;
  .input-icon {
    position: absolute;
    left: 13px; top: 50%;
    transform: translateY(-50%);
    color: #94a3b8; font-size: 15px;
    z-index: 1; pointer-events: none;
  }
}
:deep(.custom-input .el-input__wrapper) {
  padding-left: 38px;
  border-radius: 10px;
  box-shadow: 0 0 0 1px #e2e8f0;
  height: 44px;
  &:hover, &.is-focus { box-shadow: 0 0 0 2px #1a56db; }
}
:deep(.el-form-item__label) {
  font-size: 13px;
  font-weight: 500;
  color: #475569;
  padding-bottom: 6px;
}
:deep(.el-form-item) { margin-bottom: 16px; }

.role-selector {
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.role-option {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 14px 16px;
  border: 2px solid #e2e8f0;
  border-radius: 12px;
  cursor: pointer;
  transition: border-color 0.2s, background 0.2s;

  &:hover { border-color: #93c5fd; background: #f0f7ff; }
  &.active { border-color: #1a56db; background: #eff6ff; }
}
.role-icon {
  width: 38px; height: 38px;
  border-radius: 10px;
  background: #dbeafe;
  color: #1d4ed8;
  display: flex; align-items: center; justify-content: center;
  font-size: 18px;
  .active & { background: #1a56db; color: #fff; }
}
.role-name { font-size: 14px; font-weight: 600; color: #1e293b; }
.role-desc { font-size: 12px; color: #94a3b8; margin-top: 2px; }
.role-check { margin-left: auto; color: #1a56db; font-size: 18px; }

.register-btn {
  width: 100%;
  height: 48px;
  border: none;
  border-radius: 12px;
  background: linear-gradient(135deg, #1a56db 0%, #0ea5e9 100%);
  color: #fff;
  font-size: 15px;
  font-weight: 600;
  font-family: 'Sora', sans-serif;
  cursor: pointer;
  margin-top: 8px;
  transition: opacity 0.2s, transform 0.15s, box-shadow 0.2s;
  box-shadow: 0 4px 16px rgba(26, 86, 219, 0.35);
  position: relative;
  overflow: hidden;

  &::before {
    content: '';
    position: absolute;
    inset: 0;
    background: linear-gradient(135deg, rgba(255,255,255,0.15) 0%, transparent 60%);
  }
  &:hover:not(:disabled) { opacity: 0.92; transform: translateY(-1px); box-shadow: 0 6px 24px rgba(26, 86, 219, 0.4); }
  &:disabled { opacity: 0.7; cursor: not-allowed; }
}
.btn-content { display: flex; align-items: center; justify-content: center; gap: 8px; position: relative; }
.spinner {
  width: 16px; height: 16px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: #fff;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
}

.card-footer { text-align: center; margin-top: 20px; font-size: 14px; color: #94a3b8; }
.login-link { color: #1a56db; font-weight: 600; margin-left: 6px; text-decoration: none; &:hover { text-decoration: underline; } }

@keyframes fadeSlideUp {
  from { opacity: 0; transform: translateY(20px); }
  to   { opacity: 1; transform: translateY(0); }
}
@keyframes spin { to { transform: rotate(360deg); } }
</style>
