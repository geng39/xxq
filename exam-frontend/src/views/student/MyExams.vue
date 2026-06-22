<template>
  <div class="my-exams">
    <!-- 标签切换 -->
    <div class="tab-bar">
      <div class="tab-item" :class="{ active: activeTab === 'available' }" @click="activeTab = 'available'">
        <el-icon><Calendar /></el-icon> 可参加考试
      </div>
      <div class="tab-item" :class="{ active: activeTab === 'history' }" @click="activeTab = 'history'">
        <el-icon><Document /></el-icon> 历史成绩
      </div>
    </div>

    <!-- 可参加考试列表 -->
    <div v-show="activeTab === 'available'" v-loading="loading">
      <div v-if="availableExams.length === 0 && !loading" class="empty-card">
        <el-empty description="暂无可参加的考试" />
      </div>
      <div class="exam-grid" v-else>
        <div v-for="exam in availableExams" :key="exam.id" class="exam-card" :class="`status-${exam.status}`">
          <div class="card-badge" :class="`badge-${exam.status}`">{{ statusText[exam.status] }}</div>
          <div class="exam-title">{{ exam.title }}</div>
          <div class="exam-meta">
            <span><el-icon><Clock /></el-icon> {{ formatTime(exam.startTime) }}</span>
            <span><el-icon><Timer /></el-icon> {{ exam.duration }} 分钟</span>
          </div>
          <div class="exam-desc" v-if="exam.description">{{ exam.description }}</div>
          <div class="card-footer">
            <el-button
              type="primary"
              :disabled="exam.status !== 1"
              @click="enterExam(exam)"
              style="width:100%"
            >
              {{ exam.status === 0 ? '未开始' : exam.status === 2 ? '已结束' : '进入考试' }}
            </el-button>
          </div>
        </div>
      </div>
    </div>

    <!-- 历史成绩 -->
    <div v-show="activeTab === 'history'" v-loading="historyLoading">
      <div class="table-card">
        <el-table :data="historyList" border stripe>
          <el-table-column label="考试名称" min-width="180" show-overflow-tooltip>
            <template #default="{ row }">
              {{ row.exam?.title || `考试 #${row.examId}` }}
            </template>
          </el-table-column>
          <el-table-column label="开始时间" prop="startTime" width="160" />
          <el-table-column label="提交时间" width="160">
            <template #default="{ row }">{{ row.submitTime || '-' }}</template>
          </el-table-column>
          <el-table-column label="状态" width="100" align="center">
            <template #default="{ row }">
              <el-tag :type="recordStatus[row.status]?.type" size="small">{{ recordStatus[row.status]?.label }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="客观分" prop="objectiveScore" width="90" align="center" />
          <el-table-column label="主观分" prop="subjectiveScore" width="90" align="center" />
          <el-table-column label="总分" width="90" align="center">
            <template #default="{ row }">
              <strong :class="scoreClass(row.score)">{{ row.score ?? '-' }}</strong>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="100" fixed="right">
            <template #default="{ row }">
              <el-button size="small" link type="primary" @click="viewDetail(row)" v-if="row.status >= 2">查看答卷</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </div>

    <!-- 答卷详情对话框 -->
    <el-dialog v-model="detailDialog" title="答卷详情" width="800px" destroy-on-close>
      <div v-if="currentRecord" class="detail-content">
        <div class="detail-header">
          <div class="score-circle">
            <div class="score-num">{{ currentRecord.score ?? 0 }}</div>
            <div class="score-label">总分</div>
          </div>
          <div class="detail-stats">
            <div class="stat-item"><span>客观题得分</span><strong>{{ currentRecord.objectiveScore ?? 0 }}</strong></div>
            <div class="stat-item"><span>主观题得分</span><strong>{{ currentRecord.subjectiveScore ?? 0 }}</strong></div>
            <div class="stat-item"><span>切屏次数</span><strong :class="{ warn: currentRecord.cheatCount > 0 }">{{ currentRecord.cheatCount }}</strong></div>
          </div>
        </div>

        <el-divider>答题详情</el-divider>
        <div v-if="!currentRecord.answerDetails?.length" style="text-align:center;color:#94a3b8;padding:20px">暂无答题详情</div>
        <div v-for="(detail, idx) in currentRecord.answerDetails" :key="detail.id" class="answer-item"
          :class="resultClass(detail.isCorrect)">
          <div class="answer-header">
            <span class="q-num">{{ idx + 1 }}.</span>
            <el-tag size="small" :type="typeTagMap[detail.question?.type]?.type">{{ typeTagMap[detail.question?.type]?.label }}</el-tag>
            <el-tag
              v-if="mistakeQuestionIds.has(detail.questionId)"
              size="small"
              type="danger"
              effect="plain"
            >
              已加入错题本
            </el-tag>
            <span class="result-tag" v-if="detail.gradingStatus >= 1">
              <el-icon v-if="detail.isCorrect === 1" color="#10b981"><CircleCheck /></el-icon>
              <el-icon v-else-if="detail.isCorrect === 0" color="#ef4444"><CircleClose /></el-icon>
              <el-icon v-else-if="detail.isCorrect === 2" color="#f59e0b"><Warning /></el-icon>
              <span>{{ detail.score ?? 0 }} 分</span>
            </span>
            <span v-else class="pending-tag">待批改</span>
          </div>
          <div class="q-title">{{ detail.question?.title }}</div>
          <div class="my-answer">
            <span class="label">我的答案：</span>
            <span :class="{ correct: detail.isCorrect === 1, wrong: detail.isCorrect === 0 }">
              {{ detail.studentAnswer || '（未作答）' }}
            </span>
          </div>
          <div class="correct-answer" v-if="detail.question?.answer && detail.gradingStatus >= 1">
            <span class="label">正确答案：</span>
            <span class="answer-text">{{ detail.question.answer }}</span>
          </div>
          <div class="ai-comment" v-if="detail.aiComment">
            <span class="label">AI评语：</span>
            <span>{{ detail.aiComment }}</span>
          </div>
          <div class="mistake-action" v-if="detail.isCorrect === 0 && !mistakeQuestionIds.has(detail.questionId)">
            <el-button size="small" type="danger" plain @click="collectMistake(currentRecord.id)">
              加入错题本
            </el-button>
          </div>
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script lang="ts">
import { defineComponent, ref, onMounted, watch } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { Calendar, Document, Clock, Timer, CircleCheck, CircleClose, Warning } from '@element-plus/icons-vue'
import { aiApi } from '@/api/ai'
import { examApi } from '@/api/exam'

export default defineComponent({
  name: 'MyExams',
  components: { Calendar, Document, Clock, Timer, CircleCheck, CircleClose, Warning },
  setup() {
    const router = useRouter()
    const activeTab = ref<'available' | 'history'>('available')
    const loading = ref(false)
    const historyLoading = ref(false)
    const availableExams = ref<any[]>([])
    const historyList = ref<any[]>([])
    const detailDialog = ref(false)
    const currentRecord = ref<any>(null)
    const mistakeQuestionIds = ref<Set<number>>(new Set())

    const statusText: Record<number, string> = { 0: '未开始', 1: '进行中', 2: '已结束' }
    const recordStatus: Record<number, { label: string; type: any }> = {
      0: { label: '未开始', type: 'info' },
      1: { label: '答题中', type: 'primary' },
      2: { label: '待批改', type: 'warning' },
      3: { label: '已批改', type: 'success' }
    }
    const typeTagMap: Record<number, { label: string; type: any }> = {
      1: { label: '单选', type: 'primary' },
      2: { label: '多选', type: 'warning' },
      3: { label: '判断', type: 'success' },
      4: { label: '填空', type: 'info' },
      5: { label: '简答', type: 'danger' }
    }

    const formatTime = (t: string) => t ? t.replace('T', ' ').substring(0, 16) : ''

    const scoreClass = (score: number | null) => {
      if (score === null || score === undefined) return ''
      if (score >= 90) return 'score-excellent'
      if (score >= 60) return 'score-pass'
      return 'score-fail'
    }

    const resultClass = (isCorrect: number | null | undefined) => {
      if (isCorrect === 1) return 'answer-correct'
      if (isCorrect === 0) return 'answer-wrong'
      if (isCorrect === 2) return 'answer-partial'
      return ''
    }

    const loadAvailable = async () => {
      loading.value = true
      try {
        const res = await examApi.studentAvailable()
        availableExams.value = res.data || []
      } catch { ElMessage.error('加载失败') }
      finally { loading.value = false }
    }

    const loadHistory = async () => {
      historyLoading.value = true
      try {
        const res = await examApi.studentRecords()
        historyList.value = (res.data || []).filter((r: any) => r.status >= 2)
      } catch { ElMessage.error('加载历史失败') }
      finally { historyLoading.value = false }
    }

    const enterExam = (exam: any) => {
      router.push(`/exam/${exam.id}/answer`)
    }

    const viewDetail = async (record: any) => {
      try {
        const [recordRes, mistakeRes] = await Promise.all([
          examApi.getRecord(record.id),
          aiApi.listMistakes().catch(() => ({ data: [] as any[] }))
        ])
        currentRecord.value = recordRes.data
        mistakeQuestionIds.value = new Set((mistakeRes.data || []).map((item: any) => item.questionId))
        detailDialog.value = true
      } catch { ElMessage.error('加载详情失败') }
    }

    const collectMistake = async (recordId: number) => {
      try {
        await aiApi.collectMistakes(recordId)
        const mistakeRes = await aiApi.listMistakes().catch(() => ({ data: [] as any[] }))
        mistakeQuestionIds.value = new Set((mistakeRes.data || []).map((item: any) => item.questionId))
        ElMessage.success('已加入错题本')
      } catch {
        ElMessage.error('加入错题本失败')
      }
    }

    watch(activeTab, (tab) => {
      if (tab === 'history' && historyList.value.length === 0) {
        loadHistory()
      }
    })

    onMounted(loadAvailable)

    return {
      activeTab, loading, historyLoading,
      availableExams, historyList, detailDialog, currentRecord, mistakeQuestionIds,
      statusText, recordStatus, typeTagMap,
      formatTime, scoreClass, resultClass,
      enterExam, viewDetail, loadHistory, collectMistake
    }
  }
})
</script>

<style scoped lang="scss">
.my-exams {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.tab-bar {
  display: flex;
  gap: 4px;
  background: #fff;
  padding: 8px;
  border-radius: 12px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);

  .tab-item {
    display: flex;
    align-items: center;
    gap: 6px;
    padding: 8px 20px;
    border-radius: 8px;
    cursor: pointer;
    font-size: 14px;
    color: #64748b;
    transition: all 0.2s;

    &:hover { background: #f1f5f9; }
    &.active {
      background: #eff6ff;
      color: #1a56db;
      font-weight: 600;
    }
  }
}

.empty-card {
  background: #fff;
  border-radius: 12px;
  padding: 60px 20px;
  text-align: center;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);
}

.exam-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 16px;
}

.exam-card {
  background: #fff;
  border-radius: 12px;
  padding: 20px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);
  position: relative;
  overflow: hidden;
  transition: box-shadow 0.2s, transform 0.2s;

  &:hover { box-shadow: 0 4px 16px rgba(0,0,0,0.1); transform: translateY(-2px); }

  .card-badge {
    position: absolute;
    top: 12px;
    right: 12px;
    padding: 2px 10px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: 600;

    &.badge-0 { background: #f1f5f9; color: #64748b; }
    &.badge-1 { background: #dcfce7; color: #166534; }
    &.badge-2 { background: #fef3c7; color: #92400e; }
  }

  .exam-title {
    font-size: 16px;
    font-weight: 700;
    color: #1e293b;
    margin-bottom: 12px;
    padding-right: 60px;
  }

  .exam-meta {
    display: flex;
    gap: 12px;
    font-size: 12px;
    color: #64748b;
    margin-bottom: 8px;

    span { display: flex; align-items: center; gap: 4px; }
  }

  .exam-desc {
    font-size: 12px;
    color: #94a3b8;
    margin-bottom: 12px;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  .card-footer {
    padding-top: 12px;
    border-top: 1px solid #f1f5f9;
  }
}

.table-card {
  background: #fff;
  border-radius: 12px;
  padding: 20px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);
}

.score-excellent { color: #10b981; font-size: 16px; }
.score-pass { color: #1a56db; font-size: 16px; }
.score-fail { color: #ef4444; font-size: 16px; }

.detail-header {
  display: flex;
  gap: 24px;
  align-items: center;
  padding: 16px;
  background: #f8fafc;
  border-radius: 12px;
  margin-bottom: 8px;

  .score-circle {
    width: 80px;
    height: 80px;
    border-radius: 50%;
    background: linear-gradient(135deg, #1a56db, #0ea5e9);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    color: #fff;
    flex-shrink: 0;

    .score-num { font-size: 24px; font-weight: 800; line-height: 1; }
    .score-label { font-size: 11px; opacity: 0.8; }
  }

  .detail-stats {
    display: flex;
    gap: 24px;
    .stat-item {
      display: flex;
      flex-direction: column;
      gap: 4px;
      span { font-size: 12px; color: #64748b; }
      strong { font-size: 18px; color: #1e293b; }
      .warn { color: #ef4444; }
    }
  }
}

.answer-item {
  padding: 14px 16px;
  border-radius: 8px;
  border: 1px solid #e2e8f0;
  margin-bottom: 12px;

  &.answer-correct { border-color: #86efac; background: #f0fdf4; }
  &.answer-wrong { border-color: #fca5a5; background: #fff5f5; }
  &.answer-partial { border-color: #fcd34d; background: #fffbeb; }

  .answer-header {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 8px;
    .q-num { font-weight: 700; color: #1a56db; }
    .result-tag { display: flex; align-items: center; gap: 4px; margin-left: auto; font-size: 13px; color: #1e293b; }
    .pending-tag { margin-left: auto; font-size: 12px; color: #94a3b8; }
  }

  .q-title { font-size: 14px; color: #1e293b; margin-bottom: 8px; line-height: 1.6; }
  .my-answer, .correct-answer {
    font-size: 13px;
    margin-top: 4px;
    .label { color: #64748b; }
    .correct { color: #10b981; font-weight: 600; }
    .wrong { color: #ef4444; }
    .answer-text { color: #10b981; font-weight: 600; }
  }
  .ai-comment {
    margin-top: 8px;
    padding: 10px 12px;
    border-radius: 8px;
    background: #eff6ff;
    color: #1e3a8a;
    font-size: 13px;
    line-height: 1.6;
    .label { color: #475569; margin-right: 6px; }
  }
  .mistake-action { margin-top: 10px; }
}

@media (max-width: 768px) {
  .exam-grid {
    grid-template-columns: 1fr;
  }

  .table-card {
    padding: 10px 0;
    overflow-x: auto;
  }

  .detail-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 14px;

    .detail-stats {
      width: 100%;
      justify-content: space-around;
    }
  }
}
</style>
