<template>
  <div class="admin-screen" v-loading="loading">
    <div class="screen-overlay"></div>

    <header class="screen-header">
      <div>
        <p class="screen-kicker">DATA SCREEN</p>
        <h1>教学管理数据大屏</h1>
      </div>
      <div class="screen-meta">
        <div class="meta-chip">真实统计模式</div>
        <div class="meta-chip accent">{{ nowText }}</div>
      </div>
    </header>

    <section class="screen-stats">
      <article v-for="item in stats" :key="item.label" class="screen-stat">
        <span>{{ item.label }}</span>
        <strong>{{ item.value }}</strong>
        <small>{{ item.note }}</small>
      </article>
    </section>

    <section class="screen-grid">
      <article class="screen-panel tall">
        <div class="panel-title">近 7 日活跃趋势</div>
        <v-chart class="screen-chart" :option="trendOption" autoresize />
      </article>

      <article class="screen-panel">
        <div class="panel-title">模块数据量</div>
        <v-chart class="screen-chart" :option="barOption" autoresize />
      </article>

      <article class="screen-panel">
        <div class="panel-title">用户角色分布</div>
        <v-chart class="screen-chart" :option="pieOption" autoresize />
      </article>

      <article class="screen-panel">
        <div class="panel-title">核心运营指标</div>
        <v-chart class="screen-chart" :option="radarOption" autoresize />
      </article>

      <article class="screen-panel board">
        <div class="panel-title">实时播报</div>
        <div class="broadcast-list">
          <div v-for="item in broadcasts" :key="item.title" class="broadcast-item">
            <strong>{{ item.title }}</strong>
            <span>{{ item.desc }}</span>
          </div>
        </div>
      </article>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import dayjs from 'dayjs'
import VChart from 'vue-echarts'
import { use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { LineChart, BarChart, PieChart, RadarChart } from 'echarts/charts'
import { GridComponent, TooltipComponent, LegendComponent, RadarComponent } from 'echarts/components'
import { ElMessage } from 'element-plus'
import { aiApi } from '@/api/ai'

use([CanvasRenderer, LineChart, BarChart, PieChart, RadarChart, GridComponent, TooltipComponent, LegendComponent, RadarComponent])

const nowText = dayjs().format('YYYY-MM-DD HH:mm')
const loading = ref(false)
const dashboardData = ref<any>(null)
const summary = computed(() => dashboardData.value?.summary || {})

const formatPct = (value: number | string | undefined) => `${Number(value || 0).toFixed(1)}%`

const stats = computed(() => [
  { label: '注册学生', value: summary.value.studentCount ?? 0, note: `账号启用率 ${formatPct(summary.value.enabledUserRate)}` },
  { label: '知识点总量', value: summary.value.knowledgePointCount ?? 0, note: `覆盖课程 ${summary.value.subjectCount ?? 0} 门` },
  { label: '考试场次', value: summary.value.examCount ?? 0, note: `进行中 ${summary.value.ongoingExamCount ?? 0} 场` },
  { label: '答卷总数', value: summary.value.recordCount ?? 0, note: `已批改 ${summary.value.gradedRecordCount ?? 0} 份` },
])

const broadcasts = computed(() => dashboardData.value?.broadcasts || [])

const trendOption = computed(() => ({
  color: ['#22d3ee', '#38bdf8'],
  tooltip: { trigger: 'axis' },
  grid: { left: 36, right: 16, top: 30, bottom: 24 },
  xAxis: { type: 'category', data: dashboardData.value?.weeklyTrend?.labels || [], axisLabel: { color: '#94a3b8' } },
  yAxis: { type: 'value', splitLine: { lineStyle: { color: 'rgba(148,163,184,0.16)' } }, axisLabel: { color: '#94a3b8' } },
  series: [
    { type: 'line', smooth: true, symbol: 'circle', symbolSize: 8, areaStyle: { color: 'rgba(34,211,238,0.12)' }, data: dashboardData.value?.weeklyTrend?.visitData || [] },
  ],
}))

const barOption = computed(() => ({
  color: ['#f97316'],
  tooltip: { trigger: 'axis' },
  grid: { left: 90, right: 20, top: 20, bottom: 20 },
  xAxis: { type: 'value', axisLabel: { color: '#94a3b8' }, splitLine: { lineStyle: { color: 'rgba(148,163,184,0.12)' } } },
  yAxis: { type: 'category', axisLabel: { color: '#cbd5e1' }, data: (dashboardData.value?.moduleCounts || []).map((item: any) => item.label) },
  series: [{ type: 'bar', barWidth: 14, data: (dashboardData.value?.moduleCounts || []).map((item: any) => item.value) }],
}))

const pieOption = computed(() => ({
  color: ['#22d3ee', '#2dd4bf', '#fb7185', '#f59e0b'],
  tooltip: { trigger: 'item' },
  series: [{ type: 'pie', radius: ['42%', '68%'], label: { color: '#e2e8f0' }, data: (dashboardData.value?.roleDistribution || []).map((item: any) => ({ name: item.label, value: item.value })) }],
}))

const radarOption = computed(() => ({
  color: ['#38bdf8'],
  radar: {
    indicator: (dashboardData.value?.radar?.labels || []).map((name: string) => ({ name, max: 100 })),
    splitArea: { areaStyle: { color: ['rgba(15,23,42,0.4)', 'rgba(15,23,42,0.2)'] } },
    axisName: { color: '#cbd5e1' },
  },
  series: [{ type: 'radar', areaStyle: { color: 'rgba(56,189,248,0.16)' }, data: [{ value: dashboardData.value?.radar?.values || [] }] }],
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

onMounted(() => {
  loadDashboard()
})
</script>

<style scoped lang="scss">
.admin-screen {
  position: relative;
  min-height: calc(100vh - 136px);
  overflow: hidden;
  border-radius: 28px;
  padding: 26px;
  background:
    radial-gradient(circle at 20% 20%, rgba(34, 211, 238, 0.16), transparent 20%),
    radial-gradient(circle at 80% 12%, rgba(249, 115, 22, 0.14), transparent 18%),
    linear-gradient(135deg, #020617 0%, #081226 46%, #0f172a 100%);
  color: #e2e8f0;
}

.screen-overlay {
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(rgba(148,163,184,0.06) 1px, transparent 1px),
    linear-gradient(90deg, rgba(148,163,184,0.06) 1px, transparent 1px);
  background-size: 28px 28px;
  pointer-events: none;
}

.screen-header,
.screen-stats,
.screen-grid { position: relative; z-index: 1; }

.screen-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 20px;
}

.screen-kicker {
  color: #38bdf8;
  letter-spacing: 0.28em;
  font-size: 12px;
  margin-bottom: 10px;
}

.screen-header h1 {
  font-size: 40px;
  font-family: Georgia, 'Times New Roman', serif;
}

.screen-meta { display: flex; gap: 10px; }
.meta-chip {
  padding: 10px 14px;
  border-radius: 999px;
  border: 1px solid rgba(148,163,184,0.18);
  background: rgba(15,23,42,0.48);
}
.meta-chip.accent { color: #fbbf24; }

.screen-stats {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 14px;
  margin-bottom: 18px;
}

.screen-stat,
.screen-panel {
  border-radius: 24px;
  border: 1px solid rgba(148,163,184,0.16);
  background: rgba(15,23,42,0.56);
  backdrop-filter: blur(8px);
}

.screen-stat {
  padding: 18px 20px;
}

.screen-stat span,
.screen-stat small {
  color: #94a3b8;
}

.screen-stat strong {
  display: block;
  margin: 14px 0 8px;
  font-size: 34px;
  color: #f8fafc;
}

.screen-grid {
  display: grid;
  grid-template-columns: 1.2fr 0.8fr 0.8fr;
  gap: 16px;
}

.screen-panel { padding: 18px; }
.screen-panel.tall { grid-column: span 1; }
.panel-title { margin-bottom: 10px; color: #cbd5e1; font-size: 14px; letter-spacing: 0.12em; text-transform: uppercase; }
.screen-chart { height: 280px; }
.tall .screen-chart { height: 320px; }

.board .broadcast-list { display: flex; flex-direction: column; gap: 12px; }
.broadcast-item {
  padding: 12px 0;
  border-bottom: 1px solid rgba(148,163,184,0.12);
}
.broadcast-item:last-child { border-bottom: none; }
.broadcast-item strong { display: block; margin-bottom: 6px; color: #f8fafc; }
.broadcast-item span { color: #94a3b8; line-height: 1.7; }

@media (max-width: 1280px) {
  .screen-stats,
  .screen-grid { grid-template-columns: repeat(2, 1fr); }
}

@media (max-width: 900px) {
  .screen-header,
  .screen-stats,
  .screen-grid { grid-template-columns: 1fr; }
  .screen-header { flex-direction: column; gap: 12px; }
  .screen-meta { flex-wrap: wrap; }
}
</style>
