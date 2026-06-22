<template>
  <div class="qbank">

    <!-- ===== 顶部工具栏 ===== -->
    <div class="toolbar">
      <div class="toolbar-left">
        <el-input
          v-model="query.keyword"
          placeholder="搜索题目内容…"
          :prefix-icon="Search"
          clearable
          class="toolbar-input"
          @keyup.enter="loadList"
          @clear="loadList"
        />
        <el-select v-model="query.subject" placeholder="全部学科" clearable class="toolbar-select-sm" @change="onSubjectChange">
          <el-option v-for="s in subjects" :key="s" :label="s" :value="s" />
        </el-select>
        <el-select v-model="query.knowledgePointId" placeholder="按知识点筛选" clearable filterable class="toolbar-select-md" @change="loadList">
          <el-option v-for="kp in queryKnowledgePoints" :key="kp.id" :label="kp.name" :value="kp.id" />
        </el-select>
        <el-select v-model="query.type" placeholder="全部题型" clearable class="toolbar-select-sm" @change="loadList">
          <el-option v-for="t in TYPE_OPTIONS" :key="t.value" :label="t.label" :value="t.value" />
        </el-select>
        <el-select v-model="query.difficulty" placeholder="全部难度" clearable class="toolbar-select-sm" @change="loadList">
          <el-option v-for="d in DIFF_OPTIONS" :key="d.value" :label="d.label" :value="d.value" />
        </el-select>
        <el-select v-model="query.reviewStatus" placeholder="审核状态" clearable class="toolbar-select-sm" @change="loadList">
          <el-option label="待审核" :value="0" />
          <el-option label="已通过" :value="1" />
          <el-option label="已驳回" :value="2" />
        </el-select>
        <el-button @click="loadList" :icon="Refresh">刷新</el-button>
      </div>

      <div class="toolbar-right">
        <el-button
          v-if="selection.length > 0"
          type="danger" plain :icon="Delete"
          @click="handleBatchDelete"
        >批量删除 ({{ selection.length }})</el-button>
        <el-button
          v-if="pendingSelection.length > 0"
          type="success" plain
          @click="handleBatchReviewPass"
        >批量通过 ({{ pendingSelection.length }})</el-button>
        <el-button type="success" :icon="MagicStick" @click="openAiDialog">AI 智能出题</el-button>
        <el-button type="primary" :icon="Plus" @click="openCreateDialog">新增题目</el-button>
      </div>
    </div>

    <!-- ===== 统计条 ===== -->
    <div class="stat-bar">
      <div class="stat-item" v-for="s in statItems" :key="s.label">
        <span class="stat-num" :style="{ color: s.color }">{{ s.value }}</span>
        <span class="stat-label">{{ s.label }}</span>
      </div>
    </div>

    <!-- ===== 表格 ===== -->
    <div class="table-card">
      <el-table :data="list" v-loading="loading" @selection-change="(v: Question[]) => selection = v" stripe>
        <el-table-column type="selection" width="44" />
        <el-table-column label="题目" min-width="260">
          <template #default="{ row }">
            <div class="cell-title">
              <el-tag :type="typeTag(row.type).type as any" size="small" class="type-tag">
                {{ typeTag(row.type).label }}
              </el-tag>
              <span class="title-text" :title="row.title">{{ row.title }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="subject" label="学科" width="90" />
        <el-table-column label="难度" width="80" align="center">
          <template #default="{ row }">
            <span class="diff-dots">
              <span v-for="n in 3" :key="n" class="dot"
                :class="{ filled: n <= row.difficulty, [`d${row.difficulty}`]: n <= row.difficulty }" />
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="score" label="分值" width="70" align="center">
          <template #default="{ row }">{{ row.score }} 分</template>
        </el-table-column>
        <el-table-column label="来源" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="row.source === 2 ? 'success' : 'info'" size="small" round>
              {{ row.source === 2 ? '🤖 AI' : '✏️ 手动' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="知识点" min-width="150">
          <template #default="{ row }">
            <span v-if="!row.knowledgePointIds?.length" class="no-kp">—</span>
            <div v-else class="kp-tags">
              <el-tag
                v-for="id in row.knowledgePointIds.slice(0, 2)"
                :key="id"
                size="small"
                type="info"
                style="margin: 1px 2px"
              >{{ kpName(id) }}</el-tag>
              <el-tag v-if="row.knowledgePointIds.length > 2" size="small" type="info">
                +{{ row.knowledgePointIds.length - 2 }}
              </el-tag>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="审核" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="reviewTagType(row.reviewStatus)" size="small">
              {{ reviewText(row.reviewStatus) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="useCount" label="使用" width="70" align="center" />
        <el-table-column label="创建时间" width="100" align="center">
          <template #default="{ row }">{{ row.createTime?.slice(0, 10) }}</template>
        </el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <el-button text type="primary" size="small" @click="openEditDialog(row)">编辑</el-button>
            <el-button text type="info" size="small" @click="openPreview(row)">预览</el-button>
            <el-button text type="success" size="small" v-if="row.reviewStatus !== 1" @click="handleReviewPass(row)">通过</el-button>
            <el-button text type="warning" size="small" v-if="row.reviewStatus !== 2" @click="openRejectDialog(row)">驳回</el-button>
            <el-button text type="danger" size="small" @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination">
        <el-pagination
          v-model:current-page="query.current"
          v-model:page-size="query.size"
          :total="total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next, jumper"
          @change="loadList"
        />
      </div>
    </div>

    <!-- ===== 新增/编辑 Dialog ===== -->
    <el-dialog v-model="formVisible" :title="editingId ? '编辑题目' : '新增题目'" width="720px" destroy-on-close>
      <el-form :model="form" :rules="formRules" ref="formRef" label-width="80px">
        <el-form-item label="题型" prop="type">
          <el-radio-group v-model="form.type" @change="onTypeChange">
            <el-radio-button v-for="t in TYPE_OPTIONS" :key="t.value" :value="t.value">{{ t.label }}</el-radio-button>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="题目" prop="title">
          <el-input v-model="form.title" type="textarea" :rows="3" placeholder="请输入题目内容" />
        </el-form-item>
        <div class="form-row">
          <el-form-item label="学科" prop="subject">
            <el-autocomplete v-model="form.subject" :fetch-suggestions="searchSubjects"
              placeholder="输入学科" style="width:150px" />
          </el-form-item>
          <el-form-item label="难度" prop="difficulty">
            <el-select v-model="form.difficulty" style="width:110px">
              <el-option v-for="d in DIFF_OPTIONS" :key="d.value" :label="d.label" :value="d.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="分值" prop="score">
            <el-input-number v-model="form.score" :min="1" :max="100" style="width:100px" />
          </el-form-item>
        </div>

        <!-- 选项编辑 -->
        <template v-if="form.type === 1 || form.type === 2">
          <el-form-item label="选项">
            <div class="options-editor">
              <div class="option-row" v-for="(opt, idx) in optList" :key="idx">
                <span class="opt-key">{{ opt.key }}</span>
                <el-input v-model="opt.value" placeholder="选项内容" />
                <el-button text type="danger" :icon="Close" @click="removeOption(idx)" v-if="optList.length > 2" />
              </div>
              <el-button text type="primary" :icon="Plus" @click="addOption" v-if="optList.length < 6">添加选项</el-button>
            </div>
          </el-form-item>
        </template>

        <template v-if="form.type === 3">
          <el-form-item label="答案">
            <el-radio-group v-model="form.answer">
              <el-radio value="正确">正确</el-radio>
              <el-radio value="错误">错误</el-radio>
            </el-radio-group>
          </el-form-item>
        </template>

        <el-form-item label="答案" prop="answer" v-if="form.type !== 3">
          <el-radio-group v-if="form.type === 1" v-model="form.answer">
            <el-radio v-for="opt in optList" :key="opt.key" :value="opt.key">{{ opt.key }}</el-radio>
          </el-radio-group>
          <el-checkbox-group v-else-if="form.type === 2" v-model="multiAnswer">
            <el-checkbox v-for="opt in optList" :key="opt.key" :value="opt.key">{{ opt.key }}</el-checkbox>
          </el-checkbox-group>
          <el-input v-else v-model="form.answer" type="textarea" :rows="2" placeholder="请输入正确答案" />
        </el-form-item>

        <el-form-item label="知识点">
          <el-select
            v-model="form.knowledgePointIds"
            multiple
            filterable
            collapse-tags
            collapse-tags-tooltip
            placeholder="选择绑定知识点（可选）"
            style="width:100%"
          >
            <el-option
              v-for="kp in filteredKnowledgePoints"
              :key="kp.id"
              :label="`${kp.name}（${kp.subject}）`"
              :value="kp.id"
            />
          </el-select>
        </el-form-item>

        <el-form-item label="解析">
          <el-input v-model="form.explanation" type="textarea" :rows="2" placeholder="题目解析（可选）" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="formVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit" :loading="submitting">
          {{ editingId ? '保存修改' : '保存题目' }}
        </el-button>
      </template>
    </el-dialog>

    <!-- ===== AI 出题 Dialog ===== -->
    <el-dialog v-model="aiVisible" title="🤖 AI 智能出题" width="560px" destroy-on-close>
      <div class="ai-tip">
        <el-icon><InfoFilled /></el-icon>
        基于大语言模型，根据知识点自动生成题目并保存到题库，生成后可编辑
      </div>
      <el-form :model="aiForm" :rules="aiRules" ref="aiFormRef" label-width="90px" style="margin-top:16px">
        <el-form-item label="学科" prop="subject">
          <el-autocomplete v-model="aiForm.subject" :fetch-suggestions="searchSubjects"
            placeholder="例如：数学、物理" style="width:100%" />
        </el-form-item>
        <el-form-item label="知识点" prop="knowledgePoints">
          <el-input v-model="aiForm.knowledgePoints" type="textarea" :rows="2"
            placeholder="例如：二次函数、不等式、三角形相似" />
        </el-form-item>
        <div class="form-row">
          <el-form-item label="题型" prop="type">
            <el-select v-model="aiForm.type" style="width:120px">
              <el-option v-for="t in TYPE_OPTIONS" :key="t.value" :label="t.label" :value="t.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="难度" prop="difficulty">
            <el-select v-model="aiForm.difficulty" style="width:110px">
              <el-option v-for="d in DIFF_OPTIONS" :key="d.value" :label="d.label" :value="d.value" />
            </el-select>
          </el-form-item>
          <el-form-item label="数量" prop="count">
            <el-input-number v-model="aiForm.count" :min="1" :max="10" style="width:100px" />
          </el-form-item>
        </div>
        <el-form-item label="额外要求">
          <el-input v-model="aiForm.extraRequirement" placeholder="可选：例如结合实际生活情境" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="aiVisible = false">取消</el-button>
        <el-button type="success" :icon="MagicStick" @click="handleAiGenerate" :loading="aiLoading">
          开始生成
        </el-button>
      </template>
    </el-dialog>

    <!-- ===== 驳回 Dialog ===== -->
    <el-dialog v-model="rejectVisible" title="驳回题目" width="480px" destroy-on-close>
      <el-form label-width="80px">
        <el-form-item label="驳回原因">
          <el-input v-model="rejectReason" type="textarea" :rows="4" placeholder="请输入驳回原因" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="rejectVisible = false">取消</el-button>
        <el-button type="warning" @click="handleReviewReject">确认驳回</el-button>
      </template>
    </el-dialog>

    <!-- ===== 预览 Dialog ===== -->
    <el-dialog v-model="previewVisible" title="题目预览" width="580px">
      <div class="preview-body" v-if="previewQ">
        <div class="preview-meta">
          <el-tag :type="typeTag(previewQ.type).type as any" size="small">{{ typeTag(previewQ.type).label }}</el-tag>
          <el-tag type="info" size="small">{{ previewQ.subject }}</el-tag>
          <span class="diff-dots">
            <span v-for="n in 3" :key="n" class="dot"
              :class="{ filled: n <= previewQ.difficulty, [`d${previewQ.difficulty}`]: n <= previewQ.difficulty }" />
          </span>
          <span class="score-badge">{{ previewQ.score }} 分</span>
        </div>
        <div class="preview-title">{{ previewQ.title }}</div>
        <div class="preview-options" v-if="previewOpts.length">
          <div class="opt-line" v-for="opt in previewOpts" :key="opt.key"
            :class="{ correct: isCorrect(opt.key, previewQ) }">
            <span class="opt-bubble">{{ opt.key }}</span>
            <span>{{ opt.value }}</span>
          </div>
        </div>
        <div class="preview-answer">
          <span class="answer-label">✅ 正确答案：</span>
          <span class="answer-val">{{ previewQ.answer }}</span>
        </div>
        <div class="preview-exp" v-if="previewQ.explanation">
          <span class="exp-label">📝 解析：</span>{{ previewQ.explanation }}
        </div>
      </div>
    </el-dialog>

  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox, type FormInstance } from 'element-plus'
import { Search, Refresh, Plus, Delete, MagicStick, InfoFilled, Close } from '@element-plus/icons-vue'
import { questionApi, type Question, type QuestionOption } from '@/api/question'
import { knowledgePointApi, type KnowledgePoint } from '@/api/knowledgePoint'

// ===== 常量 =====
const TYPE_OPTIONS = [
  { value: 1, label: '单选题' }, { value: 2, label: '多选题' },
  { value: 3, label: '判断题' }, { value: 4, label: '填空题' },
  { value: 5, label: '简答题' },
]
const DIFF_OPTIONS = [
  { value: 1, label: '⭐ 容易' },
  { value: 2, label: '⭐⭐ 中等' },
  { value: 3, label: '⭐⭐⭐ 困难' },
]
const OPT_KEYS = ['A','B','C','D','E','F']

function typeTag(type: number) {
  const m: Record<number, {label:string;type:string}> = {
    1:{label:'单选',type:'primary'}, 2:{label:'多选',type:'warning'},
    3:{label:'判断',type:'success'}, 4:{label:'填空',type:'info'},
    5:{label:'简答',type:'danger'},
  }
  return m[type] || {label:'未知',type:'info'}
}

// ===== 列表 =====
const list = ref<Question[]>([])
const loading = ref(false)
const total = ref(0)
const selection = ref<Question[]>([])
const subjects = ref<string[]>([])
const knowledgePoints = ref<KnowledgePoint[]>([])
const rejectVisible = ref(false)
const rejectReason = ref('')
const rejectTarget = ref<Question | null>(null)

const query = reactive({
  keyword: '', subject: '', type: undefined as number|undefined,
  difficulty: undefined as number|undefined,
  reviewStatus: undefined as number|undefined,
  knowledgePointId: undefined as number|undefined,
  current: 1, size: 10,
})

const statItems = computed(() => [
  { label: '全部题目', value: total.value, color: '#1a56db' },
  { label: '待审核', value: list.value.filter(q => q.reviewStatus === 0).length, color: '#f59e0b' },
  { label: 'AI 生成', value: list.value.filter(q => q.source === 2).length, color: '#10b981' },
  { label: '简答题', value: list.value.filter(q => q.type === 5).length, color: '#ef4444' },
])

const pendingSelection = computed(() => selection.value.filter(q => q.reviewStatus === 0))

function kpName(id: number): string {
  return knowledgePoints.value.find(kp => kp.id === id)?.name || String(id)
}

function reviewText(status?: number) {
  if (status === 1) return '已通过'
  if (status === 2) return '已驳回'
  return '待审核'
}

function reviewTagType(status?: number) {
  if (status === 1) return 'success'
  if (status === 2) return 'danger'
  return 'warning'
}

async function loadList() {
  loading.value = true
  try {
    const res = await questionApi.page(query)
    list.value = res.data.records
    total.value = res.data.total
  } finally { loading.value = false }
}

async function loadSubjects() {
  const res = await questionApi.listSubjects().catch(() => ({ data: [] as string[] }))
  subjects.value = res.data
}

function searchSubjects(q: string, cb: (r:{value:string}[]) => void) {
  const base = ['数学','语文','英语','物理','化学','生物','历史','地理','政治','计算机']
  const all = [...new Set([...subjects.value, ...base])]
  cb(all.filter(s => !q || s.includes(q)).map(s => ({ value: s })))
}

function onSubjectChange() {
  query.knowledgePointId = undefined
  loadList()
}

const filteredKnowledgePoints = computed(() => {
  if (!form.subject) return knowledgePoints.value
  return knowledgePoints.value.filter(kp => kp.subject === form.subject)
})

const queryKnowledgePoints = computed(() => {
  if (!query.subject) return knowledgePoints.value
  return knowledgePoints.value.filter(kp => kp.subject === query.subject)
})

async function loadKnowledgePoints() {
  const res = await knowledgePointApi.list().catch(() => ({ data: [] as KnowledgePoint[] }))
  knowledgePoints.value = (res.data || []).filter(kp => kp.status === 1)
}

onMounted(() => { loadList(); loadSubjects(); loadKnowledgePoints() })

// ===== 删除 =====
async function handleDelete(row: Question) {
  await ElMessageBox.confirm('确定删除该题目？', '删除确认', { type: 'warning' })
  await questionApi.delete(row.id)
  ElMessage.success('已删除')
  loadList()
}
async function handleBatchDelete() {
  await ElMessageBox.confirm(`确定删除选中的 ${selection.value.length} 道题目？`, '批量删除', { type: 'warning' })
  await questionApi.batchDelete(selection.value.map(q => q.id))
  ElMessage.success('批量删除成功')
  loadList()
}

async function handleReviewPass(row: Question) {
  await questionApi.reviewPass(row.id)
  ElMessage.success('审核通过')
  loadList()
}

function openRejectDialog(row: Question) {
  rejectTarget.value = row
  rejectReason.value = ''
  rejectVisible.value = true
}

async function handleReviewReject() {
  if (!rejectTarget.value) return
  if (!rejectReason.value.trim()) {
    ElMessage.warning('请输入驳回原因')
    return
  }
  await questionApi.reviewReject(rejectTarget.value.id, rejectReason.value.trim())
  ElMessage.success('已驳回')
  rejectVisible.value = false
  loadList()
}

async function handleBatchReviewPass() {
  if (pendingSelection.value.length === 0) {
    ElMessage.warning('请选择待审核题目')
    return
  }
  await questionApi.batchReviewPass(pendingSelection.value.map(q => q.id))
  ElMessage.success(`已通过 ${pendingSelection.value.length} 道题目`)
  loadList()
}

// ===== 表单 =====
const formVisible = ref(false)
const editingId = ref<number|null>(null)
const submitting = ref(false)
const formRef = ref<FormInstance>()
const form = reactive({ title:'', type:1, subject:'', difficulty:2, score:5, answer:'', explanation:'', knowledgePointIds: [] as number[] })
const optList = ref<QuestionOption[]>([
  {key:'A',value:''},{key:'B',value:''},{key:'C',value:''},{key:'D',value:''},
])
const multiAnswer = ref<string[]>([])

const formRules = {
  title:      [{ required: true, message: '请输入题目内容', trigger: 'blur' }],
  subject:    [{ required: true, message: '请输入学科', trigger: 'blur' }],
  difficulty: [{ required: true }],
  answer:     [{ required: true, message: '请填写答案', trigger: 'blur' }],
}

function onTypeChange() {
  form.answer = ''
  multiAnswer.value = []
  if (form.type === 3) {
    optList.value = [{key:'A',value:'正确'},{key:'B',value:'错误'}]
  } else {
    optList.value = [{key:'A',value:''},{key:'B',value:''},{key:'C',value:''},{key:'D',value:''}]
  }
}
function addOption() {
  const key = OPT_KEYS[optList.value.length]
  if (key) optList.value.push({ key, value: '' })
}
function removeOption(idx: number) {
  optList.value.splice(idx, 1)
  optList.value.forEach((o, i) => { o.key = OPT_KEYS[i] })
}

function openCreateDialog() {
  editingId.value = null
  Object.assign(form, { title:'', type:1, subject:'', difficulty:2, score:5, answer:'', explanation:'', knowledgePointIds: [] })
  optList.value = [{key:'A',value:''},{key:'B',value:''},{key:'C',value:''},{key:'D',value:''}]
  multiAnswer.value = []
  formVisible.value = true
}
function openEditDialog(row: Question) {
  editingId.value = row.id
  Object.assign(form, {
    title: row.title, type: row.type, subject: row.subject,
    difficulty: row.difficulty, score: row.score, answer: row.answer, explanation: row.explanation||'',
    knowledgePointIds: row.knowledgePointIds || [],
  })
  if (row.options) { try { optList.value = JSON.parse(row.options) } catch {/***/} }
  if (row.type === 2 && row.answer) multiAnswer.value = row.answer.split(',').map(s=>s.trim())
  formVisible.value = true
}

async function handleSubmit() {
  const valid = await formRef.value?.validate().catch(()=>false)
  if (!valid) return
  submitting.value = true
  let finalAnswer = form.answer
  if (form.type === 2) finalAnswer = multiAnswer.value.sort().join(',')
  const optionsJson = (form.type <= 3) ? JSON.stringify(optList.value) : undefined
  try {
    if (editingId.value) {
      await questionApi.update(editingId.value, { ...form, answer: finalAnswer, options: optionsJson })
      ElMessage.success('保存成功')
    } else {
      await questionApi.create({ ...form, answer: finalAnswer, options: optionsJson })
      ElMessage.success('题目已添加')
    }
    formVisible.value = false
    loadList(); loadSubjects()
  } finally { submitting.value = false }
}

// ===== AI 出题 =====
const aiVisible = ref(false)
const aiLoading = ref(false)
const aiFormRef = ref<FormInstance>()
const aiForm = reactive({ subject:'', knowledgePoints:'', type:1, difficulty:2, count:3, extraRequirement:'' })
const aiRules = {
  subject:         [{ required: true, message: '请填写学科', trigger: 'blur' }],
  knowledgePoints: [{ required: true, message: '请填写知识点', trigger: 'blur' }],
}
function openAiDialog() {
  Object.assign(aiForm, { subject:'', knowledgePoints:'', type:1, difficulty:2, count:3, extraRequirement:'' })
  aiVisible.value = true
}
async function handleAiGenerate() {
  const valid = await aiFormRef.value?.validate().catch(()=>false)
  if (!valid) return
  aiLoading.value = true
  try {
    const res = await questionApi.aiGenerate(aiForm)
    ElMessage.success(`🎉 AI 已生成 ${res.data.length} 道题目，已进入待审核列表`) 
    aiVisible.value = false
    loadList(); loadSubjects()
  } finally { aiLoading.value = false }
}

// ===== 预览 =====
const previewVisible = ref(false)
const previewQ = ref<Question|null>(null)
const previewOpts = computed<QuestionOption[]>(() => {
  if (!previewQ.value?.options) return []
  try { return JSON.parse(previewQ.value.options) } catch { return [] }
})
function openPreview(row: Question) { previewQ.value = row; previewVisible.value = true }
function isCorrect(key: string, q: Question) {
  if (q.type === 1) return key === q.answer
  if (q.type === 2) return q.answer.split(',').map(s=>s.trim()).includes(key)
  return false
}
</script>

<style scoped lang="scss">
.qbank { display: flex; flex-direction: column; gap: 16px; }

.toolbar {
  display: flex; justify-content: space-between; align-items: center;
  gap: 12px; flex-wrap: wrap;
}
.toolbar-left, .toolbar-right { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }

.toolbar-input { width: 220px; }
.toolbar-select-sm { width: 120px; }
.toolbar-select-md { width: 180px; }

.stat-bar {
  display: flex; background: #fff;
  border-radius: 12px; border: 1px solid #e8edf5;
  overflow: hidden; box-shadow: 0 1px 4px rgba(0,0,0,0.04);
}
.stat-item {
  flex: 1; display: flex; flex-direction: column; align-items: center;
  padding: 14px 0; border-right: 1px solid #f1f5f9;
  &:last-child { border-right: none; }
}
.stat-num { font-size: 22px; font-weight: 700; line-height: 1.2; }
.stat-label { font-size: 12px; color: #94a3b8; margin-top: 3px; }

.table-card {
  background: #fff; border-radius: 12px;
  border: 1px solid #e8edf5; overflow: hidden;
  box-shadow: 0 1px 4px rgba(0,0,0,0.04);
}
.pagination {
  padding: 14px 16px; display: flex; justify-content: flex-end;
  border-top: 1px solid #f1f5f9;
}

.kp-tags { display: flex; flex-wrap: wrap; gap: 2px; }
.no-kp { color: #cbd5e1; font-size: 13px; }
.cell-title { display: flex; align-items: center; gap: 8px; }
.type-tag { flex-shrink: 0; }
.title-text {
  flex: 1; overflow: hidden; text-overflow: ellipsis;
  white-space: nowrap; font-size: 13px; color: #334155;
}

.diff-dots { display: flex; align-items: center; gap: 3px; }
.dot {
  width: 8px; height: 8px; border-radius: 50%; background: #e2e8f0;
  &.filled.d1 { background: #10b981; }
  &.filled.d2 { background: #f59e0b; }
  &.filled.d3 { background: #ef4444; }
}

.form-row { display: flex; gap: 16px; flex-wrap: wrap; }
.options-editor { display: flex; flex-direction: column; gap: 8px; width: 100%; }
.option-row { display: flex; align-items: center; gap: 8px; }
.opt-key {
  width: 28px; height: 28px; border-radius: 50%;
  background: #dbeafe; color: #1d4ed8;
  display: flex; align-items: center; justify-content: center;
  font-size: 12px; font-weight: 700; flex-shrink: 0;
}

.ai-tip {
  display: flex; align-items: flex-start; gap: 8px;
  background: #eff6ff; border: 1px solid #bfdbfe;
  border-radius: 8px; padding: 10px 14px;
  font-size: 13px; color: #1d4ed8;
  .el-icon { font-size: 16px; flex-shrink: 0; margin-top: 1px; }
}

.preview-body { display: flex; flex-direction: column; gap: 14px; }
.preview-meta { display: flex; align-items: center; gap: 8px; }
.score-badge { font-size: 13px; color: #64748b; }
.preview-title { font-size: 16px; font-weight: 600; color: #1e293b; line-height: 1.7; }
.preview-options { display: flex; flex-direction: column; gap: 7px; }
.opt-line {
  display: flex; align-items: center; gap: 10px;
  padding: 8px 12px; border-radius: 8px;
  background: #f8faff; border: 1px solid #e2e8f0; font-size: 14px; color: #334155;
  &.correct { background: #f0fdf4; border-color: #86efac; color: #16a34a; }
}
.opt-bubble {
  width: 24px; height: 24px; border-radius: 50%;
  background: #dbeafe; color: #1d4ed8;
  display: flex; align-items: center; justify-content: center;
  font-size: 12px; font-weight: 700; flex-shrink: 0;
  .correct & { background: #bbf7d0; color: #15803d; }
}
.preview-answer {
  padding: 10px 14px; background: #fef9c3; border-radius: 8px; font-size: 14px;
}
.answer-label { color: #92400e; font-weight: 600; }
.answer-val { color: #b45309; font-weight: 700; margin-left: 6px; }
.preview-exp {
  padding: 10px 14px; background: #f8faff; border-radius: 8px;
  font-size: 13px; color: #64748b; line-height: 1.6;
}
.exp-label { font-weight: 600; color: #475569; }

@media (max-width: 768px) {
  .toolbar { flex-direction: column; align-items: stretch; }
  .toolbar-left, .toolbar-right { width: 100%; justify-content: flex-start; }
  .toolbar-input, .toolbar-select-sm, .toolbar-select-md { width: 100%; }

  .stat-bar { flex-wrap: wrap; }
  .stat-item { flex: 1 1 50%; border-bottom: 1px solid #f1f5f9; }

  .table-card { overflow-x: auto; }

  .pagination {
    justify-content: center;
    padding: 12px 8px;
  }
}
</style>
