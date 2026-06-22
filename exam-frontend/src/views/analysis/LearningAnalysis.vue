<template>
  <div class="analysis-page">

    <!-- 顶部：选择考试 -->
    <div class="top-bar">
      <div class="top-bar-left">
        <el-select
          v-model="selectedExamId"
          placeholder="请选择要分析的考试"
          style="width: 340px"
          filterable
          @change="onExamChange"
        >
          <el-option
            v-for="exam in examList"
            :key="exam.id"
            :label="exam.title"
            :value="exam.id"
          />
        </el-select>
        <el-button
          :icon="Refresh"
          :loading="loadingAnalysis"
          :disabled="!selectedExamId"
          @click="loadAnalysis"
        >
          刷新
        </el-button>
      </div>
      <div class="top-bar-right" v-if="selectedExamId && !loadingAnalysis">
        <el-tag type="info" size="large">
          参与学生：{{ summaryStats.studentCount }} 人
        </el-tag>
        <el-tag type="warning" size="large">
          总答题量：{{ summaryStats.totalAnswers }} 条
        </el-tag>
        <el-tag type="danger" size="large">
          平均错误率：{{ summaryStats.avgErrorRate }}%
        </el-tag>
      </div>
    </div>

    <!-- 无数据提示 -->
    <el-empty
      v-if="!selectedExamId"
      description="请先选择一场考试，系统将自动分析学情数据"
      :image-size="120"
      style="margin-top: 60px"
    />

    <template v-else-if="!loadingAnalysis">

      <!-- ===== 第一行：知识点错误率分析 ===== -->
      <div class="section-card" v-if="knowledgeErrorRates.length">
        <div class="section-header">
          <span class="section-title">
            <el-icon><TrendCharts /></el-icon>
            知识点错误率分析
          </span>
          <el-tag type="danger" v-if="weakPoints.length">
            高危知识点 {{ weakPoints.length }} 个（错误率 ≥ 60%）
          </el-tag>
        </div>

        <div class="kp-layout">
          <!-- 左：ECharts图表 -->
          <v-chart class="kp-chart" :option="chartOption" autoresize />

          <!-- 右：知识点列表 -->
          <div class="kp-table-wrap">
            <el-table
              :data="knowledgeErrorRates"
              size="small"
              max-height="360"
              stripe
            >
              <el-table-column label="知识点" prop="knowledgePointName" min-width="120" show-overflow-tooltip />
              <el-table-column label="答题人次" prop="totalAnswers" width="80" align="center" />
              <el-table-column label="错误率" width="100" align="center">
                <template #default="{ row }">
                  <el-tag
                    :type="errorRateTag(row.errorRate)"
                    size="small"
                  >
                    {{ row.errorRate }}%
                  </el-tag>
                </template>
              </el-table-column>
              <el-table-column label="操作" width="140" align="center">
                <template #default="{ row }">
                  <el-button
                    size="small"
                    type="primary"
                    plain
                    @click="openVariantDialog(row)"
                  >变式题</el-button>
                  <el-button
                    size="small"
                    type="warning"
                    plain
                    @click="openLadderDialog(row)"
                  >分层题</el-button>
                </template>
              </el-table-column>
            </el-table>
          </div>
        </div>
      </div>

      <!-- ===== 第二行：高频错题列表 ===== -->
      <div class="section-card" v-if="highFrequencyErrors.length">
        <div class="section-header">
          <span class="section-title">
            <el-icon><Warning /></el-icon>
            高频错题 TOP {{ highFrequencyErrors.length }}
          </span>
          <el-button size="small" @click="addAllErrorQuestions">
            全部加入候选
          </el-button>
        </div>

        <el-table
          :data="highFrequencyErrors"
          size="small"
          @selection-change="onErrorQuestionSelect"
          stripe
        >
          <el-table-column type="selection" width="44" />
          <el-table-column label="题目内容" min-width="200" show-overflow-tooltip>
            <template #default="{ row }">
              <span class="q-title">{{ row.title }}</span>
            </template>
          </el-table-column>
          <el-table-column label="题型" width="70" align="center">
            <template #default="{ row }">
              <el-tag size="small" type="info">{{ typeLabel(row.type) }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="难度" width="70" align="center">
            <template #default="{ row }">
              <el-tag size="small" :type="diffTag(row.difficulty)">{{ diffLabel(row.difficulty) }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="答题次数" prop="totalAttempts" width="80" align="center" />
          <el-table-column label="错误率" width="90" align="center">
            <template #default="{ row }">
              <span class="error-rate" :class="errorRateClass(row.errorRate)">
                {{ row.errorRate }}%
              </span>
            </template>
          </el-table-column>
          <el-table-column label="知识点" width="140" show-overflow-tooltip>
            <template #default="{ row }">
              <el-tag
                v-for="name in row.knowledgePointNames"
                :key="name"
                size="small"
                style="margin-right: 2px"
              >{{ name }}</el-tag>
              <span v-if="!row.knowledgePointNames?.length" class="text-muted">—</span>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="120" align="center">
            <template #default="{ row }">
              <el-button
                size="small"
                type="primary"
                plain
                @click="addExistingQuestion(row)"
                :disabled="isQuestionSelected(row.questionId)"
              >
                {{ isQuestionSelected(row.questionId) ? '已选' : '加入候选' }}
              </el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <!-- 空数据提示 -->
      <el-empty
        v-if="!knowledgeErrorRates.length && !highFrequencyErrors.length"
        description="该考试暂无足够的答题数据（需要学生已提交答卷）"
        :image-size="100"
        style="margin-top: 40px"
      />
    </template>

    <!-- 加载中 -->
    <div v-if="loadingAnalysis && selectedExamId" class="loading-mask">
      <el-icon class="is-loading" :size="40"><Loading /></el-icon>
      <p>正在分析学情数据...</p>
    </div>

    <!-- ===== 候选题目浮动面板 ===== -->
    <transition name="slide-up">
      <div class="candidate-panel" v-if="candidateQuestions.length">
        <div class="candidate-header">
          <span class="candidate-title">
            <el-icon><DocumentChecked /></el-icon>
            候选题目
            <el-badge :value="candidateQuestions.length" type="danger" class="badge" />
          </span>
          <div class="candidate-actions">
            <el-button
              type="danger"
              size="small"
              plain
              @click="candidateQuestions = []"
            >清空</el-button>
            <el-button
              type="primary"
              size="small"
              :icon="DocumentAdd"
              @click="openCreatePaperDialog"
            >创建专项练习卷</el-button>
          </div>
        </div>
        <div class="candidate-list">
          <div
            v-for="(q, idx) in candidateQuestions"
            :key="`${q.questionId ?? 'new'}-${idx}`"
            class="candidate-item"
          >
            <el-tag size="small" :type="q.isNew ? 'success' : 'info'" class="q-source-tag">
              {{ q.isNew ? 'AI生成' : '原题' }}
            </el-tag>
            <span class="candidate-q-title">{{ q.title }}</span>
            <el-tag size="small" :type="diffTag(q.difficulty)">{{ diffLabel(q.difficulty) }}</el-tag>
            <el-icon class="remove-btn" @click="removeCandidate(idx)"><Close /></el-icon>
          </div>
        </div>
      </div>
    </transition>

    <!-- ===== 变式题生成对话框 ===== -->
    <el-dialog
      v-model="variantDialog.visible"
      title="生成变式题"
      width="680px"
      :close-on-click-modal="false"
    >
      <div class="gen-config">
        <el-form :model="variantForm" label-width="90px" size="small">
          <el-form-item label="知识点">
            <el-input :value="variantForm.knowledgePointName" disabled />
          </el-form-item>
          <el-row :gutter="16">
            <el-col :span="8">
              <el-form-item label="题型">
                <el-select v-model="variantForm.type" style="width:100%">
                  <el-option :value="1" label="单选题" />
                  <el-option :value="2" label="多选题" />
                  <el-option :value="3" label="判断题" />
                  <el-option :value="4" label="填空题" />
                  <el-option :value="5" label="简答题" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="8">
              <el-form-item label="难度">
                <el-select v-model="variantForm.difficulty" style="width:100%">
                  <el-option :value="1" label="简单" />
                  <el-option :value="2" label="中等" />
                  <el-option :value="3" label="困难" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="8">
              <el-form-item label="数量">
                <el-input-number v-model="variantForm.count" :min="1" :max="5" style="width:100%" />
              </el-form-item>
            </el-col>
          </el-row>
        </el-form>

        <el-button
          type="primary"
          :loading="generatingVariant"
          @click="doGenerateVariant"
          style="width:100%"
        >
          {{ generatingVariant ? 'AI 生成中...' : '开始生成' }}
        </el-button>
      </div>

      <div v-if="variantPreview.length" class="preview-section">
        <div class="preview-title">预览（共 {{ variantPreview.length }} 题）</div>
        <div
          v-for="(q, i) in variantPreview"
          :key="i"
          class="preview-q"
        >
          <div class="preview-q-header">
            <span class="preview-q-num">第 {{ i + 1 }} 题</span>
            <el-tag size="small" :type="diffTag(q.difficulty)">{{ diffLabel(q.difficulty) }}</el-tag>
          </div>
          <div class="preview-q-title">{{ q.title }}</div>
          <div v-if="q.options" class="preview-options">
            <div
              v-for="opt in parseOptions(q.options)"
              :key="opt.key"
              class="preview-opt"
              :class="{ correct: isCorrectOption(q, opt.key) }"
            >
              {{ opt.key }}. {{ opt.value }}
            </div>
          </div>
          <div class="preview-answer">答案：{{ q.answer }}</div>
          <div v-if="q.explanation" class="preview-explanation">解析：{{ q.explanation }}</div>
        </div>
      </div>

      <template #footer>
        <el-button @click="variantDialog.visible = false">关闭</el-button>
        <el-button
          type="primary"
          :disabled="!variantPreview.length"
          @click="addPreviewToCandidate(variantPreview, variantDialog.kpId)"
        >
          全部加入候选（{{ variantPreview.length }} 题）
        </el-button>
      </template>
    </el-dialog>

    <!-- ===== 分层题生成对话框 ===== -->
    <el-dialog
      v-model="ladderDialog.visible"
      title="生成分层练习题（从易到难）"
      width="680px"
      :close-on-click-modal="false"
    >
      <div class="gen-config">
        <el-form :model="ladderForm" label-width="90px" size="small">
          <el-form-item label="知识点">
            <el-input :value="ladderForm.knowledgePointName" disabled />
          </el-form-item>
          <el-row :gutter="16">
            <el-col :span="12">
              <el-form-item label="题型">
                <el-select v-model="ladderForm.type" style="width:100%">
                  <el-option :value="1" label="单选题" />
                  <el-option :value="2" label="多选题" />
                  <el-option :value="3" label="判断题" />
                  <el-option :value="4" label="填空题" />
                  <el-option :value="5" label="简答题" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="每档题数">
                <el-input-number v-model="ladderForm.countPerLevel" :min="1" :max="3" style="width:100%" />
              </el-form-item>
            </el-col>
          </el-row>
        </el-form>
        <el-alert type="info" :closable="false" style="margin-bottom:12px">
          系统将分别生成简单、中等、困难三个难度各 {{ ladderForm.countPerLevel }} 道题，共 {{ ladderForm.countPerLevel * 3 }} 道
        </el-alert>
        <el-button
          type="primary"
          :loading="generatingLadder"
          @click="doGenerateLadder"
          style="width:100%"
        >
          {{ generatingLadder ? 'AI 生成中...' : '开始生成' }}
        </el-button>
      </div>

      <div v-if="ladderPreview.length" class="preview-section">
        <div class="preview-title">预览（共 {{ ladderPreview.length }} 题）</div>
        <template v-for="diff in [1,2,3]" :key="diff">
          <div class="ladder-level-header">
            <el-tag :type="diffTag(diff)">{{ diffLabel(diff) }}难度</el-tag>
          </div>
          <div
            v-for="(q, i) in ladderPreview.filter(x => x.difficulty === diff)"
            :key="i"
            class="preview-q"
          >
            <div class="preview-q-title">{{ q.title }}</div>
            <div v-if="q.options" class="preview-options">
              <div
                v-for="opt in parseOptions(q.options)"
                :key="opt.key"
                class="preview-opt"
                :class="{ correct: isCorrectOption(q, opt.key) }"
              >
                {{ opt.key }}. {{ opt.value }}
              </div>
            </div>
            <div class="preview-answer">答案：{{ q.answer }}</div>
            <div v-if="q.explanation" class="preview-explanation">解析：{{ q.explanation }}</div>
          </div>
        </template>
      </div>

      <template #footer>
        <el-button @click="ladderDialog.visible = false">关闭</el-button>
        <el-button
          type="primary"
          :disabled="!ladderPreview.length"
          @click="addPreviewToCandidate(ladderPreview, ladderDialog.kpId)"
        >
          全部加入候选（{{ ladderPreview.length }} 题）
        </el-button>
      </template>
    </el-dialog>

    <!-- ===== 创建试卷对话框 ===== -->
    <el-dialog
      v-model="createPaperDialog"
      title="创建专项练习卷"
      width="520px"
      :close-on-click-modal="false"
    >
      <el-form :model="paperForm" label-width="100px" size="default">
        <el-form-item label="试卷标题" required>
          <el-input v-model="paperForm.title" placeholder="请输入试卷标题" />
        </el-form-item>
        <el-form-item label="学科" required>
          <el-input v-model="paperForm.subject" placeholder="如：数学" />
        </el-form-item>
        <el-form-item label="考试时长" required>
          <el-input-number
            v-model="paperForm.duration"
            :min="10"
            :max="300"
            :step="10"
            style="width:100%"
          />
          <span style="margin-left:8px;color:#94a3b8">分钟</span>
        </el-form-item>
        <el-form-item label="每题分值">
          <el-input-number
            v-model="paperForm.scorePerQuestion"
            :min="1"
            :max="20"
            style="width:100%"
          />
          <span style="margin-left:8px;color:#94a3b8">分（AI生成题目适用）</span>
        </el-form-item>
      </el-form>

      <div class="paper-preview-list">
        <div class="paper-preview-title">
          将包含 {{ candidateQuestions.length }} 道题目：
        </div>
        <div
          v-for="(q, i) in candidateQuestions"
          :key="i"
          class="paper-preview-item"
        >
          <span class="paper-item-num">{{ i + 1 }}.</span>
          <span class="paper-item-title">{{ q.title }}</span>
          <el-tag size="small" :type="q.isNew ? 'success' : 'info'">
            {{ q.isNew ? 'AI' : '原题' }}
          </el-tag>
        </div>
      </div>

      <template #footer>
        <el-button @click="createPaperDialog = false">取消</el-button>
        <el-button
          type="primary"
          :loading="creatingPaper"
          @click="doCreatePaper"
        >
          确认创建
        </el-button>
      </template>
    </el-dialog>

  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  Refresh, Warning, TrendCharts, DocumentChecked, DocumentAdd,
  Close, Loading
} from '@element-plus/icons-vue'
import VChart from 'vue-echarts'
import { use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { BarChart } from 'echarts/charts'
import { GridComponent, TooltipComponent, MarkLineComponent } from 'echarts/components'
import { examApi } from '@/api/exam'

use([CanvasRenderer, BarChart, GridComponent, TooltipComponent, MarkLineComponent])
import { paperApi } from '@/api/paper'
import { analysisApi, type KnowledgeErrorRate, type HighFrequencyError } from '@/api/learningAnalysis'
import type { Question } from '@/api/question'

const router = useRouter()

// ===== 考试选择 =====
const examList = ref<any[]>([])
const selectedExamId = ref<number | null>(null)
const loadingAnalysis = ref(false)

// ===== 分析数据 =====
const knowledgeErrorRates = ref<KnowledgeErrorRate[]>([])
const highFrequencyErrors = ref<HighFrequencyError[]>([])

const summaryStats = computed(() => {
  const studentSet = new Set<number>()
  let totalAnswers = 0
  let errorSum = 0
  knowledgeErrorRates.value.forEach(k => {
    totalAnswers += k.totalAnswers
    errorSum += k.errorRate
  })
  return {
    studentCount: knowledgeErrorRates.value[0]?.studentCount ?? 0,
    totalAnswers,
    avgErrorRate: knowledgeErrorRates.value.length
      ? (errorSum / knowledgeErrorRates.value.length).toFixed(1)
      : '0.0',
  }
})

const weakPoints = computed(() =>
  knowledgeErrorRates.value.filter(k => k.errorRate >= 60)
)

// ===== ECharts（声明式，随数据自动更新）=====
const chartOption = computed(() => {
  const data = [...knowledgeErrorRates.value].reverse()
  const names = data.map(k => k.knowledgePointName)
  const rates = data.map(k => k.errorRate)
  const colors = rates.map(r => (r >= 60 ? '#ef4444' : r >= 30 ? '#f59e0b' : '#22c55e'))
  return {
    grid: { left: 16, right: 32, top: 8, bottom: 8, containLabel: true },
    xAxis: {
      type: 'value',
      max: 100,
      axisLabel: { formatter: '{value}%', fontSize: 11 },
      splitLine: { lineStyle: { color: '#f1f5f9' } },
    },
    yAxis: {
      type: 'category',
      data: names,
      axisLabel: { fontSize: 11, width: 100, overflow: 'truncate', color: '#475569' },
    },
    tooltip: {
      trigger: 'axis',
      formatter: (params: any) => {
        const p = params[0]
        const kp = knowledgeErrorRates.value.find(k => k.knowledgePointName === p.name)
        return `${p.name}<br/>错误率：<b>${p.value}%</b><br/>答题人次：${kp?.totalAnswers ?? '-'}`
      },
    },
    series: [
      {
        type: 'bar',
        data: rates.map((v, i) => ({ value: v, itemStyle: { color: colors[i] } })),
        label: { show: true, position: 'right', formatter: '{c}%', fontSize: 11, color: '#475569' },
        barMaxWidth: 20,
        markLine: {
          silent: true,
          symbol: 'none',
          data: [{ xAxis: 60, lineStyle: { color: '#ef4444', type: 'dashed', width: 1.5 } }],
          label: { show: true, formatter: '高危线 60%', color: '#ef4444', fontSize: 11 },
        },
      },
    ],
  }
})

// ===== 候选题目 =====
interface CandidateQuestion {
  questionId?: number
  title: string
  difficulty: number
  type: number
  subject: string
  options?: string
  answer: string
  explanation?: string
  knowledgePointId?: number
  isNew: boolean
}

const candidateQuestions = ref<CandidateQuestion[]>([])

function isQuestionSelected(questionId: number) {
  return candidateQuestions.value.some(q => q.questionId === questionId)
}

function addExistingQuestion(row: HighFrequencyError) {
  if (isQuestionSelected(row.questionId)) return
  candidateQuestions.value.push({
    questionId: row.questionId,
    title: row.title,
    difficulty: row.difficulty,
    type: row.type,
    subject: row.subject,
    options: row.options,
    answer: row.answer,
    explanation: row.explanation,
    isNew: false,
  })
  ElMessage.success('已加入候选')
}

function addAllErrorQuestions() {
  const added = highFrequencyErrors.value.filter(r => !isQuestionSelected(r.questionId))
  added.forEach(r => addExistingQuestion(r))
  if (added.length) ElMessage.success(`已加入 ${added.length} 道题目`)
}

function removeCandidate(idx: number) {
  candidateQuestions.value.splice(idx, 1)
}

function onErrorQuestionSelect(rows: HighFrequencyError[]) {
  // 当表格多选时，将未选中的移出候选（仅处理本表格来源的题目）
  const tableIds = highFrequencyErrors.value.map(r => r.questionId)
  const selectedIds = new Set(rows.map(r => r.questionId))
  candidateQuestions.value = candidateQuestions.value.filter(
    c => c.isNew || !tableIds.includes(c.questionId!) || selectedIds.has(c.questionId!)
  )
  rows.forEach(r => {
    if (!isQuestionSelected(r.questionId)) addExistingQuestion(r)
  })
}

function addPreviewToCandidate(questions: Question[], kpId: number) {
  questions.forEach(q => {
    candidateQuestions.value.push({
      title: q.title,
      difficulty: q.difficulty,
      type: q.type,
      subject: q.subject,
      options: q.options,
      answer: q.answer,
      explanation: q.explanation,
      knowledgePointId: kpId,
      isNew: true,
    })
  })
  ElMessage.success(`已加入 ${questions.length} 道题目到候选`)
}

// ===== 变式题 =====
const variantDialog = ref({ visible: false, kpId: 0 })
const generatingVariant = ref(false)
const variantPreview = ref<Question[]>([])
const variantForm = ref({
  knowledgePointId: 0,
  knowledgePointName: '',
  subject: '',
  type: 1,
  difficulty: 2,
  count: 3,
  errorRate: 0,
})

function openVariantDialog(row: KnowledgeErrorRate) {
  variantPreview.value = []
  variantForm.value = {
    knowledgePointId: row.knowledgePointId,
    knowledgePointName: row.knowledgePointName,
    subject: row.subject,
    type: 1,
    difficulty: 2,
    count: 3,
    errorRate: row.errorRate,
  }
  variantDialog.value = { visible: true, kpId: row.knowledgePointId }
}

async function doGenerateVariant() {
  generatingVariant.value = true
  try {
    const res = await analysisApi.generateVariant(variantForm.value)
    variantPreview.value = res.data
    if (!res.data.length) ElMessage.warning('AI未能生成有效题目，请重试')
  } catch {
    ElMessage.error('生成失败，请稍后重试')
  } finally {
    generatingVariant.value = false
  }
}

// ===== 分层题 =====
const ladderDialog = ref({ visible: false, kpId: 0 })
const generatingLadder = ref(false)
const ladderPreview = ref<Question[]>([])
const ladderForm = ref({
  knowledgePointId: 0,
  knowledgePointName: '',
  subject: '',
  type: 1,
  countPerLevel: 2,
})

function openLadderDialog(row: KnowledgeErrorRate) {
  ladderPreview.value = []
  ladderForm.value = {
    knowledgePointId: row.knowledgePointId,
    knowledgePointName: row.knowledgePointName,
    subject: row.subject,
    type: 1,
    countPerLevel: 2,
  }
  ladderDialog.value = { visible: true, kpId: row.knowledgePointId }
}

async function doGenerateLadder() {
  generatingLadder.value = true
  try {
    const res = await analysisApi.generateLadder(ladderForm.value)
    ladderPreview.value = res.data
    if (!res.data.length) ElMessage.warning('AI未能生成有效题目，请重试')
  } catch {
    ElMessage.error('生成失败，请稍后重试')
  } finally {
    generatingLadder.value = false
  }
}

// ===== 创建试卷 =====
const createPaperDialog = ref(false)
const creatingPaper = ref(false)
const paperForm = ref({
  title: '',
  subject: '',
  duration: 60,
  scorePerQuestion: 5,
})

function openCreatePaperDialog() {
  if (!candidateQuestions.value.length) {
    ElMessage.warning('请先选择候选题目')
    return
  }
  const subjects = [...new Set(candidateQuestions.value.map(q => q.subject).filter(Boolean))]
  paperForm.value.subject = subjects[0] ?? ''
  paperForm.value.title = `专项练习卷 - ${paperForm.value.subject}`
  createPaperDialog.value = true
}

async function doCreatePaper() {
  if (!paperForm.value.title.trim()) {
    ElMessage.warning('请填写试卷标题')
    return
  }
  creatingPaper.value = true
  try {
    // 1. 保存 AI 生成的新题目，获取 ID
    const newQuestions = candidateQuestions.value.filter(q => q.isNew)
    let newIds: number[] = []
    if (newQuestions.length) {
      const saveRes = await analysisApi.saveQuestions({
        questions: newQuestions.map(q => ({
          title: q.title,
          type: q.type,
          subject: q.subject,
          difficulty: q.difficulty,
          options: q.options,
          answer: q.answer,
          explanation: q.explanation,
          knowledgePointId: q.knowledgePointId,
        })),
      })
      newIds = saveRes.data
    }

    // 2. 合并所有题目 ID（原题 + 新保存的）
    const existingIds = candidateQuestions.value
      .filter(q => !q.isNew && q.questionId)
      .map(q => q.questionId!)

    const allIds = [...existingIds, ...newIds]
    const questions = allIds.map((id, idx) => ({
      questionId: id,
      score: paperForm.value.scorePerQuestion,
      sortOrder: idx + 1,
    }))

    // 3. 创建试卷
    await paperApi.create({
      title: paperForm.value.title,
      subject: paperForm.value.subject,
      duration: paperForm.value.duration,
      questions,
    })

    ElMessage.success('专项练习卷创建成功！')
    createPaperDialog.value = false
    candidateQuestions.value = []

    await ElMessageBox.confirm('试卷已创建，是否跳转到试卷管理页面？', '创建成功', {
      confirmButtonText: '跳转',
      cancelButtonText: '留在此页',
      type: 'success',
    })
    router.push('/papers')
  } catch (err: any) {
    if (err !== 'cancel') ElMessage.error('创建失败：' + (err?.message ?? '未知错误'))
  } finally {
    creatingPaper.value = false
  }
}

// ===== 数据加载 =====
async function loadExamList() {
  try {
    const res = await examApi.teacherList()
    examList.value = (res as any).data ?? []
  } catch {
    ElMessage.error('加载考试列表失败')
  }
}

async function loadAnalysis() {
  if (!selectedExamId.value) return
  loadingAnalysis.value = true
  knowledgeErrorRates.value = []
  highFrequencyErrors.value = []
  try {
    const [kpRes, errRes] = await Promise.all([
      analysisApi.knowledgeErrorRate(selectedExamId.value),
      analysisApi.highFrequencyErrors(selectedExamId.value, 15),
    ])
    knowledgeErrorRates.value = kpRes.data
    highFrequencyErrors.value = errRes.data
  } catch {
    ElMessage.error('加载学情数据失败')
  } finally {
    loadingAnalysis.value = false
  }
}

function onExamChange() {
  candidateQuestions.value = []
  loadAnalysis()
}

// ===== 工具函数 =====
function typeLabel(type: number) {
  return ['', '单选', '多选', '判断', '填空', '简答'][type] ?? '未知'
}

function diffLabel(diff: number) {
  return { 1: '简单', 2: '中等', 3: '困难' }[diff] ?? '-'
}

function diffTag(diff: number): 'success' | 'warning' | 'danger' | 'info' {
  return { 1: 'success', 2: 'warning', 3: 'danger' }[diff] as any ?? 'info'
}

function errorRateTag(rate: number): 'success' | 'warning' | 'danger' {
  if (rate >= 60) return 'danger'
  if (rate >= 30) return 'warning'
  return 'success'
}

function errorRateClass(rate: number) {
  if (rate >= 60) return 'rate-danger'
  if (rate >= 30) return 'rate-warning'
  return 'rate-ok'
}

function parseOptions(optionsJson: string | undefined) {
  if (!optionsJson) return []
  try {
    return JSON.parse(optionsJson) as { key: string; value: string }[]
  } catch {
    return []
  }
}

function isCorrectOption(q: Question, key: string) {
  if (!q.answer) return false
  return q.answer.toUpperCase().includes(key.toUpperCase())
}

onMounted(() => {
  loadExamList()
})
</script>

<style scoped lang="scss">
.analysis-page {
  display: flex;
  flex-direction: column;
  gap: 20px;
  padding-bottom: 100px;
}

/* ===== 顶部栏 ===== */
.top-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 12px;
  background: #fff;
  border-radius: 12px;
  padding: 16px 20px;
  box-shadow: 0 1px 6px rgba(26, 86, 219, 0.07);
}
.top-bar-left { display: flex; align-items: center; gap: 10px; }
.top-bar-right { display: flex; gap: 10px; flex-wrap: wrap; }

/* ===== 区域卡片 ===== */
.section-card {
  background: #fff;
  border-radius: 12px;
  padding: 20px;
  box-shadow: 0 1px 6px rgba(26, 86, 219, 0.07);
}
.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 16px;
}
.section-title {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 15px;
  font-weight: 700;
  color: #1e293b;
  .el-icon { color: #1a56db; font-size: 17px; }
}

/* ===== 知识点图表布局 ===== */
.kp-layout {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
  @media (max-width: 900px) {
    grid-template-columns: 1fr;
  }
}
.kp-chart {
  height: 360px;
  min-height: 200px;
}
.kp-table-wrap { overflow: hidden; }

/* ===== 高频错题 ===== */
.q-title {
  font-size: 13px;
  color: #374151;
  line-height: 1.5;
}
.error-rate {
  font-weight: 700;
  font-size: 13px;
  &.rate-danger { color: #ef4444; }
  &.rate-warning { color: #f59e0b; }
  &.rate-ok { color: #22c55e; }
}
.text-muted { color: #94a3b8; font-size: 12px; }

/* ===== 候选面板 ===== */
.candidate-panel {
  position: fixed;
  bottom: 0;
  left: 0;
  right: 0;
  z-index: 100;
  background: #fff;
  border-top: 2px solid #1a56db;
  box-shadow: 0 -4px 24px rgba(26, 86, 219, 0.12);
  padding: 12px 28px 16px;
  max-height: 240px;
  display: flex;
  flex-direction: column;
}
.candidate-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 10px;
}
.candidate-title {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 14px;
  font-weight: 700;
  color: #1e293b;
  .el-icon { color: #1a56db; }
  .badge { margin-left: 4px; }
}
.candidate-actions { display: flex; gap: 8px; }
.candidate-list {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
  overflow-y: auto;
  max-height: 140px;
}
.candidate-item {
  display: flex;
  align-items: center;
  gap: 6px;
  background: #f8faff;
  border: 1px solid #e0e7ff;
  border-radius: 8px;
  padding: 4px 10px;
  font-size: 12px;
  max-width: 280px;
}
.q-source-tag { flex-shrink: 0; }
.candidate-q-title {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: #374151;
}
.remove-btn {
  cursor: pointer;
  color: #94a3b8;
  flex-shrink: 0;
  font-size: 14px;
  &:hover { color: #ef4444; }
}

/* ===== 过渡动画 ===== */
.slide-up-enter-active, .slide-up-leave-active {
  transition: transform 0.25s ease, opacity 0.25s ease;
}
.slide-up-enter-from, .slide-up-leave-to {
  transform: translateY(100%);
  opacity: 0;
}

/* ===== 预览题目 ===== */
.gen-config {
  margin-bottom: 16px;
}
.preview-section {
  max-height: 380px;
  overflow-y: auto;
  border-top: 1px solid #f1f5f9;
  padding-top: 12px;
}
.preview-title {
  font-size: 13px;
  font-weight: 600;
  color: #64748b;
  margin-bottom: 10px;
}
.preview-q {
  background: #f8faff;
  border-radius: 8px;
  padding: 12px 14px;
  margin-bottom: 10px;
  border-left: 3px solid #1a56db;
}
.preview-q-header {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 6px;
}
.preview-q-num {
  font-size: 12px;
  font-weight: 600;
  color: #1a56db;
}
.preview-q-title {
  font-size: 13px;
  color: #1e293b;
  line-height: 1.6;
  margin-bottom: 6px;
}
.preview-options { margin-bottom: 6px; }
.preview-opt {
  font-size: 12px;
  color: #475569;
  padding: 2px 0;
  &.correct { color: #16a34a; font-weight: 600; }
}
.preview-answer {
  font-size: 12px;
  color: #1d4ed8;
  font-weight: 600;
  margin-top: 4px;
}
.preview-explanation {
  font-size: 12px;
  color: #64748b;
  margin-top: 4px;
  line-height: 1.5;
}
.ladder-level-header {
  margin: 12px 0 6px;
}

/* ===== 试卷预览 ===== */
.paper-preview-list {
  background: #f8faff;
  border-radius: 8px;
  padding: 12px;
  max-height: 200px;
  overflow-y: auto;
  margin-top: 8px;
}
.paper-preview-title {
  font-size: 12px;
  color: #64748b;
  margin-bottom: 8px;
  font-weight: 600;
}
.paper-preview-item {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 3px 0;
  font-size: 12px;
  border-bottom: 1px solid #e8edf5;
  &:last-child { border-bottom: none; }
}
.paper-item-num { color: #94a3b8; width: 24px; flex-shrink: 0; }
.paper-item-title {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: #374151;
}

/* ===== 加载 ===== */
.loading-mask {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 12px;
  padding: 80px 0;
  color: #64748b;
  font-size: 14px;
  .el-icon { color: #1a56db; }
}
</style>
