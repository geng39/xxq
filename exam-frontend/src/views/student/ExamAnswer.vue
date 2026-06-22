<template>
  <div class="exam-answer-page">
    <!-- 顶部考试信息栏 -->
    <div class="exam-header" :class="{ 'time-warning': timeLeft <= 300 && timeLeft > 0 }">
      <div class="header-left">
        <div class="exam-name">{{ record?.exam?.title || '考试答题' }}</div>
        <div class="exam-info">{{ answeredCount }} / {{ totalQuestions }} 题已作答</div>
      </div>
      <div class="header-center">
        <div class="countdown" :class="{ warning: timeLeft <= 300 }">
          <el-icon><Timer /></el-icon>
          <span>{{ formatTime(timeLeft) }}</span>
        </div>
      </div>
      <div class="header-right">
        <el-button type="danger" size="large" @click="confirmSubmit" :loading="submitting">
          提交答卷
        </el-button>
      </div>
    </div>

    <!-- 切屏警告提示 -->
    <transition name="fade">
      <div class="cheat-warning" v-if="showCheatWarning">
        <el-icon><Warning /></el-icon>
        检测到切屏行为！已记录第 {{ cheatCount }} 次。多次切屏可能影响成绩。
      </div>
    </transition>

    <div class="content-area" v-if="record && !loadingRecord">
      <!-- 左侧：答题区 -->
      <div class="question-area">
        <div v-for="(detail, idx) in answerDetails" :key="detail.questionId" class="question-card"
          :id="`q-${idx}`">
          <div class="question-header">
            <div class="q-index-badge">{{ idx + 1 }}</div>
            <el-tag size="small" :type="typeTagMap[detail.question?.type]?.type">
              {{ typeTagMap[detail.question?.type]?.label }}
            </el-tag>
            <span class="q-score">（{{ getQuestionScore(detail) }} 分）</span>
          </div>
          <div class="q-title">{{ detail.question?.title }}</div>

          <!-- 单选题 -->
          <div v-if="detail.question?.type === 1" class="options-group">
            <div v-for="(opt, i) in parseOptions(detail.question?.options)" :key="i"
              class="option-item" :class="{ selected: answers[detail.questionId] === String.fromCharCode(65+i) }"
              @click="setAnswer(detail.questionId, String.fromCharCode(65+i))">
              <div class="option-label">{{ String.fromCharCode(65+i) }}</div>
              <div class="option-text">{{ opt }}</div>
            </div>
          </div>

          <!-- 多选题 -->
          <div v-else-if="detail.question?.type === 2" class="options-group">
            <div v-for="(opt, i) in parseOptions(detail.question?.options)" :key="i"
              class="option-item" :class="{ selected: isMultiSelected(detail.questionId, String.fromCharCode(65+i)) }"
              @click="toggleMulti(detail.questionId, String.fromCharCode(65+i))">
              <div class="option-label multi">{{ String.fromCharCode(65+i) }}</div>
              <div class="option-text">{{ opt }}</div>
            </div>
          </div>

          <!-- 判断题 -->
          <div v-else-if="detail.question?.type === 3" class="options-group">
            <div class="option-item" :class="{ selected: answers[detail.questionId] === '正确' }"
              @click="setAnswer(detail.questionId, '正确')">
              <div class="option-label">✓</div>
              <div class="option-text">正确</div>
            </div>
            <div class="option-item" :class="{ selected: answers[detail.questionId] === '错误' }"
              @click="setAnswer(detail.questionId, '错误')">
              <div class="option-label">✗</div>
              <div class="option-text">错误</div>
            </div>
          </div>

          <!-- 填空题 / 简答题 -->
          <div v-else class="text-answer">
            <el-input
              v-model="answers[detail.questionId]"
              :type="detail.question?.type === 5 ? 'textarea' : 'text'"
              :rows="detail.question?.type === 5 ? 5 : 1"
              :placeholder="detail.question?.type === 5 ? '请输入答案...' : '请填写答案'"
              @change="autoSave"
            />
          </div>
        </div>
      </div>

      <!-- 右侧：答题卡 -->
      <div class="answer-card">
        <div class="card-title">答题卡</div>
        <div class="card-stats">
          <span class="stat answered">{{ answeredCount }} 已答</span>
          <span class="stat unanswered">{{ totalQuestions - answeredCount }} 未答</span>
        </div>
        <div class="card-grid">
          <div v-for="(detail, idx) in answerDetails" :key="detail.questionId"
            class="card-item"
            :class="{ answered: !!answers[detail.questionId] }"
            @click="scrollToQuestion(idx)">
            {{ idx + 1 }}
          </div>
        </div>
        <div class="card-legend">
          <span class="legend-item"><span class="dot answered"></span>已答</span>
          <span class="legend-item"><span class="dot"></span>未答</span>
        </div>
        <el-button type="danger" style="width:100%;margin-top:16px" @click="confirmSubmit" :loading="submitting">
          提交答卷
        </el-button>
      </div>
    </div>

    <!-- 加载状态 -->
    <div v-else-if="loadingRecord" class="loading-state">
      <el-icon class="is-loading" size="48"><Loading /></el-icon>
      <div>正在加载考试...</div>
    </div>

    <!-- 提交成功 -->
    <div v-if="submitted" class="submit-result">
      <div class="result-card">
        <div class="result-icon">✓</div>
        <h2>答卷已提交</h2>
        <div class="result-score" v-if="submitResult">
          <div class="score-val">{{ submitResult.score ?? 0 }}</div>
          <div class="score-unit">分</div>
        </div>
        <div class="result-detail" v-if="submitResult">
          客观题：{{ submitResult.objectiveScore ?? 0 }} 分 |
          主观题：待批改
        </div>
        <el-button type="primary" style="margin-top:24px" @click="goBack">返回考试列表</el-button>
      </div>
    </div>
  </div>
</template>

<script lang="ts">
import { defineComponent, ref, reactive, computed, onMounted, onUnmounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Timer, Warning, Loading } from '@element-plus/icons-vue'
import { examApi } from '@/api/exam'

export default defineComponent({
  name: 'ExamAnswer',
  components: { Timer, Warning, Loading },
  setup() {
    const route = useRoute()
    const router = useRouter()

    const examId = Number(route.params.id)
    const loadingRecord = ref(true)
    const submitting = ref(false)
    const submitted = ref(false)
    const submitResult = ref<any>(null)

    const record = ref<any>(null)
    const answerDetails = ref<any[]>([])
    const answers = reactive<Record<number, string>>({})
    const cheatCount = ref(0)
    const showCheatWarning = ref(false)

    // 计时器
    const timeLeft = ref(0)
    let timer: ReturnType<typeof setInterval> | null = null
    let autoSaveTimer: ReturnType<typeof setInterval> | null = null

    const typeTagMap: Record<number, { label: string; type: any }> = {
      1: { label: '单选', type: 'primary' },
      2: { label: '多选', type: 'warning' },
      3: { label: '判断', type: 'success' },
      4: { label: '填空', type: 'info' },
      5: { label: '简答', type: 'danger' }
    }

    const totalQuestions = computed(() => answerDetails.value.length)
    const answeredCount = computed(() =>
      Object.values(answers).filter(v => v && v.trim()).length
    )

    const formatTime = (secs: number) => {
      if (secs <= 0) return '00:00:00'
      const h = Math.floor(secs / 3600)
      const m = Math.floor((secs % 3600) / 60)
      const s = secs % 60
      return `${String(h).padStart(2,'0')}:${String(m).padStart(2,'0')}:${String(s).padStart(2,'0')}`
    }

    const parseOptions = (optJson: string | undefined) => {
      if (!optJson) return []
      try {
        const opts = JSON.parse(optJson)
        return Array.isArray(opts) ? opts.map((o: any) => o.value || o.content || o) : []
      } catch { return [] }
    }

    const getQuestionScore = (detail: any) => detail.question?.score || 5

    const setAnswer = (questionId: number, val: string) => {
      answers[questionId] = val
      debouncedAutoSave()
    }

    const isMultiSelected = (questionId: number, letter: string) => {
      const cur = answers[questionId] || ''
      return cur.split(',').filter(Boolean).includes(letter)
    }

    const toggleMulti = (questionId: number, letter: string) => {
      const cur = (answers[questionId] || '').split(',').filter(Boolean)
      const idx = cur.indexOf(letter)
      if (idx === -1) cur.push(letter)
      else cur.splice(idx, 1)
      cur.sort()
      answers[questionId] = cur.join(',')
      debouncedAutoSave()
    }

    let saveDebounce: ReturnType<typeof setTimeout> | null = null
    const debouncedAutoSave = () => {
      if (saveDebounce) clearTimeout(saveDebounce)
      saveDebounce = setTimeout(autoSave, 2000)
    }

    const autoSave = async () => {
      if (!record.value) return
      try {
        await examApi.saveAnswers({ recordId: record.value.id, answers: { ...answers } })
      } catch {}
    }

    const scrollToQuestion = (idx: number) => {
      const el = document.getElementById(`q-${idx}`)
      if (el) el.scrollIntoView({ behavior: 'smooth', block: 'start' })
    }

    const confirmSubmit = async () => {
      const unanswered = totalQuestions.value - answeredCount.value
      const msg = unanswered > 0
        ? `您还有 ${unanswered} 道题未作答，确认提交？`
        : '确认提交答卷？'
      try {
        await ElMessageBox.confirm(msg, '提交确认', { type: 'warning', confirmButtonText: '确认提交' })
        await submitExam()
      } catch {}
    }

    const submitExam = async () => {
      submitting.value = true
      stopTimer()
      try {
        const res = await examApi.submit(record.value.id, { recordId: record.value.id, answers: { ...answers } })
        submitResult.value = res.data
        submitted.value = true
      } catch {
        ElMessage.error('提交失败，请重试')
      } finally {
        submitting.value = false
      }
    }

    const goBack = () => router.push('/my-exams')

    const startTimer = () => {
      timer = setInterval(() => {
        if (timeLeft.value > 0) {
          timeLeft.value--
          if (timeLeft.value === 300) {
            ElMessage.warning('还剩5分钟，请抓紧时间！')
          }
          if (timeLeft.value === 0) {
            ElMessage.warning('考试时间已到，自动提交！')
            submitExam()
          }
        }
      }, 1000)
    }

    const stopTimer = () => {
      if (timer) { clearInterval(timer); timer = null }
      if (autoSaveTimer) { clearInterval(autoSaveTimer); autoSaveTimer = null }
    }

    // 防切屏
    const handleVisibilityChange = () => {
      if (document.visibilityState === 'hidden' && record.value && !submitted.value) {
        cheatCount.value++
        showCheatWarning.value = true
        examApi.reportCheat(record.value.id).catch(() => {})
        setTimeout(() => { showCheatWarning.value = false }, 4000)
      }
    }

    const initExam = async () => {
      loadingRecord.value = true
      try {
        const res = await examApi.startExam(examId)
        record.value = res.data
        // 从 record 获取答题详情
        const detailRes = await examApi.getRecord(res.data.id)
        const detail = detailRes.data
        record.value = detail
        answerDetails.value = detail.answerDetails || []

        // 已有答案填充
        for (const d of answerDetails.value) {
          if (d.studentAnswer) {
            answers[d.questionId] = d.studentAnswer
          }
        }

        // 计算剩余时间
        const exam = detail.exam
        if (exam) {
          const endTime = new Date(exam.endTime).getTime()
          const durationMs = exam.duration * 60 * 1000
          const startedAt = new Date(detail.startTime).getTime()
          const elapsed = Date.now() - startedAt
          const byDuration = Math.floor((durationMs - elapsed) / 1000)
          const byEndTime = Math.floor((endTime - Date.now()) / 1000)
          timeLeft.value = Math.max(0, Math.min(byDuration, byEndTime))
        }

        startTimer()
        // 每30秒自动保存
        autoSaveTimer = setInterval(autoSave, 30000)
      } catch (e: any) {
        const msg = e?.response?.data?.message || '进入考试失败'
        ElMessage.error(msg)
        router.push('/my-exams')
      } finally {
        loadingRecord.value = false
      }
    }

    onMounted(() => {
      initExam()
      document.addEventListener('visibilitychange', handleVisibilityChange)
    })

    onUnmounted(() => {
      stopTimer()
      document.removeEventListener('visibilitychange', handleVisibilityChange)
    })

    return {
      loadingRecord, submitting, submitted, submitResult,
      record, answerDetails, answers, cheatCount, showCheatWarning,
      timeLeft, typeTagMap, totalQuestions, answeredCount,
      formatTime, parseOptions, getQuestionScore,
      setAnswer, isMultiSelected, toggleMulti, autoSave,
      scrollToQuestion, confirmSubmit, goBack
    }
  }
})
</script>

<style scoped lang="scss">
.exam-answer-page {
  min-height: 100vh;
  background: #f0f4ff;
  position: relative;
}

.exam-header {
  position: sticky;
  top: 0;
  z-index: 100;
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: #1e293b;
  color: #fff;
  padding: 12px 32px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.2);
  transition: background 0.3s;

  &.time-warning { background: #7c2d12; }

  .header-left {
    .exam-name { font-size: 16px; font-weight: 700; }
    .exam-info { font-size: 12px; opacity: 0.7; margin-top: 2px; }
  }

  .header-center {
    .countdown {
      display: flex;
      align-items: center;
      gap: 8px;
      font-size: 24px;
      font-weight: 800;
      font-variant-numeric: tabular-nums;
      &.warning { color: #fca5a5; }
    }
  }
}

.cheat-warning {
  display: flex;
  align-items: center;
  gap: 8px;
  background: #fef2f2;
  border-left: 4px solid #ef4444;
  padding: 12px 32px;
  color: #991b1b;
  font-weight: 600;
}

.content-area {
  display: flex;
  gap: 20px;
  padding: 24px 32px;
  max-width: 1200px;
  margin: 0 auto;
}

.question-area {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.question-card {
  background: #fff;
  border-radius: 12px;
  padding: 20px 24px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);

  .question-header {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 12px;
    .q-index-badge {
      width: 28px;
      height: 28px;
      border-radius: 50%;
      background: #1a56db;
      color: #fff;
      font-weight: 700;
      font-size: 13px;
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .q-score { color: #94a3b8; font-size: 12px; }
  }

  .q-title {
    font-size: 15px;
    color: #1e293b;
    line-height: 1.7;
    margin-bottom: 16px;
  }
}

.options-group {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.option-item {
  display: flex;
  align-items: flex-start;
  gap: 10px;
  padding: 10px 14px;
  border: 1.5px solid #e2e8f0;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.15s;

  &:hover { border-color: #93c5fd; background: #eff6ff; }
  &.selected { border-color: #1a56db; background: #eff6ff; }

  .option-label {
    width: 26px;
    height: 26px;
    border-radius: 50%;
    background: #e2e8f0;
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: 700;
    font-size: 12px;
    color: #475569;
    flex-shrink: 0;

    &.multi { border-radius: 4px; }
  }

  &.selected .option-label {
    background: #1a56db;
    color: #fff;
  }

  .option-text { font-size: 14px; color: #334155; line-height: 1.5; padding-top: 2px; }
}

.text-answer {
  margin-top: 8px;
}

.answer-card {
  width: 200px;
  flex-shrink: 0;
  position: sticky;
  top: 80px;
  height: fit-content;
  background: #fff;
  border-radius: 12px;
  padding: 16px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);

  .card-title {
    font-weight: 700;
    color: #1e293b;
    font-size: 14px;
    margin-bottom: 8px;
  }

  .card-stats {
    display: flex;
    gap: 8px;
    margin-bottom: 12px;
    .stat {
      font-size: 11px;
      padding: 2px 8px;
      border-radius: 10px;
      &.answered { background: #dcfce7; color: #166534; }
      &.unanswered { background: #f1f5f9; color: #64748b; }
    }
  }

  .card-grid {
    display: grid;
    grid-template-columns: repeat(5, 1fr);
    gap: 4px;
    margin-bottom: 12px;
  }

  .card-item {
    width: 28px;
    height: 28px;
    border-radius: 6px;
    background: #f1f5f9;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 11px;
    cursor: pointer;
    transition: all 0.15s;
    color: #64748b;

    &:hover { background: #dbeafe; color: #1a56db; }
    &.answered { background: #1a56db; color: #fff; }
  }

  .card-legend {
    display: flex;
    gap: 10px;
    .legend-item {
      display: flex;
      align-items: center;
      gap: 4px;
      font-size: 11px;
      color: #64748b;
    }
    .dot {
      width: 10px; height: 10px; border-radius: 2px;
      background: #f1f5f9;
      &.answered { background: #1a56db; }
    }
  }
}

.loading-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 16px;
  height: calc(100vh - 80px);
  color: #64748b;
  font-size: 16px;
}

.submit-result {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.6);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 200;

  .result-card {
    background: #fff;
    border-radius: 20px;
    padding: 48px 64px;
    text-align: center;
    box-shadow: 0 20px 60px rgba(0,0,0,0.3);

    .result-icon {
      width: 72px;
      height: 72px;
      border-radius: 50%;
      background: linear-gradient(135deg, #10b981, #059669);
      color: #fff;
      font-size: 36px;
      font-weight: 800;
      display: flex;
      align-items: center;
      justify-content: center;
      margin: 0 auto 16px;
    }

    h2 { font-size: 24px; color: #1e293b; margin-bottom: 16px; }

    .result-score {
      display: flex;
      align-items: baseline;
      justify-content: center;
      gap: 4px;
      margin-bottom: 8px;
      .score-val { font-size: 56px; font-weight: 800; color: #1a56db; line-height: 1; }
      .score-unit { font-size: 20px; color: #64748b; }
    }

    .result-detail { color: #64748b; font-size: 14px; }
  }
}

.fade-enter-active, .fade-leave-active { transition: opacity 0.3s; }
.fade-enter-from, .fade-leave-to { opacity: 0; }

@media (max-width: 768px) {
  .exam-header {
    padding: 10px 16px;
    gap: 8px;

    .header-left {
      .exam-name { font-size: 13px; }
      .exam-info { font-size: 11px; }
    }

    .header-center .countdown { font-size: 18px; gap: 4px; }

    .header-right .el-button { --el-button-size: 32px; font-size: 13px; }
  }

  .cheat-warning { padding: 10px 16px; font-size: 13px; }

  .content-area {
    flex-direction: column;
    padding: 12px 14px;
    gap: 14px;
  }

  /* 答题卡在手机上变成顶部横向条 */
  .answer-card {
    width: 100%;
    position: static;
    order: -1; /* 放到题目区域上方 */

    .card-grid {
      grid-template-columns: repeat(auto-fill, minmax(32px, 1fr));
    }
  }

  .question-card {
    padding: 14px 16px;
  }

  /* 提交结果卡片缩小 */
  .submit-result .result-card {
    padding: 32px 24px;

    .result-icon { width: 56px; height: 56px; font-size: 28px; }
    h2 { font-size: 20px; }
    .result-score .score-val { font-size: 42px; }
  }
}
</style>
