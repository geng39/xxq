<template>
  <div class="profile-page">

    <!-- ===== Hero 顶部卡片 ===== -->
    <div class="hero-card">
      <div class="hero-bg-pattern"></div>
      <div class="hero-content">
        <div class="avatar-ring">
          <div class="avatar-inner">
            {{ (form.realName || authStore.userInfo?.username || '?').charAt(0).toUpperCase() }}
          </div>
          <div class="avatar-status"></div>
        </div>
        <div class="hero-info">
          <h1 class="hero-name">{{ form.realName || authStore.userInfo?.username }}</h1>
          <p class="hero-username">@{{ authStore.userInfo?.username }}</p>
          <div class="hero-badges">
            <span class="role-badge" :class="`role-${authStore.role.toLowerCase()}`">
              <span class="badge-dot"></span>
              {{ roleLabel[authStore.role] }}
            </span>
            <span class="uid-badge">ID: {{ authStore.userInfo?.userId || '—' }}</span>
          </div>
        </div>
        <div class="hero-decoration">
          <div class="deco-circle c1"></div>
          <div class="deco-circle c2"></div>
          <div class="deco-circle c3"></div>
        </div>
      </div>
    </div>

    <!-- ===== 学生统计卡片 ===== -->
    <div v-if="authStore.role === 'STUDENT'" class="stats-row">
      <div class="stat-card" v-for="s in statCards" :key="s.key">
        <div class="stat-icon" :style="{ background: s.bg }">
          <component :is="s.icon" />
        </div>
        <div class="stat-body">
          <div class="stat-val" :style="{ color: s.color }">
            <template v-if="statsLoading">
              <div class="stat-skeleton"></div>
            </template>
            <template v-else>{{ s.display }}</template>
          </div>
          <div class="stat-label">{{ s.label }}</div>
        </div>
      </div>
    </div>

    <div class="content-grid">
      <!-- ===== 基本信息 ===== -->
      <div class="form-card">
        <div class="card-header">
          <div class="card-icon blue">
            <svg viewBox="0 0 24 24" fill="none" width="16" height="16"><path d="M20 21v-2a4 4 0 00-4-4H8a4 4 0 00-4 4v2" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><circle cx="12" cy="7" r="4" stroke="currentColor" stroke-width="2"/></svg>
          </div>
          <h3>基本信息</h3>
        </div>

        <div class="form-grid">
          <div class="form-field disabled">
            <label>用户名</label>
            <div class="field-input locked">
              <span>{{ authStore.userInfo?.username }}</span>
              <svg viewBox="0 0 24 24" fill="none" width="14" height="14"><rect x="3" y="11" width="18" height="11" rx="2" stroke="currentColor" stroke-width="2"/><path d="M7 11V7a5 5 0 0110 0v4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
            </div>
          </div>

          <div class="form-field">
            <label>真实姓名</label>
            <input v-model="form.realName" class="field-input" placeholder="请输入真实姓名" />
          </div>

          <div class="form-field">
            <label>邮箱地址</label>
            <input v-model="form.email" class="field-input" type="email" placeholder="请输入邮箱" />
          </div>

          <div class="form-field">
            <label>手机号码</label>
            <input v-model="form.phone" class="field-input" type="tel" placeholder="请输入手机号" />
          </div>

          <div class="form-field full">
            <label>性别</label>
            <div class="gender-group">
              <label class="gender-opt" :class="{ active: form.gender === 0 }">
                <input type="radio" :value="0" v-model="form.gender" />
                <span>保密</span>
              </label>
              <label class="gender-opt" :class="{ active: form.gender === 1 }">
                <input type="radio" :value="1" v-model="form.gender" />
                <span>男</span>
              </label>
              <label class="gender-opt" :class="{ active: form.gender === 2 }">
                <input type="radio" :value="2" v-model="form.gender" />
                <span>女</span>
              </label>
            </div>
          </div>
        </div>

        <div class="card-footer">
          <button class="btn-primary" @click="saveInfo" :disabled="saving">
            <span v-if="saving" class="btn-spinner"></span>
            <svg v-else viewBox="0 0 24 24" fill="none" width="15" height="15"><path d="M19 21H5a2 2 0 01-2-2V5a2 2 0 012-2h11l5 5v11a2 2 0 01-2 2z" stroke="currentColor" stroke-width="2"/><path d="M17 21v-8H7v8M7 3v5h8" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
            {{ saving ? '保存中...' : '保存修改' }}
          </button>
        </div>
      </div>

      <!-- ===== 修改密码 ===== -->
      <div class="form-card">
        <div class="card-header">
          <div class="card-icon orange">
            <svg viewBox="0 0 24 24" fill="none" width="16" height="16"><rect x="3" y="11" width="18" height="11" rx="2" stroke="currentColor" stroke-width="2"/><path d="M7 11V7a5 5 0 0110 0v4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
          </div>
          <h3>修改密码</h3>
        </div>

        <div class="form-grid">
          <div class="form-field full">
            <label>当前密码</label>
            <div class="pwd-wrapper">
              <input
                v-model="pwdForm.oldPassword"
                class="field-input"
                :type="showPwd[0] ? 'text' : 'password'"
                placeholder="请输入当前密码"
              />
              <button class="eye-btn" @click="showPwd[0] = !showPwd[0]" type="button">
                <svg v-if="!showPwd[0]" viewBox="0 0 24 24" fill="none" width="16" height="16"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="2"/></svg>
                <svg v-else viewBox="0 0 24 24" fill="none" width="16" height="16"><path d="M17.94 17.94A10.07 10.07 0 0112 20c-7 0-11-8-11-8a18.45 18.45 0 015.06-5.94M9.9 4.24A9.12 9.12 0 0112 4c7 0 11 8 11 8a18.5 18.5 0 01-2.16 3.19m-6.72-1.07a3 3 0 11-4.24-4.24" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><line x1="1" y1="1" x2="23" y2="23" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
              </button>
            </div>
          </div>

          <div class="form-field">
            <label>新密码</label>
            <div class="pwd-wrapper">
              <input
                v-model="pwdForm.newPassword"
                class="field-input"
                :type="showPwd[1] ? 'text' : 'password'"
                placeholder="请输入新密码"
              />
              <button class="eye-btn" @click="showPwd[1] = !showPwd[1]" type="button">
                <svg v-if="!showPwd[1]" viewBox="0 0 24 24" fill="none" width="16" height="16"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="2"/></svg>
                <svg v-else viewBox="0 0 24 24" fill="none" width="16" height="16"><path d="M17.94 17.94A10.07 10.07 0 0112 20c-7 0-11-8-11-8a18.45 18.45 0 015.06-5.94M9.9 4.24A9.12 9.12 0 0112 4c7 0 11 8 11 8a18.5 18.5 0 01-2.16 3.19m-6.72-1.07a3 3 0 11-4.24-4.24" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><line x1="1" y1="1" x2="23" y2="23" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
              </button>
            </div>
          </div>

          <div class="form-field">
            <label>确认新密码</label>
            <div class="pwd-wrapper">
              <input
                v-model="pwdForm.confirmPassword"
                class="field-input"
                :type="showPwd[2] ? 'text' : 'password'"
                placeholder="请再次输入新密码"
                :class="{ error: pwdForm.confirmPassword && pwdForm.newPassword !== pwdForm.confirmPassword }"
              />
              <button class="eye-btn" @click="showPwd[2] = !showPwd[2]" type="button">
                <svg v-if="!showPwd[2]" viewBox="0 0 24 24" fill="none" width="16" height="16"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="2"/></svg>
                <svg v-else viewBox="0 0 24 24" fill="none" width="16" height="16"><path d="M17.94 17.94A10.07 10.07 0 0112 20c-7 0-11-8-11-8a18.45 18.45 0 015.06-5.94M9.9 4.24A9.12 9.12 0 0112 4c7 0 11 8 11 8a18.5 18.5 0 01-2.16 3.19m-6.72-1.07a3 3 0 11-4.24-4.24" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><line x1="1" y1="1" x2="23" y2="23" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
              </button>
            </div>
            <span v-if="pwdForm.confirmPassword && pwdForm.newPassword !== pwdForm.confirmPassword" class="field-error">两次密码不一致</span>
          </div>
        </div>

        <div class="card-footer">
          <button class="btn-warning" @click="changePwd" :disabled="changingPwd">
            <span v-if="changingPwd" class="btn-spinner"></span>
            <svg v-else viewBox="0 0 24 24" fill="none" width="15" height="15"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
            {{ changingPwd ? '修改中...' : '确认修改' }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, computed } from 'vue'
import { ElMessage } from 'element-plus'
import { useAuthStore } from '@/stores/auth'
import { userApi } from '@/api/user'
import { aiApi } from '@/api/ai'

const authStore = useAuthStore()
const saving = ref(false)
const changingPwd = ref(false)
const statsLoading = ref(true)
const showPwd = reactive([false, false, false])

const roleLabel: Record<string, string> = {
  ADMIN: '管理员',
  TEACHER: '教师',
  STUDENT: '学生',
}

const form = reactive({
  realName: '',
  email: '',
  phone: '',
  avatar: '',
  gender: 0 as number,
})

const pwdForm = reactive({ oldPassword: '', newPassword: '', confirmPassword: '' })

const stats = reactive({ totalExams: 0, avgScore: 0, passRate: 0, mistakeCount: 0 })

const statCards = computed(() => [
  {
    key: 'exams',
    label: '参加考试',
    display: stats.totalExams + ' 次',
    color: '#2563eb',
    bg: 'rgba(37,99,235,0.1)',
    icon: ExamIcon,
  },
  {
    key: 'avg',
    label: '平均分',
    display: stats.avgScore + ' 分',
    color: '#16a34a',
    bg: 'rgba(22,163,74,0.1)',
    icon: ScoreIcon,
  },
  {
    key: 'pass',
    label: '通过率',
    display: (stats.passRate * 100).toFixed(1) + '%',
    color: '#d97706',
    bg: 'rgba(217,119,6,0.1)',
    icon: PassIcon,
  },
  {
    key: 'mistakes',
    label: '错题数',
    display: stats.mistakeCount + ' 题',
    color: '#dc2626',
    bg: 'rgba(220,38,38,0.1)',
    icon: MistakeIcon,
  },
])

// Inline icon components
const ExamIcon = {
  template: `<svg viewBox="0 0 24 24" fill="none" width="20" height="20"><rect x="4" y="2" width="16" height="20" rx="2" stroke="currentColor" stroke-width="2"/><path d="M8 7h8M8 11h8M8 15h5" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>`,
}
const ScoreIcon = {
  template: `<svg viewBox="0 0 24 24" fill="none" width="20" height="20"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/></svg>`,
}
const PassIcon = {
  template: `<svg viewBox="0 0 24 24" fill="none" width="20" height="20"><polyline points="20 6 9 17 4 12" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
}
const MistakeIcon = {
  template: `<svg viewBox="0 0 24 24" fill="none" width="20" height="20"><circle cx="12" cy="12" r="10" stroke="currentColor" stroke-width="2"/><line x1="12" y1="8" x2="12" y2="12" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><line x1="12" y1="16" x2="12.01" y2="16" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>`,
}

onMounted(async () => {
  const res = await userApi.getInfo()
  form.realName = res.data.realName || ''
  form.email = res.data.email || ''
  form.phone = res.data.phone || ''
  form.avatar = res.data.avatar || ''
  form.gender = res.data.gender ?? 0

  if (authStore.role === 'STUDENT') {
    try {
      const sRes = await aiApi.myStats()
      const d = (sRes as any).data
      stats.totalExams = d.totalExams ?? 0
      stats.avgScore = d.avgScore ?? 0
      stats.passRate = d.passRate ?? 0
      stats.mistakeCount = d.mistakeCount ?? 0
    } catch {}
    statsLoading.value = false
  }
})

async function saveInfo() {
  saving.value = true
  try {
    await userApi.updateInfo(form)
    authStore.updateUserInfo({ realName: form.realName, avatar: form.avatar })
    ElMessage.success('信息已更新')
  } finally {
    saving.value = false
  }
}

async function changePwd() {
  if (!pwdForm.oldPassword || !pwdForm.newPassword) return ElMessage.warning('请填写密码')
  if (pwdForm.newPassword !== pwdForm.confirmPassword) return ElMessage.error('两次密码不一致')
  changingPwd.value = true
  try {
    await userApi.changePassword(pwdForm.oldPassword, pwdForm.newPassword)
    ElMessage.success('密码已修改，请重新登录')
    Object.assign(pwdForm, { oldPassword: '', newPassword: '', confirmPassword: '' })
  } finally {
    changingPwd.value = false
  }
}
</script>

<style scoped lang="scss">
@import url('https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700;800&display=swap');

$blue: #2563eb;
$blue-light: #eff6ff;
$green: #16a34a;
$orange: #d97706;
$red: #dc2626;

.profile-page {
  font-family: 'Outfit', 'PingFang SC', 'Microsoft YaHei', sans-serif;
  max-width: 900px;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

/* ===== Hero ===== */
.hero-card {
  position: relative;
  background: linear-gradient(135deg, #1e3a8a 0%, #1d4ed8 45%, #4f46e5 100%);
  border-radius: 20px;
  padding: 36px 40px;
  overflow: hidden;
  box-shadow: 0 8px 32px rgba(30, 58, 138, 0.35);
}

.hero-bg-pattern {
  position: absolute;
  inset: 0;
  background-image:
    radial-gradient(circle at 20% 50%, rgba(255,255,255,0.05) 0%, transparent 50%),
    radial-gradient(circle at 80% 20%, rgba(255,255,255,0.07) 0%, transparent 40%);
  pointer-events: none;
  &::before {
    content: '';
    position: absolute;
    inset: 0;
    background-image: repeating-linear-gradient(
      45deg,
      transparent,
      transparent 20px,
      rgba(255,255,255,0.015) 20px,
      rgba(255,255,255,0.015) 21px
    );
  }
}

.hero-content {
  position: relative;
  display: flex;
  align-items: center;
  gap: 28px;
  z-index: 1;
}

.avatar-ring {
  position: relative;
  flex-shrink: 0;
  width: 88px;
  height: 88px;
  border-radius: 50%;
  padding: 3px;
  background: linear-gradient(135deg, rgba(255,255,255,0.6), rgba(255,255,255,0.2));
}

.avatar-inner {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  background: linear-gradient(135deg, #3b82f6, #8b5cf6);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 32px;
  font-weight: 800;
  color: white;
  letter-spacing: -1px;
}

.avatar-status {
  position: absolute;
  bottom: 5px;
  right: 5px;
  width: 14px;
  height: 14px;
  background: #22c55e;
  border: 2px solid #1e3a8a;
  border-radius: 50%;
}

.hero-info {
  flex: 1;
  min-width: 0;
}

.hero-name {
  font-size: 26px;
  font-weight: 800;
  color: white;
  margin: 0 0 4px;
  letter-spacing: -0.5px;
}

.hero-username {
  font-size: 14px;
  color: rgba(255,255,255,0.55);
  margin: 0 0 12px;
  font-weight: 400;
}

.hero-badges {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.role-badge {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 4px 12px;
  border-radius: 20px;
  font-size: 12px;
  font-weight: 600;
  letter-spacing: 0.3px;

  .badge-dot {
    width: 6px;
    height: 6px;
    border-radius: 50%;
    background: currentColor;
    opacity: 0.8;
  }

  &.role-admin { background: rgba(251,191,36,0.2); color: #fbbf24; border: 1px solid rgba(251,191,36,0.3); }
  &.role-teacher { background: rgba(34,211,238,0.2); color: #22d3ee; border: 1px solid rgba(34,211,238,0.3); }
  &.role-student { background: rgba(74,222,128,0.2); color: #4ade80; border: 1px solid rgba(74,222,128,0.3); }
}

.uid-badge {
  display: inline-flex;
  align-items: center;
  padding: 4px 12px;
  background: rgba(255,255,255,0.1);
  border: 1px solid rgba(255,255,255,0.15);
  border-radius: 20px;
  font-size: 12px;
  color: rgba(255,255,255,0.6);
  font-weight: 500;
}

.hero-decoration {
  position: absolute;
  right: -20px;
  top: -20px;
  pointer-events: none;
}

.deco-circle {
  position: absolute;
  border-radius: 50%;
  border: 1px solid rgba(255,255,255,0.08);

  &.c1 { width: 160px; height: 160px; top: 0; right: 40px; }
  &.c2 { width: 100px; height: 100px; top: 40px; right: 0; background: rgba(255,255,255,0.02); }
  &.c3 { width: 60px; height: 60px; top: 10px; right: 90px; }
}

/* ===== Stats ===== */
.stats-row {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 14px;

  @media (max-width: 640px) {
    grid-template-columns: repeat(2, 1fr);
  }
}

.stat-card {
  background: white;
  border-radius: 14px;
  padding: 18px 20px;
  display: flex;
  align-items: center;
  gap: 14px;
  border: 1px solid #e2e8f0;
  box-shadow: 0 1px 3px rgba(0,0,0,0.04);
  transition: transform 0.2s, box-shadow 0.2s;

  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 20px rgba(0,0,0,0.08);
  }
}

.stat-icon {
  width: 42px;
  height: 42px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  color: inherit;

  svg { opacity: 0.8; }
}

.stat-body { min-width: 0; }

.stat-val {
  font-size: 20px;
  font-weight: 800;
  line-height: 1.2;
  letter-spacing: -0.5px;
}

.stat-label {
  font-size: 12px;
  color: #94a3b8;
  margin-top: 2px;
  font-weight: 500;
}

.stat-skeleton {
  width: 60px;
  height: 22px;
  background: linear-gradient(90deg, #f1f5f9 25%, #e2e8f0 50%, #f1f5f9 75%);
  background-size: 200% 100%;
  animation: shimmer 1.2s infinite;
  border-radius: 6px;
}

@keyframes shimmer {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}

/* ===== Content Grid ===== */
.content-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;

  @media (max-width: 700px) {
    grid-template-columns: 1fr;
  }
}

/* ===== Form Cards ===== */
.form-card {
  background: white;
  border-radius: 18px;
  border: 1px solid #e2e8f0;
  box-shadow: 0 1px 4px rgba(0,0,0,0.04);
  overflow: hidden;
  display: flex;
  flex-direction: column;
}

.card-header {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 20px 24px 0;
  margin-bottom: 20px;

  h3 {
    font-size: 15px;
    font-weight: 700;
    color: #1e293b;
    margin: 0;
  }
}

.card-icon {
  width: 30px;
  height: 30px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;

  &.blue { background: $blue-light; color: $blue; }
  &.orange { background: rgba(217,119,6,0.1); color: $orange; }
}

.form-grid {
  padding: 0 24px;
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 14px;

  @media (max-width: 480px) {
    grid-template-columns: 1fr;
  }
}

.form-field {
  display: flex;
  flex-direction: column;
  gap: 5px;

  &.full { grid-column: 1 / -1; }
  &.disabled .field-input { cursor: not-allowed; }

  label {
    font-size: 12px;
    font-weight: 600;
    color: #64748b;
    text-transform: uppercase;
    letter-spacing: 0.5px;
  }
}

.field-input {
  width: 100%;
  padding: 10px 12px;
  border: 1.5px solid #e2e8f0;
  border-radius: 10px;
  font-size: 14px;
  color: #1e293b;
  font-family: inherit;
  background: #fafafa;
  transition: border-color 0.2s, box-shadow 0.2s, background 0.2s;
  outline: none;
  box-sizing: border-box;

  &:focus {
    border-color: $blue;
    background: white;
    box-shadow: 0 0 0 3px rgba(37,99,235,0.08);
  }

  &.locked {
    display: flex;
    align-items: center;
    justify-content: space-between;
    cursor: not-allowed;
    color: #94a3b8;
    font-size: 14px;
    padding: 10px 12px;
  }

  &.error {
    border-color: $red;
    &:focus { box-shadow: 0 0 0 3px rgba(220,38,38,0.08); }
  }
}

.field-error {
  font-size: 11px;
  color: $red;
  font-weight: 500;
}

.pwd-wrapper {
  position: relative;

  .field-input { padding-right: 40px; }
}

.eye-btn {
  position: absolute;
  right: 10px;
  top: 50%;
  transform: translateY(-50%);
  background: none;
  border: none;
  cursor: pointer;
  color: #94a3b8;
  padding: 2px;
  display: flex;
  align-items: center;
  transition: color 0.15s;

  &:hover { color: #64748b; }
}

.gender-group {
  display: flex;
  gap: 10px;
}

.gender-opt {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 16px;
  border: 1.5px solid #e2e8f0;
  border-radius: 10px;
  cursor: pointer;
  font-size: 14px;
  color: #64748b;
  font-weight: 500;
  transition: all 0.15s;
  background: #fafafa;

  input[type="radio"] { display: none; }

  &:hover { border-color: #93c5fd; background: $blue-light; }

  &.active {
    border-color: $blue;
    background: $blue-light;
    color: $blue;
    font-weight: 600;
  }
}

.card-footer {
  padding: 16px 24px 20px;
  margin-top: auto;
  border-top: 1px solid #f1f5f9;
}

.btn-primary, .btn-warning {
  display: inline-flex;
  align-items: center;
  gap: 7px;
  padding: 10px 22px;
  border-radius: 10px;
  font-size: 14px;
  font-weight: 600;
  font-family: inherit;
  border: none;
  cursor: pointer;
  transition: all 0.2s;

  &:disabled {
    opacity: 0.65;
    cursor: not-allowed;
    transform: none !important;
  }
}

.btn-primary {
  background: linear-gradient(135deg, #2563eb, #4f46e5);
  color: white;
  box-shadow: 0 4px 12px rgba(37,99,235,0.3);

  &:not(:disabled):hover {
    transform: translateY(-1px);
    box-shadow: 0 6px 18px rgba(37,99,235,0.4);
  }
}

.btn-warning {
  background: linear-gradient(135deg, #d97706, #ea580c);
  color: white;
  box-shadow: 0 4px 12px rgba(217,119,6,0.3);

  &:not(:disabled):hover {
    transform: translateY(-1px);
    box-shadow: 0 6px 18px rgba(217,119,6,0.4);
  }
}

.btn-spinner {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255,255,255,0.3);
  border-top-color: white;
  border-radius: 50%;
  animation: spin 0.7s linear infinite;
  flex-shrink: 0;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

@media (max-width: 480px) {
  .hero-content {
    flex-direction: column;
    align-items: flex-start;
    gap: 14px;
  }

  .hero-decoration { display: none; }

  .hero-card { padding: 20px 18px; }
}
</style>
