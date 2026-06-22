<template>
  <div class="exam-management">
    <!-- 工具栏 -->
    <div class="toolbar">
      <div class="toolbar-left">
        <span class="total-tip">共 {{ total }} 场考试</span>
      </div>
      <div class="toolbar-right">
        <el-button type="primary" @click="openCreate"><el-icon><Plus /></el-icon>发布考试</el-button>
      </div>
    </div>

    <!-- 考试卡片列表 -->
    <div v-loading="loading">
      <div v-if="exams.length === 0 && !loading" class="empty-state">
        <el-empty description="暂无考试，点击「发布考试」开始" />
      </div>
      <div class="exam-grid" v-else>
        <div v-for="exam in exams" :key="exam.id" class="exam-card" :class="`status-${exam.status}`">
          <div class="card-header">
            <div class="exam-title">{{ exam.title }}</div>
            <el-tag :type="statusMap[exam.status]?.type" size="small">{{ statusMap[exam.status]?.label }}</el-tag>
          </div>
          <div class="card-body">
            <div class="info-row"><el-icon><Clock /></el-icon>{{ formatTime(exam.startTime) }} ~ {{ formatTime(exam.endTime) }}</div>
          <div class="info-row"><el-icon><Timer /></el-icon>考试时长 {{ exam.duration }} 分钟</div>
          <div class="info-row" v-if="exam.description"><el-icon><Document /></el-icon>{{ exam.description }}</div>
          </div>
          <div class="card-footer">
            <el-button size="small" @click="viewMonitor(exam)"><el-icon><DataAnalysis /></el-icon>监控</el-button>
            <el-button size="small" @click="viewRecords(exam)"><el-icon><List /></el-icon>成绩单</el-button>
            <el-button size="small" v-if="exam.status === 0" @click="openEdit(exam)">编辑</el-button>
            <el-button size="small" type="success" v-if="exam.status === 0" @click="changeStatus(exam, 1)">开始考试</el-button>
            <el-button size="small" type="warning" v-if="exam.status === 1" @click="changeStatus(exam, 2)">强制结束</el-button>
            <el-button size="small" link type="danger" @click="deleteExam(exam)">删除</el-button>
          </div>
        </div>
      </div>
    </div>

    <!-- 创建/编辑考试对话框 -->
    <el-dialog v-model="createDialog" :title="editingId ? '编辑考试' : '发布考试'" width="620px" destroy-on-close>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="考试名称" prop="title">
          <el-input v-model="form.title" placeholder="请输入考试名称" />
        </el-form-item>
        <el-form-item label="选择试卷" prop="paperId">
          <el-select v-model="form.paperId" placeholder="请选择试卷" style="width:100%" filterable>
            <el-option v-for="p in papers" :key="p.id" :label="p.title" :value="p.id">
              <span>{{ p.title }}</span>
              <span style="color:#94a3b8;font-size:12px;margin-left:8px">{{ p.subject }} · {{ p.totalScore }}分</span>
            </el-option>
          </el-select>
        </el-form-item>
        <el-row :gutter="16">
          <el-col :span="12">
            <el-form-item label="开始时间" prop="startTime">
              <el-date-picker v-model="form.startTime" type="datetime" placeholder="选择开始时间"
                value-format="YYYY-MM-DDTHH:mm:ss" style="width:100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="结束时间" prop="endTime">
              <el-date-picker v-model="form.endTime" type="datetime" placeholder="选择结束时间"
                value-format="YYYY-MM-DDTHH:mm:ss" style="width:100%" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="考试范围" prop="scopeType">
          <el-radio-group v-model="form.scopeType">
            <el-radio label="class">按班级</el-radio>
            <el-radio label="import">按名单导入</el-radio>
          </el-radio-group>
        </el-form-item>

        <el-form-item label="选择班级" prop="classId" v-if="form.scopeType === 'class'">
          <el-select v-model="form.classId" placeholder="请选择班级" style="width:100%" filterable>
            <el-option
              v-for="c in classList"
              :key="c.id"
              :label="`${c.className}（${c.studentCount} 人）`"
              :value="c.id"
            />
          </el-select>
        </el-form-item>

        <el-form-item label="导入学生" v-if="form.scopeType === 'import'">
          <el-select v-model="form.studentIds" multiple filterable collapse-tags collapse-tags-tooltip style="width:100%" placeholder="选择参加考试的学生">
            <el-option v-for="stu in studentOptions" :key="stu.id" :label="`${stu.realName || stu.username}(${stu.username})`" :value="stu.id" />
          </el-select>
        </el-form-item>

        <el-form-item label="考试时长" prop="duration">
          <el-input-number v-model="form.duration" :min="10" :max="300" />
          <span style="margin-left:8px;color:#64748b">分钟</span>
        </el-form-item>
        <el-form-item label="防作弊">
          <el-switch v-model="form.antiCheat" :active-value="1" :inactive-value="0" />
          <span style="margin-left:8px;color:#64748b;font-size:12px">开启后监测切屏行为</span>
        </el-form-item>
        <el-form-item label="题目乱序">
          <el-switch v-model="form.shuffleQuestion" :active-value="1" :inactive-value="0" />
        </el-form-item>
        <el-form-item label="选项乱序">
          <el-switch v-model="form.shuffleOption" :active-value="1" :inactive-value="0" />
        </el-form-item>
        <el-form-item label="描述">
          <el-input v-model="form.description" type="textarea" :rows="2" placeholder="可选" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="createDialog = false">取消</el-button>
        <el-button type="primary" :loading="submitting" @click="submitCreate">{{ editingId ? '保存' : '发布' }}</el-button>
      </template>
    </el-dialog>

    <!-- 监控对话框 -->
    <el-dialog v-model="monitorDialog" :title="`考试监控 - ${currentExam?.title}`" width="500px">
      <div v-if="monitorData" class="monitor-grid">
        <div class="monitor-card blue">
          <div class="monitor-num">{{ monitorData.total }}</div>
          <div class="monitor-label">应考人数</div>
        </div>
        <div class="monitor-card green">
          <div class="monitor-num">{{ monitorData.online }}</div>
          <div class="monitor-label">在线人数</div>
        </div>
        <div class="monitor-card orange">
          <div class="monitor-num">{{ monitorData.submitted }}</div>
          <div class="monitor-label">已提交</div>
        </div>
        <div class="monitor-card gray">
          <div class="monitor-num">{{ monitorData.total - monitorData.started }}</div>
          <div class="monitor-label">未开始</div>
        </div>
      </div>
      <template #footer>
        <el-button @click="monitorDialog = false">关闭</el-button>
        <el-button type="primary" @click="refreshMonitor" :loading="monitorLoading">刷新</el-button>
      </template>
    </el-dialog>

    <!-- 成绩单对话框 -->
    <el-dialog v-model="recordsDialog" :title="`成绩单 - ${currentExam?.title}`" width="780px">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:12px;gap:12px;flex-wrap:wrap">
        <el-switch
          v-model="showOnlyPending"
          active-text="只看待批改"
          inactive-text="显示全部"
        />
        <el-button
          type="primary"
          :disabled="pendingRecords.length === 0"
          :loading="batchGrading"
          @click="gradePendingRecords"
        >
          批量 AI 批改 ({{ pendingRecords.length }})
        </el-button>
      </div>
      <el-table :data="displayRecords" border stripe>
        <el-table-column label="#" type="index" width="50" />
        <el-table-column label="学生ID" prop="studentId" width="90" />
        <el-table-column label="开始时间" prop="startTime" width="155" />
        <el-table-column label="提交时间" prop="submitTime" width="155" />
        <el-table-column label="状态" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="recordStatusMap[row.status]?.type" size="small">
              {{ recordStatusMap[row.status]?.label }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="客观分" prop="objectiveScore" width="80" align="center" />
        <el-table-column label="主观分" prop="subjectiveScore" width="80" align="center" />
        <el-table-column label="总分" prop="score" width="80" align="center">
          <template #default="{ row }">
            <strong style="color:#1a56db">{{ row.score ?? '-' }}</strong>
          </template>
        </el-table-column>
        <el-table-column label="切屏次数" prop="cheatCount" width="90" align="center">
          <template #default="{ row }">
            <el-tag type="danger" size="small" v-if="row.cheatCount > 0">{{ row.cheatCount }}</el-tag>
            <span v-else style="color:#94a3b8">0</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" align="center" fixed="right">
          <template #default="{ row }">
            <el-button size="small" @click="viewRecordDetail(row)">查看试卷</el-button>
            <el-button
              v-if="row.status === 2"
              size="small"
              type="primary"
              :loading="gradingRecordId === row.id"
              @click="gradeRecord(row)"
            >
              AI批改
            </el-button>
            <span v-else style="color:#94a3b8">已完成</span>
          </template>
        </el-table-column>
      </el-table>
    </el-dialog>

    <!-- 阅卷对话框 -->
    <el-dialog v-model="reviewDialog" :title="`阅卷详情 - ${currentRecord?.studentId || ''}`" width="980px" destroy-on-close>
      <div v-loading="reviewLoading" v-if="currentRecord" class="review-panel">
        <div class="review-summary">
          <div class="summary-item"><span>学生ID</span><strong>{{ currentRecord.studentId }}</strong></div>
          <div class="summary-item"><span>开始时间</span><strong>{{ formatTime(currentRecord.startTime) }}</strong></div>
          <div class="summary-item"><span>提交时间</span><strong>{{ formatTime(currentRecord.submitTime) }}</strong></div>
          <div class="summary-item"><span>总分</span><strong>{{ currentRecord.score ?? 0 }}</strong></div>
        </div>
        <div v-for="(detail, idx) in currentRecord.answerDetails || []" :key="detail.id" class="review-question">
          <div class="review-head">
            <div class="review-title">
              <span class="review-index">第 {{ idx + 1 }} 题</span>
              <el-tag size="small">{{ typeLabel(detail.question?.type) }}</el-tag>
              <span class="review-score">满分 {{ detail.question?.score ?? 0 }} 分</span>
            </div>
            <el-tag :type="gradingTagType(detail.gradingStatus)" size="small">{{ gradingLabel(detail.gradingStatus) }}</el-tag>
          </div>
          <div class="review-q-title">{{ detail.question?.title }}</div>
          <div class="review-block" v-if="detail.question?.options && (detail.question?.type === 1 || detail.question?.type === 2 || detail.question?.type === 3)">
            <div class="review-block-label">选项</div>
            <div class="review-options">
              <div v-for="(opt, optIdx) in parseOptions(detail.question?.options)" :key="optIdx">{{ opt }}</div>
            </div>
          </div>
          <div class="review-block">
            <div class="review-block-label">学生答案</div>
            <div class="review-answer">{{ detail.studentAnswer || '（未作答）' }}</div>
          </div>
          <div class="review-grid">
            <div class="review-block">
              <div class="review-block-label">参考答案</div>
              <div class="review-answer">{{ detail.question?.answer || '—' }}</div>
            </div>
            <div class="review-block">
              <div class="review-block-label">AI评语</div>
              <div class="review-answer">{{ detail.aiComment || '—' }}</div>
            </div>
          </div>
          <div class="review-grid" v-if="detail.question?.type === 5">
            <div class="review-block">
              <div class="review-block-label">教师评分</div>
              <el-input-number v-model="detail.score" :min="0" :max="Number(detail.question?.score || 0)" :precision="1" />
            </div>
            <div class="review-block">
              <div class="review-block-label">教师评语</div>
              <el-input v-model="detail.teacherComment" type="textarea" :rows="3" placeholder="可填写二次批改意见" />
            </div>
          </div>
          <div class="review-actions" v-if="detail.question?.type === 5">
            <el-button size="small" @click="gradeSingleDetail(detail)" :loading="gradingDetailId === detail.id">AI重批</el-button>
            <el-button size="small" type="primary" @click="saveManualGrade(detail)" :loading="savingDetailId === detail.id">保存教师批改</el-button>
          </div>
          <div class="review-teacher" v-else-if="detail.teacherComment">
            <span class="review-block-label">教师评语</span>
            <div class="review-answer">{{ detail.teacherComment }}</div>
          </div>
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script lang="ts">
import { defineComponent, ref, reactive, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Clock, Timer, Document, DataAnalysis, List } from '@element-plus/icons-vue'
import { aiApi } from '@/api/ai'
import { examApi } from '@/api/exam'
import { paperApi } from '@/api/paper'
import { userApi } from '@/api/user'
import { classApi, type EduClass } from '@/api/classApi'

export default defineComponent({
  name: 'ExamManagement',
  components: { Plus, Clock, Timer, Document, DataAnalysis, List },
  setup() {
    const loading = ref(false)
    const submitting = ref(false)
    const monitorLoading = ref(false)
    const exams = ref<any[]>([])
    const total = ref(0)
    const papers = ref<any[]>([])
    const studentOptions = ref<any[]>([])
    const classList = ref<EduClass[]>([])

    const createDialog = ref(false)
    const editingId = ref<number | null>(null)
    const monitorDialog = ref(false)
    const recordsDialog = ref(false)
    const reviewDialog = ref(false)
    const currentExam = ref<any>(null)
    const currentRecord = ref<any>(null)
    const monitorData = ref<any>(null)
    const recordsList = ref<any[]>([])
    const gradingRecordId = ref<number | null>(null)
    const gradingDetailId = ref<number | null>(null)
    const savingDetailId = ref<number | null>(null)
    const batchGrading = ref(false)
    const showOnlyPending = ref(false)
    const reviewLoading = ref(false)

    const formRef = ref()
    const form = reactive({
      title: '',
      paperId: undefined as number | undefined,
      scopeType: 'class' as 'class' | 'import',
      classId: undefined as number | undefined,
      studentIds: [] as number[],
      startTime: '',
      endTime: '',
      duration: 90,
      antiCheat: 1,
      shuffleQuestion: 0,
      shuffleOption: 0,
      description: ''
    })
    const rules = {
      title: [{ required: true, message: '请输入考试名称', trigger: 'blur' }],
      paperId: [{ required: true, message: '请选择试卷', trigger: 'change' }],
      startTime: [{ required: true, message: '请选择开始时间', trigger: 'change' }],
      endTime: [{ required: true, message: '请选择结束时间', trigger: 'change' }],
      duration: [{ required: true, message: '请输入时长', trigger: 'blur' }],
      scopeType: [{ required: true, message: '请选择考试范围', trigger: 'change' }]
    }

    const statusMap: Record<number, { label: string; type: any }> = {
      0: { label: '未开始', type: 'info' },
      1: { label: '进行中', type: 'success' },
      2: { label: '已结束', type: 'warning' }
    }
    const recordStatusMap: Record<number, { label: string; type: any }> = {
      0: { label: '未开始', type: 'info' },
      1: { label: '答题中', type: 'primary' },
      2: { label: '已提交', type: 'success' },
      3: { label: '已批改', type: 'warning' }
    }

    const formatTime = (t: string) => t ? t.replace('T', ' ').substring(0, 16) : '-'
    const parseOptions = (options?: string) => {
      if (!options) return []
      try {
        const parsed = JSON.parse(options)
        if (Array.isArray(parsed)) {
          return parsed.map((item: any, index: number) => `${item.key || String.fromCharCode(65 + index)}. ${item.value || item}`)
        }
      } catch {}
      return options.split('\n').filter(Boolean)
    }
    const typeLabel = (type?: number) => ({ 1: '单选题', 2: '多选题', 3: '判断题', 4: '填空题', 5: '简答题' }[type || 0] || '未知题型')
    const gradingLabel = (status?: number) => ({ 0: '未批改', 1: 'AI已批改', 2: '教师已批改' }[status || 0] || '未批改')
    const gradingTagType = (status?: number): any => ({ 0: 'info', 1: 'warning', 2: 'success' }[status || 0] || 'info')
    const pendingRecords = computed(() => recordsList.value.filter(r => r.status === 2))
    const displayRecords = computed(() => showOnlyPending.value ? pendingRecords.value : recordsList.value)

    const loadData = async () => {
      loading.value = true
      try {
        const res = await examApi.teacherList()
        exams.value = res.data || []
        total.value = exams.value.length
      } catch { ElMessage.error('加载失败') }
      finally { loading.value = false }
    }

    const loadPapers = async () => {
      try {
        const res = await paperApi.page({ page: 1, size: 100, status: 1 })
        papers.value = res.data?.records || []
      } catch {}
    }

    const resetForm = () => {
      Object.assign(form, {
        title: '', paperId: undefined, scopeType: 'class', classId: undefined, studentIds: [],
        startTime: '', endTime: '', duration: 90, antiCheat: 1, shuffleQuestion: 0, shuffleOption: 0, description: ''
      })
    }

    const openCreate = () => {
      editingId.value = null
      resetForm()
      createDialog.value = true
    }

    const openEdit = async (exam: any) => {
      submitting.value = false
      editingId.value = exam.id
      resetForm()
      try {
        const res = await examApi.detail(exam.id)
        const detail = res.data
        Object.assign(form, {
          title: detail.title || '',
          paperId: detail.paperId,
          scopeType: detail.scopeType || 'class',
          classId: detail.classId,
          studentIds: detail.studentIds || [],
          startTime: detail.startTime,
          endTime: detail.endTime,
          duration: detail.duration || 90,
          antiCheat: detail.antiCheat ?? 1,
          shuffleQuestion: detail.shuffleQuestion ?? 0,
          shuffleOption: detail.shuffleOption ?? 0,
          description: detail.description || ''
        })
        createDialog.value = true
      } catch (e: any) {
        editingId.value = null
        ElMessage.error(e?.response?.data?.message || '加载考试详情失败')
      }
    }

    const submitCreate = async () => {
      try { await formRef.value.validate() } catch { return }

      if (form.scopeType === 'class' && !form.classId) {
        ElMessage.warning('按班级发布时请填写班级ID')
        return
      }
      if (form.scopeType === 'import' && (!form.studentIds || form.studentIds.length === 0)) {
        ElMessage.warning('按名单导入时请至少选择一名学生')
        return
      }

      submitting.value = true
      try {
        if (editingId.value) {
          await examApi.update(editingId.value, { ...form } as any)
          ElMessage.success('考试更新成功')
        } else {
          await examApi.create({ ...form } as any)
          ElMessage.success('考试发布成功')
        }
        createDialog.value = false
        editingId.value = null
        loadData()
      } catch (e: any) {
        ElMessage.error(e?.response?.data?.message || (editingId.value ? '保存失败' : '发布失败'))
      }
      finally { submitting.value = false }
    }

    const changeStatus = async (exam: any, status: number) => {
      const label = status === 1 ? '开始' : '强制结束'
      try {
        await ElMessageBox.confirm(`确认${label}《${exam.title}》？`, '确认', { type: 'warning' })
        await examApi.updateStatus(exam.id, status)
        ElMessage.success(`已${label}`)
        loadData()
      } catch {}
    }

    const deleteExam = async (exam: any) => {
      try {
        await ElMessageBox.confirm(`确认删除《${exam.title}》？`, '删除确认', { type: 'error' })
        await examApi.delete(exam.id)
        ElMessage.success('删除成功')
        loadData()
      } catch {}
    }

    const viewMonitor = async (exam: any) => {
      currentExam.value = exam
      monitorData.value = null
      monitorDialog.value = true
      await refreshMonitor()
    }

    const refreshMonitor = async () => {
      if (!currentExam.value) return
      monitorLoading.value = true
      try {
        const res = await examApi.monitor(currentExam.value.id)
        monitorData.value = res.data
      } catch { ElMessage.error('获取监控数据失败') }
      finally { monitorLoading.value = false }
    }

    const viewRecords = async (exam: any) => {
      currentExam.value = exam
      try {
        const res = await examApi.records(exam.id)
        recordsList.value = res.data || []
        recordsDialog.value = true
      } catch { ElMessage.error('加载成绩单失败') }
    }

    const loadRecordDetail = async (recordId: number) => {
      reviewLoading.value = true
      try {
        const res = await examApi.getRecord(recordId)
        currentRecord.value = res.data || null
      } catch {
        ElMessage.error('加载试卷详情失败')
      } finally {
        reviewLoading.value = false
      }
    }

    const viewRecordDetail = async (record: any) => {
      reviewDialog.value = true
      await loadRecordDetail(record.id)
    }

    const gradeRecord = async (record: any) => {
      gradingRecordId.value = record.id
      try {
        await aiApi.gradeRecord(record.id)
        ElMessage.success('AI 批改完成')
        if (currentExam.value) {
          const res = await examApi.records(currentExam.value.id)
          recordsList.value = res.data || []
        }
        if (currentRecord.value?.id === record.id) {
          await loadRecordDetail(record.id)
        }
      } catch {
        ElMessage.error('AI 批改失败')
      } finally {
        gradingRecordId.value = null
      }
    }

    const gradePendingRecords = async () => {
      if (pendingRecords.value.length === 0) return
      batchGrading.value = true
      try {
        for (const record of pendingRecords.value) {
          await aiApi.gradeRecord(record.id)
        }
        ElMessage.success(`已完成 ${pendingRecords.value.length} 份答卷的 AI 批改`)
        if (currentExam.value) {
          const res = await examApi.records(currentExam.value.id)
          recordsList.value = res.data || []
        }
      } catch {
        ElMessage.error('批量 AI 批改失败')
      } finally {
        batchGrading.value = false
      }
    }

    const gradeSingleDetail = async (detail: any) => {
      gradingDetailId.value = detail.id
      try {
        await aiApi.gradeDetail(detail.id)
        ElMessage.success('AI 重新批改完成')
        if (currentRecord.value?.id) {
          await loadRecordDetail(currentRecord.value.id)
        }
        if (currentExam.value?.id) {
          const res = await examApi.records(currentExam.value.id)
          recordsList.value = res.data || []
        }
      } catch {
        ElMessage.error('AI 重新批改失败')
      } finally {
        gradingDetailId.value = null
      }
    }

    const saveManualGrade = async (detail: any) => {
      if (!currentRecord.value?.id) return
      savingDetailId.value = detail.id
      try {
        await examApi.manualGrade(currentRecord.value.id, detail.id, {
          score: Number(detail.score || 0),
          teacherComment: detail.teacherComment || ''
        })
        ElMessage.success('教师批改已保存')
        await loadRecordDetail(currentRecord.value.id)
        if (currentExam.value?.id) {
          const res = await examApi.records(currentExam.value.id)
          recordsList.value = res.data || []
        }
      } catch (e: any) {
        ElMessage.error(e?.response?.data?.message || '保存教师批改失败')
      } finally {
        savingDetailId.value = null
      }
    }

    const loadStudents = async () => {
      try {
        const res = await userApi.listStudents({ current: 1, size: 500 })
        studentOptions.value = res.data?.records || []
      } catch {}
    }

    onMounted(() => {
      loadData()
      loadPapers()
      loadStudents()
      classApi.list().then(r => { classList.value = r.data || [] }).catch(() => {})
    })

    return {
      loading, submitting, monitorLoading,
      exams, total, papers, studentOptions, classList, createDialog, editingId, monitorDialog, recordsDialog, reviewDialog,
      currentExam, currentRecord, monitorData, recordsList, gradingRecordId, gradingDetailId, savingDetailId, batchGrading, showOnlyPending, reviewLoading,
      pendingRecords, displayRecords,
      formRef, form, rules, statusMap, recordStatusMap,
      formatTime, loadData, openCreate, submitCreate,
      parseOptions, typeLabel, gradingLabel, gradingTagType,
      openEdit, changeStatus, deleteExam, viewMonitor, refreshMonitor, viewRecords, viewRecordDetail, gradeRecord, gradePendingRecords, gradeSingleDetail, saveManualGrade
    }
  }
})
</script>

<style scoped lang="scss">
.exam-management {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  background: #fff;
  padding: 16px 20px;
  border-radius: 12px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);

  .total-tip { color: #64748b; font-size: 14px; }
}

.empty-state {
  background: #fff;
  border-radius: 12px;
  padding: 60px 20px;
  text-align: center;
}

.exam-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 16px;
}

@media (max-width: 768px) {
  .exam-grid {
    grid-template-columns: 1fr;
  }

  .toolbar {
    padding: 12px 14px;
  }

  .exam-card {
    padding: 14px;
  }

  .exam-card .card-footer {
    flex-wrap: wrap;
  }
}

.exam-card {
  background: #fff;
  border-radius: 12px;
  padding: 20px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);
  border-left: 4px solid #e2e8f0;
  transition: box-shadow 0.2s, transform 0.2s;

  &:hover { box-shadow: 0 4px 16px rgba(0,0,0,0.1); transform: translateY(-2px); }
  &.status-0 { border-left-color: #94a3b8; }
  &.status-1 { border-left-color: #10b981; }
  &.status-2 { border-left-color: #f59e0b; }

  .card-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    margin-bottom: 12px;
  }
  .exam-title {
    font-size: 16px;
    font-weight: 700;
    color: #1e293b;
    flex: 1;
    margin-right: 8px;
  }
  .card-body {
    display: flex;
    flex-direction: column;
    gap: 6px;
    margin-bottom: 14px;
  }
  .info-row {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 13px;
    color: #64748b;
  }
  .card-footer {
    display: flex;
    gap: 6px;
    flex-wrap: wrap;
    padding-top: 12px;
    border-top: 1px solid #f1f5f9;
  }
}

.monitor-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
  padding: 8px;
}

.monitor-card {
  border-radius: 12px;
  padding: 20px;
  text-align: center;

  &.blue { background: #eff6ff; }
  &.green { background: #f0fdf4; }
  &.orange { background: #fff7ed; }
  &.gray { background: #f8fafc; }

  .monitor-num {
    font-size: 36px;
    font-weight: 800;
    color: #1e293b;
  }
  .monitor-label {
    font-size: 13px;
    color: #64748b;
    margin-top: 4px;
  }
}

.review-panel {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.review-summary {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
}

.summary-item {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 12px 14px;

  span {
    display: block;
    color: #64748b;
    font-size: 12px;
    margin-bottom: 4px;
  }

  strong {
    color: #1e293b;
    font-size: 15px;
  }
}

.review-question {
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  padding: 16px;
  background: #fff;
}

.review-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  margin-bottom: 10px;
}

.review-title {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.review-index {
  font-weight: 700;
  color: #1e293b;
}

.review-score {
  color: #64748b;
  font-size: 12px;
}

.review-q-title {
  color: #0f172a;
  font-weight: 600;
  line-height: 1.6;
  margin-bottom: 12px;
}

.review-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}

.review-block {
  margin-bottom: 12px;
}

.review-block-label {
  color: #64748b;
  font-size: 12px;
  margin-bottom: 6px;
}

.review-answer,
.review-options {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  padding: 10px 12px;
  color: #1e293b;
  line-height: 1.7;
  white-space: pre-wrap;
}

.review-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}

@media (max-width: 768px) {
  .review-summary,
  .review-grid {
    grid-template-columns: 1fr;
  }
}
</style>
