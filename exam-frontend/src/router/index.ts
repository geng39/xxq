import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'
import NProgress from 'nprogress'
import 'nprogress/nprogress.css'
import { useAuthStore } from '@/stores/auth'

NProgress.configure({ showSpinner: false })

const routes: RouteRecordRaw[] = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/auth/LoginView.vue'),
    meta: { title: '登录', requiresAuth: false },
  },
  {
    path: '/register',
    name: 'Register',
    component: () => import('@/views/auth/RegisterView.vue'),
    meta: { title: '注册', requiresAuth: false },
  },
  {
    path: '/',
    component: () => import('@/layouts/MainLayout.vue'),
    meta: { requiresAuth: true },
    children: [
      {
        path: '',
        redirect: '/dashboard',
      },
      {
        path: 'dashboard',
        name: 'Dashboard',
        component: () => import('@/views/dashboard/DashboardView.vue'),
        meta: { title: '首页概览', icon: 'House' },
      },
      // 用户管理 (管理员)
      {
        path: 'users',
        name: 'UserManagement',
        component: () => import('@/views/admin/UserManagement.vue'),
        meta: { title: '用户管理', icon: 'User', roles: ['ADMIN'] },
      },
      {
        path: 'admin-center',
        name: 'AdminCenter',
        component: () => import('@/views/admin/AdminCenter.vue'),
        meta: { title: '运营总览', icon: 'DataAnalysis', roles: ['ADMIN'] },
      },
      {
        path: 'admin-screen',
        name: 'AdminScreen',
        component: () => import('@/views/admin/AdminScreen.vue'),
        meta: { title: '数据大屏', icon: 'Monitor', roles: ['ADMIN'] },
      },
      // 题库管理 (教师/管理员)
      {
        path: 'questions',
        name: 'QuestionBank',
        component: () => import('@/views/question/QuestionBank.vue'),
        meta: { title: '题库管理', icon: 'Collection', roles: ['ADMIN', 'TEACHER'] },
      },
      {
        path: 'knowledge-points',
        name: 'KnowledgePointManagement',
        component: () => import('@/views/question/KnowledgePointManagement.vue'),
        meta: { title: '知识点字典', icon: 'Tickets', roles: ['ADMIN', 'TEACHER'] },
      },
      // 试卷管理
      {
        path: 'papers',
        name: 'PaperManagement',
        component: () => import('@/views/paper/PaperManagement.vue'),
        meta: { title: '试卷管理', icon: 'Document', roles: ['ADMIN', 'TEACHER'] },
      },
      // 班级管理
      {
        path: 'classes',
        name: 'ClassManagement',
        component: () => import('@/views/class/ClassManagement.vue'),
        meta: { title: '班级管理', icon: 'School', roles: ['ADMIN', 'TEACHER'] },
      },
      // 考试管理
      {
        path: 'exams',
        name: 'ExamManagement',
        component: () => import('@/views/exam/ExamManagement.vue'),
        meta: { title: '考试管理', icon: 'Memo', roles: ['ADMIN', 'TEACHER'] },
      },
      // 学情分析
      {
        path: 'analysis',
        name: 'LearningAnalysis',
        component: () => import('@/views/analysis/LearningAnalysis.vue'),
        meta: { title: '学情分析', icon: 'DataLine', roles: ['ADMIN', 'TEACHER'] },
      },
      // 学生考试列表
      {
        path: 'my-exams',
        name: 'MyExams',
        component: () => import('@/views/student/MyExams.vue'),
        meta: { title: '我的考试', icon: 'Notebook', roles: ['STUDENT'] },
      },
      // 错题本
      {
        path: 'mistakes',
        name: 'MistakeBook',
        component: () => import('@/views/student/MistakeBook.vue'),
        meta: { title: '错题本', icon: 'EditPen', roles: ['STUDENT'] },
      },
      // AI答疑
      {
        path: 'ai-chat',
        name: 'AiChat',
        component: () => import('@/views/ai/AiChat.vue'),
        meta: { title: 'AI答疑', icon: 'ChatDotSquare', roles: ['STUDENT'] },
      },
      // 个人中心
      {
        path: 'profile',
        name: 'Profile',
        component: () => import('@/views/profile/ProfileView.vue'),
        meta: { title: '个人中心', icon: 'Avatar' },
      },
    ],
  },
  // 考试答题页 (全屏，独立布局)
  {
    path: '/exam/:id/answer',
    name: 'ExamAnswer',
    component: () => import('@/views/student/ExamAnswer.vue'),
    meta: { title: '正在考试', requiresAuth: true, fullscreen: true },
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/dashboard',
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
  scrollBehavior: () => ({ top: 0 }),
})

// 路由守卫
router.beforeEach((to, from, next) => {
  NProgress.start()

  const authStore = useAuthStore()
  const requiresAuth = to.meta.requiresAuth !== false

  if (requiresAuth && !authStore.isLoggedIn) {
    next({ path: '/login', query: { redirect: to.fullPath } })
    return
  }

  if (to.path === '/login' && authStore.isLoggedIn) {
    next('/dashboard')
    return
  }

  // 角色权限检查
  const allowedRoles = to.meta.roles as string[] | undefined
  if (allowedRoles && !allowedRoles.includes(authStore.role)) {
    next('/dashboard')
    return
  }

  next()
})

router.afterEach((to) => {
  document.title = to.meta.title ? `${to.meta.title} - AI智能考试系统` : 'AI智能考试系统'
  NProgress.done()
})

export default router
