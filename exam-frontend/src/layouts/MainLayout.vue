<template>
  <div class="app-wrapper">

    <!-- ===== TOP NAVBAR ===== -->
    <header class="navbar">
      <!-- Mobile: hamburger -->
      <button class="hamburger-btn" @click="mobileMenuOpen = true">
        <el-icon><Menu /></el-icon>
      </button>

      <!-- Logo -->
      <div class="navbar-brand" @click="$router.push('/dashboard')">
        <div class="brand-icon">
          <svg viewBox="0 0 36 36" fill="none" width="26" height="26">
            <rect width="36" height="36" rx="9" fill="#1a56db"/>
            <path d="M8 27L13 14L18 22L22 17L28 27H8Z" fill="none" stroke="white" stroke-width="2.2" stroke-linejoin="round"/>
            <circle cx="27" cy="9" r="4.5" fill="#38bdf8"/>
            <path d="M27 6.5V11.5M24.5 9H29.5" stroke="white" stroke-width="1.8" stroke-linecap="round"/>
          </svg>
        </div>
        <span class="brand-name">AI 智能考试</span>
      </div>

      <!-- Desktop: Nav links -->
      <nav class="navbar-nav">
        <router-link
          v-for="item in visibleMenuItems"
          :key="item.path"
          :to="item.path"
          class="nav-link"
          :class="{ active: isActive(item.path) }"
        >
          <el-icon class="nav-link-icon"><component :is="item.icon" /></el-icon>
          <span>{{ item.label }}</span>
        </router-link>
      </nav>

      <!-- Right: actions + user -->
      <div class="navbar-actions">
        <el-tooltip content="通知" placement="bottom">
          <button class="action-btn">
            <el-icon><Bell /></el-icon>
            <span class="notif-dot"></span>
          </button>
        </el-tooltip>

        <el-dropdown trigger="click" @command="handleDropdownCommand">
          <div class="user-trigger">
            <el-avatar :size="32" :src="authStore.userInfo?.avatar" class="user-avatar">
              {{ nameInitial }}
            </el-avatar>
            <div class="user-text">
              <span class="user-name">{{ authStore.userInfo?.realName || authStore.userInfo?.username }}</span>
              <span class="user-role" :class="`role-${authStore.role.toLowerCase()}`">{{ roleLabel[authStore.role] }}</span>
            </div>
            <el-icon class="chevron"><ArrowDown /></el-icon>
          </div>
          <template #dropdown>
            <el-dropdown-menu>
              <div class="dropdown-header">
                <div class="dh-name">{{ authStore.userInfo?.realName }}</div>
                <div class="dh-username">@{{ authStore.userInfo?.username }}</div>
              </div>
              <el-dropdown-item command="profile">
                <el-icon><Avatar /></el-icon>个人中心
              </el-dropdown-item>
              <el-dropdown-item divided command="logout" class="logout-item">
                <el-icon><SwitchButton /></el-icon>退出登录
              </el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </div>
    </header>

    <!-- ===== MOBILE DRAWER ===== -->
    <el-drawer
      v-model="mobileMenuOpen"
      direction="ltr"
      :size="260"
      :with-header="false"
      class="mobile-drawer"
    >
      <div class="mobile-menu">
        <!-- 品牌 -->
        <div class="mobile-brand">
          <svg viewBox="0 0 36 36" fill="none" width="28" height="28">
            <rect width="36" height="36" rx="9" fill="#1a56db"/>
            <path d="M8 27L13 14L18 22L22 17L28 27H8Z" fill="none" stroke="white" stroke-width="2.2" stroke-linejoin="round"/>
            <circle cx="27" cy="9" r="4.5" fill="#38bdf8"/>
          </svg>
          <span class="mobile-brand-name">AI 智能考试</span>
        </div>

        <!-- 用户信息 -->
        <div class="mobile-user-card">
          <el-avatar :size="40" :src="authStore.userInfo?.avatar" class="user-avatar">
            {{ nameInitial }}
          </el-avatar>
          <div>
            <div class="mobile-user-name">{{ authStore.userInfo?.realName || authStore.userInfo?.username }}</div>
            <span class="user-role" :class="`role-${authStore.role.toLowerCase()}`">{{ roleLabel[authStore.role] }}</span>
          </div>
        </div>

        <!-- 导航菜单 -->
        <nav class="mobile-nav">
          <router-link
            v-for="item in visibleMenuItems"
            :key="item.path"
            :to="item.path"
            class="mobile-nav-link"
            :class="{ active: isActive(item.path) }"
            @click="mobileMenuOpen = false"
          >
            <el-icon><component :is="item.icon" /></el-icon>
            <span>{{ item.label }}</span>
          </router-link>
        </nav>

        <!-- 底部操作 -->
        <div class="mobile-footer">
          <button class="mobile-action-btn" @click="() => { mobileMenuOpen = false; $router.push('/profile') }">
            <el-icon><Avatar /></el-icon>个人中心
          </button>
          <button class="mobile-action-btn logout" @click="() => { mobileMenuOpen = false; handleLogout() }">
            <el-icon><SwitchButton /></el-icon>退出登录
          </button>
        </div>
      </div>
    </el-drawer>

    <!-- ===== PAGE BODY ===== -->
    <main class="page-body">
      <!-- Sub-header -->
      <div class="sub-header" v-if="currentRoute">
        <div class="sub-inner">
          <!-- 移动端返回按钮 -->
          <button class="mobile-back-btn" @click="goBack">
            <el-icon><ArrowLeft /></el-icon>
          </button>
          <div class="page-info">
            <el-icon class="page-icon"><component :is="currentRoute.icon" /></el-icon>
            <h1 class="page-title-text">{{ currentRoute.label }}</h1>
          </div>
          <el-breadcrumb separator=">" class="desktop-breadcrumb">
            <el-breadcrumb-item :to="{ path: '/dashboard' }">首页</el-breadcrumb-item>
            <el-breadcrumb-item>{{ currentRoute.label }}</el-breadcrumb-item>
          </el-breadcrumb>
        </div>
      </div>

      <!-- Content -->
      <div class="page-content">
        <router-view v-slot="{ Component, route: r }">
          <transition name="page-fade" mode="out-in">
            <component :is="Component" :key="r.path" />
          </transition>
        </router-view>
      </div>
    </main>

  </div>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  House, User, Collection, Document, Memo, DataAnalysis, Monitor,
  Notebook, EditPen, Avatar, SwitchButton, Bell, ArrowDown, ChatDotSquare,
  Tickets, School, Menu, ArrowLeft, DataLine
} from '@element-plus/icons-vue'
import { useAuthStore } from '@/stores/auth'
import { authApi } from '@/api/auth'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()
const mobileMenuOpen = ref(false)

const roleLabel: Record<string, string> = { ADMIN: '管理员', TEACHER: '教师', STUDENT: '学生' }

interface MenuItem { path: string; label: string; icon: unknown; roles?: string[] }

const menuItems: MenuItem[] = [
  { path: '/dashboard', label: '首页',   icon: House },
  { path: '/users',     label: '用户管理', icon: User,       roles: ['ADMIN'] },
  { path: '/admin-center', label: '运营总览', icon: DataAnalysis, roles: ['ADMIN'] },
  { path: '/admin-screen', label: '数据大屏', icon: Monitor, roles: ['ADMIN'] },
  { path: '/questions', label: '题库',    icon: Collection, roles: ['ADMIN', 'TEACHER'] },
  { path: '/knowledge-points', label: '知识点字典', icon: Tickets, roles: ['ADMIN', 'TEACHER'] },
  { path: '/papers',    label: '试卷',    icon: Document,   roles: ['ADMIN', 'TEACHER'] },
  { path: '/classes',   label: '班级管理', icon: School,     roles: ['ADMIN', 'TEACHER'] },
  { path: '/exams',     label: '考试管理', icon: Memo,       roles: ['ADMIN', 'TEACHER'] },
  { path: '/analysis',  label: '学情分析', icon: DataLine,   roles: ['ADMIN', 'TEACHER'] },
  { path: '/my-exams',  label: '我的考试', icon: Notebook,      roles: ['STUDENT'] },
  { path: '/mistakes',  label: '错题本',  icon: EditPen,       roles: ['STUDENT'] },
  { path: '/ai-chat',   label: 'AI答疑',  icon: ChatDotSquare, roles: ['STUDENT'] },
]

const visibleMenuItems = computed(() =>
  menuItems.filter(i => !i.roles || i.roles.includes(authStore.role))
)

const currentRoute = computed(() => {
  if (route.path === '/dashboard') return null
  return menuItems.find(m => route.path.startsWith(m.path) && m.path !== '/dashboard') || null
})

const nameInitial = computed(() =>
  (authStore.userInfo?.realName || authStore.userInfo?.username || '?').charAt(0)
)

function isActive(path: string) {
  if (path === '/dashboard') return route.path === '/dashboard'
  return route.path.startsWith(path)
}

async function handleLogout() {
  await ElMessageBox.confirm('确定要退出登录吗？', '退出确认', {
    confirmButtonText: '退出', cancelButtonText: '取消', type: 'warning',
  }).catch(() => { throw new Error('cancelled') })
  await authApi.logout().catch(() => {})
  authStore.clearAuth()
  ElMessage.success('已退出登录')
  router.push('/login')
}

function handleDropdownCommand(cmd: string) {
  if (cmd === 'profile') router.push('/profile')
  if (cmd === 'logout') handleLogout().catch(() => {})
}

function goBack() {
  if (window.history.length > 1) {
    router.back()
  } else {
    router.push('/dashboard')
  }
}
</script>

<style scoped lang="scss">
.app-wrapper {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
  background: #f0f4ff;
}

/* ===== NAVBAR ===== */
.navbar {
  position: sticky;
  top: 0;
  z-index: 200;
  height: 60px;
  background: #fff;
  border-bottom: 1px solid #e8edf5;
  box-shadow: 0 1px 8px rgba(26, 86, 219, 0.06);
  display: flex;
  align-items: center;
  padding: 0 28px;
  gap: 0;
}

.hamburger-btn {
  display: none;
  width: 36px; height: 36px;
  border: none; background: transparent;
  border-radius: 8px; cursor: pointer;
  align-items: center; justify-content: center;
  font-size: 20px; color: #475569;
  margin-right: 8px;
  flex-shrink: 0;
  &:hover { background: #f1f5f9; }
}

.navbar-brand {
  display: flex; align-items: center; gap: 10px;
  cursor: pointer; flex-shrink: 0;
  margin-right: 32px; user-select: none;
}
.brand-name {
  font-size: 16px; font-weight: 700; color: #1e293b;
  white-space: nowrap;
}

.navbar-nav {
  display: flex; align-items: center; gap: 2px; flex: 1;
  overflow-x: auto;
  scrollbar-width: none;
  &::-webkit-scrollbar { display: none; }
}
.nav-link {
  display: flex; align-items: center; gap: 6px;
  padding: 6px 14px; border-radius: 8px;
  color: #64748b; font-size: 14px; font-weight: 500;
  text-decoration: none; white-space: nowrap;
  transition: background 0.15s, color 0.15s;
  position: relative;
  &:hover { background: #f1f5f9; color: #1e293b; }
  &.active {
    color: #1a56db; background: #eff6ff; font-weight: 600;
    &::after {
      content: ''; position: absolute;
      bottom: -8px; left: 14px; right: 14px;
      height: 2px; background: #1a56db;
      border-radius: 2px 2px 0 0;
    }
  }
}
.nav-link-icon { font-size: 15px; flex-shrink: 0; }

.navbar-actions {
  display: flex; align-items: center; gap: 6px; flex-shrink: 0;
}
.action-btn {
  width: 36px; height: 36px; border: none; background: transparent;
  border-radius: 8px; cursor: pointer;
  display: flex; align-items: center; justify-content: center;
  color: #64748b; font-size: 18px; position: relative;
  transition: background 0.15s;
  &:hover { background: #f1f5f9; color: #1e293b; }
}
.notif-dot {
  position: absolute; top: 7px; right: 7px;
  width: 7px; height: 7px; background: #ef4444;
  border-radius: 50%; border: 1.5px solid #fff;
}

.user-trigger {
  display: flex; align-items: center; gap: 8px;
  padding: 4px 10px 4px 4px; border-radius: 24px;
  cursor: pointer; transition: background 0.15s;
  &:hover { background: #f1f5f9; }
}
.user-avatar {
  background: linear-gradient(135deg, #1a56db, #0ea5e9);
  color: #fff; font-size: 13px; font-weight: 700; flex-shrink: 0;
}
.user-text { display: flex; flex-direction: column; line-height: 1; }
.user-name {
  font-size: 13px; font-weight: 600; color: #1e293b;
  max-width: 80px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.user-role {
  font-size: 10px; margin-top: 2px; font-weight: 500;
  &.role-admin   { color: #d97706; }
  &.role-teacher { color: #1d4ed8; }
  &.role-student { color: #16a34a; }
}
.chevron { color: #94a3b8; font-size: 12px; }

:deep(.dropdown-header) {
  padding: 10px 16px 8px; border-bottom: 1px solid #f1f5f9; margin-bottom: 4px;
}
:deep(.dh-name) { font-size: 13px; font-weight: 600; color: #1e293b; }
:deep(.dh-username) { font-size: 12px; color: #94a3b8; margin-top: 2px; }
:deep(.logout-item .el-dropdown-menu__item) { color: #ef4444 !important; }

/* ===== MOBILE DRAWER ===== */
.mobile-menu {
  display: flex; flex-direction: column; height: 100%;
  padding: 0; background: #fff;
}
.mobile-brand {
  display: flex; align-items: center; gap: 10px;
  padding: 20px 20px 16px; border-bottom: 1px solid #f1f5f9;
}
.mobile-brand-name { font-size: 15px; font-weight: 700; color: #1e293b; }
.mobile-user-card {
  display: flex; align-items: center; gap: 12px;
  padding: 16px 20px; background: #f8faff;
  border-bottom: 1px solid #f1f5f9;
}
.mobile-user-name { font-size: 14px; font-weight: 600; color: #1e293b; margin-bottom: 3px; }

.mobile-nav {
  flex: 1; overflow-y: auto; padding: 8px 12px;
}
.mobile-nav-link {
  display: flex; align-items: center; gap: 12px;
  padding: 12px 14px; border-radius: 10px;
  color: #475569; font-size: 14px; font-weight: 500;
  text-decoration: none; margin-bottom: 2px;
  transition: background 0.15s, color 0.15s;
  .el-icon { font-size: 17px; flex-shrink: 0; }
  &:hover { background: #f1f5f9; color: #1e293b; }
  &.active { background: #eff6ff; color: #1a56db; font-weight: 600; }
}

.mobile-footer {
  padding: 12px; border-top: 1px solid #f1f5f9;
}
.mobile-action-btn {
  display: flex; align-items: center; gap: 10px;
  width: 100%; padding: 11px 14px; border: none;
  background: transparent; border-radius: 10px;
  font-size: 14px; color: #475569; cursor: pointer;
  .el-icon { font-size: 16px; }
  &:hover { background: #f1f5f9; }
  &.logout { color: #ef4444; &:hover { background: #fef2f2; } }
}

/* ===== PAGE BODY ===== */
.page-body { flex: 1; display: flex; flex-direction: column; }

.sub-header { background: #fff; border-bottom: 1px solid #e8edf5; padding: 0 28px; }
.sub-inner {
  height: 52px; display: flex; align-items: center; justify-content: space-between;
}
.page-info { display: flex; align-items: center; gap: 8px; }

.mobile-back-btn {
  display: none;
  width: 34px; height: 34px;
  border: none; background: transparent;
  border-radius: 8px; cursor: pointer;
  align-items: center; justify-content: center;
  font-size: 18px; color: #475569;
  flex-shrink: 0;
  margin-right: 4px;
  &:hover { background: #f1f5f9; color: #1a56db; }
}
.page-icon { font-size: 18px; color: #1a56db; }
.page-title-text { font-size: 16px; font-weight: 700; color: #1e293b; }
:deep(.el-breadcrumb) { line-height: 1; }
:deep(.el-breadcrumb__inner) { font-size: 13px; color: #94a3b8 !important; }
:deep(.el-breadcrumb__inner a) { color: #64748b !important; &:hover { color: #1a56db !important; } }

.page-content { flex: 1; padding: 24px 28px; overflow-y: auto; }

.page-fade-enter-active { transition: opacity 0.18s ease, transform 0.18s ease; }
.page-fade-leave-active { transition: opacity 0.12s ease; }
.page-fade-enter-from   { opacity: 0; transform: translateY(6px); }
.page-fade-leave-to     { opacity: 0; }

/* ===== MOBILE ===== */
@media (max-width: 768px) {
  .hamburger-btn { display: flex; }
  .navbar-nav { display: none; }
  .navbar { padding: 0 14px; }
  .navbar-brand { margin-right: 0; }
  .brand-name { font-size: 14px; }

  /* 简化右侧用户区域，只保留头像 */
  .user-text, .chevron { display: none; }
  .user-trigger { padding: 4px; border-radius: 50%; }
  .action-btn { width: 32px; height: 32px; }

  .sub-header { padding: 0 10px; }
  .sub-inner { height: 44px; }
  .desktop-breadcrumb { display: none; }
  .page-title-text { font-size: 14px; }
  .page-icon { font-size: 16px; }
  .mobile-back-btn { display: flex; }

  .page-content { padding: 12px 14px; }
}

/* el-drawer visibility on desktop is handled in index.scss */
</style>
