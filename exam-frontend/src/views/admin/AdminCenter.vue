<template>
  <div class="admin-center" v-loading="loading">
    <section class="hero-panel">
      <div class="hero-copy">
        <p class="eyebrow">ADMIN CONTROL ROOM</p>
        <h1>教学管理运营总览</h1>
        <p class="hero-desc">
          聚合用户、题库、试卷、班级与考试执行指标，展示系统当前真实运行数据。
        </p>
        <div class="hero-actions">
          <el-button type="primary" @click="goModule('/users')">进入用户管理</el-button>
          <el-button plain @click="goScreen">打开数据大屏</el-button>
        </div>
      </div>
      <div class="hero-aside">
        <div class="signal-card">
          <span>账号启用率</span>
          <strong>{{ formatPct(summary.enabledUserRate) }}</strong>
          <small>当前正常状态账号占全部账号的比例</small>
        </div>
        <div class="signal-grid">
          <div v-for="item in signalItems" :key="item.label" class="signal-item">
            <span>{{ item.label }}</span>
            <strong>{{ item.value }}</strong>
          </div>
        </div>
      </div>
    </section>

    <section class="stat-row">
      <article v-for="card in statCards" :key="card.label" class="stat-card">
        <div class="stat-top">
          <span class="stat-label">{{ card.label }}</span>
          <span class="stat-tag">{{ card.tag }}</span>
        </div>
        <div class="stat-value">{{ card.value }}</div>
        <div class="stat-foot">
          <span>{{ card.note }}</span>
          <strong :class="{ up: card.up, down: !card.up }">{{ card.trend }}</strong>
        </div>
      </article>
    </section>

    <section class="board-grid">
      <article class="panel chart-panel">
        <div class="panel-head">
          <div>
            <p class="panel-kicker">执行趋势</p>
            <h3>近 6 月数据变化</h3>
          </div>
          <el-tag type="primary" round>真实数据</el-tag>
        </div>
        <v-chart class="chart wide" :option="trendOption" autoresize />
      </article>

      <article class="panel chart-panel">
        <div class="panel-head">
          <div>
            <p class="panel-kicker">模块结构</p>
            <h3>业务模块占比</h3>
          </div>
        </div>
        <v-chart class="chart" :option="pieOption" autoresize />
      </article>

      <article class="panel chart-panel">
        <div class="panel-head">
          <div>
            <p class="panel-kicker">完成度</p>
            <h3>核心运营指标</h3>
          </div>
        </div>
        <v-chart class="chart" :option="radarOption" autoresize />
      </article>
    </section>

    <section class="module-strip">
      <article
        v-for="module in moduleCards"
        :key="module.key"
        class="module-card"
        @click="goModule(module.path)"
      >
        <div class="module-head">
          <span class="module-code">{{ module.code }}</span>
          <span class="module-badge">{{ module.count }} 项</span>
        </div>
        <h4>{{ module.title }}</h4>
        <p>{{ module.desc }}</p>
      </article>
    </section>

    <section class="timeline-layout">
      <article class="panel timeline-panel">
        <div class="panel-head">
          <div>
            <p class="panel-kicker">近期动作</p>
            <h3>后台活动时间线</h3>
          </div>
        </div>
        <div class="timeline-list">
          <div v-for="item in timeline" :key="item.title" class="timeline-item">
            <div class="timeline-dot"></div>
            <div class="timeline-body">
              <div class="timeline-title">{{ item.title }}</div>
              <div class="timeline-meta">{{ item.meta }}</div>
            </div>
            <div class="timeline-time">{{ item.time }}</div>
          </div>
        </div>
      </article>

      <article class="panel leaderboard-panel">
        <div class="panel-head">
          <div>
            <p class="panel-kicker">推荐展示</p>
            <h3>重点说明模块</h3>
          </div>
        </div>
        <div class="leaderboard-list">
          <div v-for="(item, index) in leaderboard" :key="item.name" class="leader-item">
            <span class="leader-rank">0{{ index + 1 }}</span>
            <div class="leader-info">
              <strong>{{ item.name }}</strong>
              <span>{{ item.desc }}</span>
            </div>
            <el-progress :percentage="item.score" :show-text="false" :stroke-width="8" />
          </div>
        </div>
      </article>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import VChart from 'vue-echarts'
import { use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { LineChart, BarChart, PieChart, RadarChart } from 'echarts/charts'
import { GridComponent, TooltipComponent, LegendComponent, RadarComponent } from 'echarts/components'
import { ElMessage } from 'element-plus'
import { aiApi } from '@/api/ai'

use([CanvasRenderer, LineChart, BarChart, PieChart, RadarChart, GridComponent, TooltipComponent, LegendComponent, RadarComponent])

const router = useRouter()
const loading = ref(false)
const dashboardData = ref<any>(null)
const summary = computed(() => dashboardData.value?.summary || {})

const formatPct = (value: number | string | undefined) => `${Number(value || 0).toFixed(1)}%`

const signalItems = computed(() => [
  { label: '管理员账号', value: summary.value.adminCount ?? 0 },
  { label: '教师账号', value: summary.value.teacherCount ?? 0 },
  { label: '学生账号', value: summary.value.studentCount ?? 0 },
  { label: '待批改答卷', value: summary.value.pendingGradeCount ?? 0 },
])

const statCards = computed(() => [
  { label: '题目总量', value: summary.value.questionCount ?? 0, tag: 'QUESTION', note: '待审核题目', trend: `${summary.value.pendingQuestionCount ?? 0} 道`, up: (summary.value.pendingQuestionCount ?? 0) === 0 },
  { label: '试卷总量', value: summary.value.paperCount ?? 0, tag: 'PAPER', note: '已发布占比', trend: formatPct(summary.value.paperPublishRate), up: true },
  { label: '考试总量', value: summary.value.examCount ?? 0, tag: 'EXAM', note: '进行中考试', trend: `${summary.value.ongoingExamCount ?? 0} 场`, up: true },
  { label: '平均成绩', value: summary.value.avgScore ?? 0, tag: 'SCORE', note: '及格率', trend: formatPct(summary.value.passRate), up: (summary.value.passRate ?? 0) >= 60 },
])

const moduleCards = computed(() => [
  { key: 'users', path: '/users', code: 'M01', title: '用户管理', count: summary.value.userCount ?? 0, desc: '管理员、教师、学生账号总量与状态维护。' },
  { key: 'classes', path: '/classes', code: 'M02', title: '班级管理', count: summary.value.classCount ?? 0, desc: '维护班级档案、人数与授课教师归属。' },
  { key: 'knowledge-points', path: '/knowledge-points', code: 'M03', title: '知识点管理', count: summary.value.knowledgePointCount ?? 0, desc: `覆盖 ${summary.value.subjectCount ?? 0} 门课程的知识点字典。` },
  { key: 'questions', path: '/questions', code: 'M04', title: '题库管理', count: summary.value.questionCount ?? 0, desc: '维护题目录入、审核与 AI 生成内容。' },
  { key: 'papers', path: '/papers', code: 'M05', title: '试卷管理', count: summary.value.paperCount ?? 0, desc: '查看试卷草稿、发布状态与导出能力。' },
  { key: 'exams', path: '/exams', code: 'M06', title: '考试管理', count: summary.value.examCount ?? 0, desc: '管理考试发布、监控、成绩与批改流程。' },
])

const timeline = computed(() => dashboardData.value?.timeline || [])

const leaderboard = computed(() => {
  const cards = [...moduleCards.value].sort((a, b) => b.count - a.count)
  const max = cards[0]?.count || 1
  return cards.slice(0, 3).map((item) => ({
    name: item.title,
    desc: `当前数据量 ${item.count}`,
    score: Math.max(10, Math.round(item.count / max * 100))
  }))
})

const trendOption = computed(() => ({
  color: ['#0f172a', '#f97316'],
  tooltip: { trigger: 'axis' },
  legend: { bottom: 0, textStyle: { color: '#475569' } },
  grid: { left: 36, right: 16, top: 30, bottom: 40 },
  xAxis: {
    type: 'category',
    boundaryGap: false,
    data: dashboardData.value?.monthlyTrend?.labels || [],
    axisLine: { lineStyle: { color: '#cbd5e1' } },
    axisLabel: { color: '#64748b' },
  },
  yAxis: {
    type: 'value',
    axisLine: { show: false },
    splitLine: { lineStyle: { color: '#e2e8f0' } },
    axisLabel: { color: '#64748b' },
  },
  series: [
    { name: '考试与答卷增长', type: 'line', smooth: true, symbolSize: 8, areaStyle: { color: 'rgba(15,23,42,0.08)' }, data: dashboardData.value?.monthlyTrend?.activityData || [] },
    { name: '题库与资源维护', type: 'bar', barWidth: 20, data: dashboardData.value?.monthlyTrend?.maintenanceData || [] },
  ],
}))

const pieOption = computed(() => ({
  color: ['#0f172a', '#2563eb', '#f97316', '#14b8a6', '#f43f5e', '#8b5cf6'],
  tooltip: { trigger: 'item' },
  series: [{ type: 'pie', radius: ['48%', '72%'], label: { color: '#334155', formatter: '{b}\n{d}%' }, data: (dashboardData.value?.moduleCounts || []).map((item: any) => ({ name: item.label, value: item.value })) }],
}))

const radarOption = computed(() => ({
  color: ['#2563eb'],
  radar: {
    indicator: (dashboardData.value?.radar?.labels || []).map((name: string) => ({ name, max: 100 })),
    splitArea: { areaStyle: { color: ['#fff', '#f8fafc'] } },
    axisName: { color: '#334155' },
  },
  series: [{ type: 'radar', areaStyle: { color: 'rgba(37,99,235,0.18)' }, data: [{ value: dashboardData.value?.radar?.values || [] }] }],
}))

async function loadDashboard() {
  loading.value = true
  try {
    const res = await aiApi.adminDashboard()
    dashboardData.value = res.data || {}
  } catch {
    ElMessage.error('加载真实统计失败')
  } finally {
    loading.value = false
  }
}

function goModule(path: string) {
  router.push(path)
}

function goScreen() {
  router.push('/admin-screen')
}

onMounted(() => {
  loadDashboard()
})
</script>

<style scoped lang="scss">
.admin-center { display: flex; flex-direction: column; gap: 18px; color: #0f172a; }
.hero-panel, .panel, .stat-card, .module-card { border-radius: 24px; border: 1px solid rgba(15, 23, 42, 0.08); box-shadow: 0 18px 60px rgba(15, 23, 42, 0.08); }
.hero-panel { display: grid; grid-template-columns: 1.5fr 1fr; gap: 18px; padding: 28px; background: radial-gradient(circle at top left, rgba(249, 115, 22, 0.18), transparent 28%), linear-gradient(135deg, #fffaf3 0%, #ffffff 56%, #f8fbff 100%); }
.eyebrow { margin-bottom: 10px; color: #f97316; font-size: 12px; letter-spacing: 0.28em; font-weight: 700; }
.hero-copy h1 { font-family: Georgia, 'Times New Roman', serif; font-size: 38px; line-height: 1.1; margin-bottom: 14px; }
.hero-desc { max-width: 620px; color: #475569; line-height: 1.8; font-size: 15px; }
.hero-actions { display: flex; gap: 12px; margin-top: 22px; }
.hero-aside { display: flex; flex-direction: column; gap: 14px; }
.signal-card { padding: 22px; border-radius: 20px; background: #0f172a; color: #f8fafc; }
.signal-card span, .signal-item span { display: block; font-size: 12px; letter-spacing: 0.08em; text-transform: uppercase; }
.signal-card strong { display: block; font-size: 42px; margin: 10px 0 6px; font-family: Georgia, 'Times New Roman', serif; }
.signal-card small { color: rgba(248, 250, 252, 0.72); }
.signal-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
.signal-item { padding: 16px; border-radius: 18px; background: #fff; }
.signal-item strong { display: block; margin-top: 10px; font-size: 24px; }
.stat-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }
.stat-card { padding: 20px; background: #fff; }
.stat-top, .stat-foot, .module-head, .panel-head { display: flex; justify-content: space-between; align-items: center; }
.stat-label, .panel-kicker { font-size: 12px; text-transform: uppercase; letter-spacing: 0.18em; color: #64748b; }
.stat-tag { padding: 4px 8px; border-radius: 999px; background: #fff7ed; color: #c2410c; font-size: 11px; font-weight: 700; }
.stat-value { margin: 18px 0; font-size: 42px; font-family: Georgia, 'Times New Roman', serif; }
.stat-foot { color: #64748b; font-size: 13px; }
.stat-foot strong.up { color: #16a34a; }
.stat-foot strong.down { color: #ef4444; }
.board-grid { display: grid; grid-template-columns: 1.3fr 1fr 1fr; gap: 16px; }
.panel { padding: 20px; background: #fff; }
.panel-head h3 { margin-top: 8px; font-size: 22px; font-family: Georgia, 'Times New Roman', serif; }
.chart { height: 300px; margin-top: 10px; }
.chart.wide { height: 320px; }
.module-strip { display: grid; grid-template-columns: repeat(6, 1fr); gap: 14px; }
.module-card { padding: 18px; background: linear-gradient(180deg, #ffffff 0%, #fffaf3 100%); cursor: pointer; transition: transform 0.18s ease, box-shadow 0.18s ease; }
.module-card:hover { transform: translateY(-4px); box-shadow: 0 24px 60px rgba(15, 23, 42, 0.12); }
.module-code { color: #f97316; font-size: 12px; font-weight: 800; letter-spacing: 0.2em; }
.module-badge { font-size: 12px; color: #475569; }
.module-card h4 { margin: 18px 0 10px; font-size: 20px; }
.module-card p { color: #64748b; line-height: 1.7; font-size: 13px; }
.timeline-layout { display: grid; grid-template-columns: 1.2fr 0.8fr; gap: 16px; }
.timeline-list, .leaderboard-list { display: flex; flex-direction: column; gap: 12px; margin-top: 14px; }
.timeline-item, .leader-item { display: flex; align-items: center; gap: 12px; padding: 14px 0; border-bottom: 1px solid #e2e8f0; }
.timeline-item:last-child, .leader-item:last-child { border-bottom: none; }
.timeline-dot { width: 12px; height: 12px; border-radius: 50%; background: linear-gradient(135deg, #0f172a, #f97316); flex-shrink: 0; }
.timeline-body { flex: 1; }
.timeline-title { font-weight: 700; margin-bottom: 6px; }
.timeline-meta, .timeline-time, .leader-info span { color: #64748b; font-size: 13px; }
.leader-rank { width: 42px; font-size: 18px; font-weight: 800; color: #f97316; }
.leader-info { flex: 1; display: flex; flex-direction: column; gap: 4px; }
@media (max-width: 1280px) {
  .stat-row, .module-strip, .board-grid, .timeline-layout, .hero-panel { grid-template-columns: repeat(2, 1fr); }
  .hero-copy, .hero-aside { grid-column: span 2; }
}
@media (max-width: 900px) {
  .stat-row, .module-strip, .board-grid, .timeline-layout, .hero-panel { grid-template-columns: 1fr; }
  .hero-copy, .hero-aside { grid-column: span 1; }
}
</style>
