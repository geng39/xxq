<template>
  <div class="dashboard">
    <!-- Greeting -->
    <div class="greeting-banner">
      <div class="greeting-left">
        <div class="greeting-text">
          <h2>{{ greeting }}，{{ authStore.userInfo?.realName || authStore.userInfo?.username }} 👋</h2>
          <p>{{ today }} · {{ roleLabel[authStore.role] || authStore.role }}</p>
        </div>
      </div>
      <div class="greeting-right">
        <div class="quick-action" v-for="action in quickActions" :key="action.label" @click="$router.push(action.path)">
          <el-icon><component :is="action.icon" /></el-icon>
          <span>{{ action.label }}</span>
        </div>
      </div>
    </div>

    <!-- Stat cards -->
    <div class="stat-grid" v-loading="statsLoading">
      <div class="stat-card" v-for="stat in statCards" :key="stat.label">
        <div class="stat-icon" :style="{ background: stat.bg }">
          <el-icon :style="{ color: stat.color }"><component :is="stat.icon" /></el-icon>
        </div>
        <div class="stat-info">
          <div class="stat-value">{{ stat.value }}</div>
          <div class="stat-label">{{ stat.label }}</div>
        </div>
        <div class="stat-trend" :class="stat.up ? 'up' : 'neutral'">
          <el-icon v-if="stat.up"><Top /></el-icon>
          {{ stat.trend }}
        </div>
      </div>
    </div>

    <!-- Middle row -->
    <div class="mid-row">
      <!-- Student stats panel -->
      <div class="page-card student-stats" v-if="authStore.isStudent">
        <div class="card-top">
          <h3 class="card-title">我的学习统计</h3>
        </div>
        <div v-if="studentStats" class="student-stat-grid">
          <div class="stu-stat-item">
            <div class="stu-stat-val">{{ studentStats.totalExams ?? 0 }}</div>
            <div class="stu-stat-label">参加考试</div>
          </div>
          <div class="stu-stat-item">
            <div class="stu-stat-val">{{ formatScore(studentStats.avgScore) }}</div>
            <div class="stu-stat-label">平均分</div>
          </div>
          <div class="stu-stat-item">
            <div class="stu-stat-val">{{ formatPct(studentStats.passRate) }}</div>
            <div class="stu-stat-label">及格率</div>
          </div>
          <div class="stu-stat-item">
            <div class="stu-stat-val">{{ studentStats.mistakeCount ?? 0 }}</div>
            <div class="stu-stat-label">错题数</div>
          </div>
        </div>
        <div v-else class="no-data-hint">暂无统计数据</div>
      </div>

      <!-- Admin/Teacher overview panel -->
      <div class="page-card recent-exams" v-if="authStore.isTeacher || authStore.isAdmin">
        <div class="card-top">
          <h3 class="card-title">系统概览</h3>
          <el-button text type="primary" size="small" @click="$router.push('/exams')">查看考试</el-button>
        </div>
        <div class="overview-list">
          <div class="overview-item" v-for="item in overviewItems" :key="item.label">
            <div class="ov-icon" :style="{ background: item.bg }">
              <el-icon :style="{ color: item.color }"><component :is="item.icon" /></el-icon>
            </div>
            <div class="ov-info">
              <div class="ov-val">{{ item.value }}</div>
              <div class="ov-label">{{ item.label }}</div>
            </div>
          </div>
        </div>
      </div>

      <!-- AI highlights -->
      <div class="page-card ai-panel">
        <div class="card-top">
          <h3 class="card-title">AI 功能亮点</h3>
        </div>
        <div class="ai-feature-grid">
          <div class="ai-feat" v-for="feat in aiFeatures" :key="feat.name">
            <div class="ai-feat-header">
              <div class="ai-feat-icon" :style="{ background: feat.bg }">
                <el-icon :style="{ color: feat.color }"><component :is="feat.icon" /></el-icon>
              </div>
              <span class="ai-feat-name">{{ feat.name }}</span>
            </div>
            <div class="ai-feat-desc">{{ feat.desc }}</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script lang="ts">
import { defineComponent, ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { aiApi } from '@/api/ai'
import {
  TrendCharts, DataAnalysis, EditPen, Collection, Document, User,
  ChatDotRound, Timer, Top, Notebook, ChatDotSquare
} from '@element-plus/icons-vue'
import dayjs from 'dayjs'

export default defineComponent({
  name: 'DashboardView',
  components: {
    TrendCharts, DataAnalysis, EditPen, Collection, Document, User,
    ChatDotRound, Timer, Top, Notebook, ChatDotSquare
  },
  setup() {
    const authStore = useAuthStore()
    const router = useRouter()

    const statsLoading = ref(false)
    const overviewData = ref<any>(null)
    const studentStats = ref<any>(null)

    const roleLabel: Record<string, string> = { ADMIN: '系统管理员', TEACHER: '教师', STUDENT: '学生' }

    const today = dayjs().format('YYYY年MM月DD日')
    const hour = new Date().getHours()
    const greeting = computed(() => hour < 12 ? '上午好' : hour < 18 ? '下午好' : '晚上好')

    const quickActions = computed(() => {
      if (authStore.isTeacher || authStore.isAdmin) {
        return [
          { label: authStore.isAdmin ? '运营总览' : 'AI出题', path: authStore.isAdmin ? '/admin-center' : '/questions', icon: authStore.isAdmin ? DataAnalysis : TrendCharts },
          { label: authStore.isAdmin ? '数据大屏' : '创建考试', path: authStore.isAdmin ? '/admin-screen' : '/exams', icon: authStore.isAdmin ? DataAnalysis : Document },
        ]
      }
      return [
        { label: '参加考试', path: '/my-exams', icon: Document },
        { label: '查看错题', path: '/mistakes', icon: EditPen },
        { label: 'AI答疑', path: '/ai-chat', icon: ChatDotSquare },
      ]
    })

    const statCards = computed(() => {
      if (authStore.isStudent) {
        const s = studentStats.value
        return [
          { label: '参加考试', value: s?.totalExams ?? 0, icon: Notebook, bg: '#eff6ff', color: '#1d4ed8', trend: '累计', up: true },
          { label: '平均得分', value: formatScore(s?.avgScore), icon: TrendCharts, bg: '#f0fdf4', color: '#16a34a', trend: '历次均值', up: true },
          { label: '及格率', value: formatPct(s?.passRate), icon: DataAnalysis, bg: '#fef9c3', color: '#d97706', trend: '历次统计', up: true },
          { label: '错题数量', value: s?.mistakeCount ?? 0, icon: EditPen, bg: '#fdf2f8', color: '#9333ea', trend: '待巩固', up: false },
        ]
      }
      const d = overviewData.value
      if (authStore.isAdmin) {
        const s = d?.summary || {}
        return [
          { label: '用户总数', value: s.userCount ?? 0, icon: User, bg: '#eff6ff', color: '#1d4ed8', trend: `启用率 ${(Number(s.enabledUserRate ?? 0)).toFixed(1)}%`, up: true },
          { label: '题库总量', value: s.questionCount ?? 0, icon: Collection, bg: '#f0fdf4', color: '#16a34a', trend: `待审核 ${s.pendingQuestionCount ?? 0}`, up: (s.pendingQuestionCount ?? 0) === 0 },
          { label: '考试场次', value: s.examCount ?? 0, icon: Timer, bg: '#fef9c3', color: '#d97706', trend: `进行中 ${s.ongoingExamCount ?? 0}`, up: true },
          { label: '平均成绩', value: s.avgScore ?? 0, icon: DataAnalysis, bg: '#fdf2f8', color: '#9333ea', trend: `及格率 ${(Number(s.passRate ?? 0)).toFixed(1)}%`, up: (s.passRate ?? 0) >= 60 },
        ]
      }
      return [
        { label: '题库总量', value: d?.questionCount ?? 0, icon: Collection, bg: '#eff6ff', color: '#1d4ed8', trend: '累计', up: true },
        { label: '试卷数量', value: d?.paperCount ?? 0, icon: Document, bg: '#f0fdf4', color: '#16a34a', trend: '累计', up: true },
        { label: '用户总数', value: d?.userCount ?? 0, icon: User, bg: '#fef9c3', color: '#d97706', trend: '注册用户', up: true },
        { label: '考试场次', value: d?.examCount ?? 0, icon: Timer, bg: '#fdf2f8', color: '#9333ea', trend: '累计', up: true },
      ]
    })

    const overviewItems = computed(() => {
      const d = overviewData.value
      if (authStore.isAdmin) {
        const s = d?.summary || {}
        return [
          { label: '用户总数', value: s.userCount ?? 0, icon: User, bg: '#eff6ff', color: '#1d4ed8' },
          { label: '班级数量', value: s.classCount ?? 0, icon: Document, bg: '#f0fdf4', color: '#16a34a' },
          { label: '知识点总量', value: s.knowledgePointCount ?? 0, icon: Collection, bg: '#fef9c3', color: '#d97706' },
          { label: '待批改答卷', value: s.pendingGradeCount ?? 0, icon: EditPen, bg: '#fdf2f8', color: '#9333ea' },
          { label: '已发布试卷', value: s.publishedPaperCount ?? 0, icon: Timer, bg: '#f0f9ff', color: '#0284c7' },
        ]
      }
      return [
        { label: '题库总量', value: d?.questionCount ?? 0, icon: Collection, bg: '#eff6ff', color: '#1d4ed8' },
        { label: '试卷数量', value: d?.paperCount ?? 0, icon: Document, bg: '#f0fdf4', color: '#16a34a' },
        { label: '用户总数', value: d?.userCount ?? 0, icon: User, bg: '#fef9c3', color: '#d97706' },
        { label: '考试场次', value: d?.examCount ?? 0, icon: Timer, bg: '#fdf2f8', color: '#9333ea' },
        { label: '答卷数量', value: d?.recordCount ?? 0, icon: EditPen, bg: '#f0f9ff', color: '#0284c7' },
      ]
    })

    const aiFeatures = [
      { name: 'AI智能出题', desc: '基于千问大模型，按知识点自动生成', icon: TrendCharts, bg: '#eff6ff', color: '#1d4ed8' },
      { name: '遗传算法组卷', desc: '多目标优化，确保试卷质量', icon: DataAnalysis, bg: '#f0fdf4', color: '#16a34a' },
      { name: 'AI智能批改', desc: '主观题自动评分，置信度分级处理', icon: EditPen, bg: '#fef3c7', color: '#d97706' },
      { name: 'AI答疑对话', desc: '针对错题，多轮对话式学习辅导', icon: ChatDotRound, bg: '#fdf4ff', color: '#9333ea' },
    ]

    function formatScore(val: any) {
      if (val === null || val === undefined) return '—'
      return Number(val).toFixed(1)
    }

    function formatPct(val: any) {
      if (val === null || val === undefined) return '—'
      return (Number(val) * 100).toFixed(0) + '%'
    }

    const loadStats = async () => {
      statsLoading.value = true
      try {
        if (authStore.isStudent) {
          const res = await aiApi.myStats()
          studentStats.value = res.data || null
        } else if (authStore.isAdmin) {
          const res = await aiApi.adminDashboard()
          overviewData.value = res.data || null
        } else {
          const res = await aiApi.overview()
          overviewData.value = res.data || null
        }
      } catch {
        // gracefully show 0
      } finally {
        statsLoading.value = false
      }
    }

    onMounted(loadStats)

    return {
      authStore, router,
      statsLoading, overviewData, studentStats,
      roleLabel, today, greeting,
      quickActions, statCards, overviewItems, aiFeatures,
      formatScore, formatPct
    }
  }
})
</script>

<style scoped lang="scss">
.dashboard { display: flex; flex-direction: column; gap: 20px; }

.greeting-banner {
  background: linear-gradient(135deg, #1a56db 0%, #0ea5e9 100%);
  border-radius: 18px;
  padding: 28px 32px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  box-shadow: 0 4px 20px rgba(26, 86, 219, 0.3);
}
.greeting-text h2 { font-size: 22px; font-weight: 700; color: #fff; margin-bottom: 6px; }
.greeting-text p { font-size: 13px; color: rgba(255,255,255,0.7); }
.greeting-right { display: flex; gap: 12px; }
.quick-action {
  display: flex; align-items: center; gap: 8px;
  padding: 10px 18px;
  background: rgba(255,255,255,0.15);
  border: 1px solid rgba(255,255,255,0.25);
  border-radius: 12px;
  color: #fff;
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  transition: background 0.2s;
  backdrop-filter: blur(6px);
  &:hover { background: rgba(255,255,255,0.25); }
  .el-icon { font-size: 16px; }
}

.stat-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 16px;
  min-height: 90px;
  @media (max-width: 1200px) { grid-template-columns: repeat(2, 1fr); }
  @media (max-width: 480px) { grid-template-columns: 1fr; }
}
.stat-card {
  background: #fff;
  border-radius: 14px;
  padding: 20px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.05);
  border: 1px solid #e2e8f0;
  display: flex;
  align-items: center;
  gap: 14px;
  transition: box-shadow 0.2s, transform 0.2s;
  &:hover { box-shadow: 0 4px 16px rgba(0,0,0,0.08); transform: translateY(-2px); }
}
.stat-icon {
  width: 46px; height: 46px;
  border-radius: 12px;
  display: flex; align-items: center; justify-content: center;
  flex-shrink: 0;
  .el-icon { font-size: 22px; }
}
.stat-info { flex: 1; }
.stat-value { font-size: 26px; font-weight: 700; color: #1e293b; line-height: 1.1; }
.stat-label { font-size: 12px; color: #94a3b8; margin-top: 3px; }
.stat-trend { font-size: 11px; display: flex; align-items: center; gap: 2px; white-space: nowrap; &.up { color: #10b981; } &.neutral { color: #94a3b8; } }

.mid-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
  @media (max-width: 1000px) { grid-template-columns: 1fr; }
}
.page-card {
  background: #fff;
  border-radius: 16px;
  padding: 24px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.05);
  border: 1px solid #e2e8f0;
}
.card-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px; }
.card-title { font-size: 15px; font-weight: 700; color: #1e293b; }

/* Student stats */
.student-stat-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
}
.stu-stat-item {
  text-align: center;
  padding: 16px;
  background: #f8faff;
  border-radius: 12px;
  border: 1px solid #e2e8f0;
}
.stu-stat-val { font-size: 28px; font-weight: 800; color: #1e293b; }
.stu-stat-label { font-size: 12px; color: #94a3b8; margin-top: 4px; }
.no-data-hint { color: #94a3b8; font-size: 13px; text-align: center; padding: 20px 0; }

/* Overview list */
.overview-list { display: flex; flex-direction: column; gap: 10px; }
.overview-item { display: flex; align-items: center; gap: 12px; padding: 10px 0; border-bottom: 1px solid #f1f5f9; &:last-child { border: none; } }
.ov-icon { width: 36px; height: 36px; border-radius: 10px; display: flex; align-items: center; justify-content: center; .el-icon { font-size: 18px; } }
.ov-info { flex: 1; }
.ov-val { font-size: 18px; font-weight: 700; color: #1e293b; }
.ov-label { font-size: 12px; color: #94a3b8; }

.ai-feature-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
.ai-feat { padding: 16px; background: #f8faff; border-radius: 12px; border: 1px solid #e2e8f0; transition: border-color 0.2s; &:hover { border-color: #93c5fd; } }
.ai-feat-header { display: flex; align-items: center; gap: 10px; margin-bottom: 8px; }
.ai-feat-icon { width: 34px; height: 34px; border-radius: 9px; display: flex; align-items: center; justify-content: center; .el-icon { font-size: 17px; } }
.ai-feat-name { font-size: 13px; font-weight: 600; color: #1e293b; }
.ai-feat-desc { font-size: 12px; color: #94a3b8; line-height: 1.5; }

@media (max-width: 768px) {
  .greeting-banner {
    flex-direction: column;
    align-items: flex-start;
    padding: 20px 18px;
    gap: 14px;
  }

  .greeting-right {
    width: 100%;
    flex-wrap: wrap;
  }

  .quick-action {
    flex: 1;
    justify-content: center;
    padding: 9px 10px;
    font-size: 12px;
  }

  .page-card { padding: 16px; }

  .ai-feature-grid { grid-template-columns: 1fr; }
}
</style>
