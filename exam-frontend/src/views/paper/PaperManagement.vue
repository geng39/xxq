<template>
  <div class="paper-management">
    <!-- 工具栏 -->
    <div class="toolbar">
      <div class="toolbar-left">
        <el-input v-model="query.title" placeholder="搜索试卷名称" clearable class="toolbar-input" @keyup.enter="loadData" @clear="loadData">
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-select v-model="query.subject" placeholder="学科" clearable class="toolbar-select" @change="loadData">
          <el-option v-for="s in subjects" :key="s" :label="s" :value="s" />
        </el-select>
        <el-select v-model="query.status" placeholder="状态" clearable class="toolbar-select" @change="loadData">
          <el-option label="草稿" :value="0" />
          <el-option label="已发布" :value="1" />
        </el-select>
        <el-button type="primary" @click="loadData"><el-icon><Search /></el-icon>搜索</el-button>
      </div>
      <div class="toolbar-right">
        <el-button @click="openGeneticDialog"><el-icon><MagicStick /></el-icon>智能组卷</el-button>
        <el-button type="primary" @click="openCreateDialog"><el-icon><Plus /></el-icon>手动创建</el-button>
      </div>
    </div>

    <!-- 试卷列表 -->
    <div class="table-container">
      <el-table :data="papers" v-loading="loading" row-key="id" border stripe>
        <el-table-column label="试卷名称" prop="title" min-width="200" show-overflow-tooltip />
        <el-table-column label="学科" prop="subject" width="100" />
        <el-table-column label="总分" prop="totalScore" width="80" align="center" />
        <el-table-column label="时长(分)" prop="duration" width="90" align="center" />
        <el-table-column label="平均难度" width="100" align="center">
          <template #default="{ row }">
            <div class="diff-dots">
              <span v-for="i in 3" :key="i" class="dot" :class="{ active: i <= Math.round(row.difficultyAvg || 0) }" />
            </div>
          </template>
        </el-table-column>
        <el-table-column label="组卷方式" width="100" align="center">
          <template #default="{ row }">
            <el-tag :type="row.composeType === 2 ? 'warning' : 'info'" size="small">
              {{ row.composeType === 2 ? '遗传算法' : '手动' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="质量分" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="(row.qualityScore || 0) >= 80 ? 'success' : (row.qualityScore || 0) >= 60 ? 'warning' : 'danger'" size="small">
              {{ row.qualityScore ?? '-' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'info'" size="small">
              {{ row.status === 1 ? '已发布' : '草稿' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" prop="createTime" width="160" />
        <el-table-column label="操作" width="300" fixed="right">
          <template #default="{ row }">
            <el-button size="small" link type="primary" @click="previewPaper(row)">预览</el-button>
            <el-dropdown @command="(command) => exportPaper(row, command === 'withAnswer')">
              <el-button size="small" link type="success">导出</el-button>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item command="questionOnly">仅试题</el-dropdown-item>
                  <el-dropdown-item command="withAnswer">含答案解析</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
            <el-button size="small" link type="info" @click="viewQuality(row)">质量报告</el-button>
            <el-button size="small" link type="warning" @click="openReplaceDialog(row)">一键换题</el-button>
            <el-button size="small" link type="success" @click="publishPaper(row)" v-if="row.status === 0">发布</el-button>
            <el-button size="small" link type="primary" @click="editPaper(row)" v-if="row.status === 0">编辑</el-button>
            <el-button size="small" link type="danger" @click="deletePaper(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination">
        <el-pagination
          v-model:current-page="query.page"
          v-model:page-size="query.size"
          :total="total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @size-change="loadData"
          @current-change="loadData"
        />
      </div>
    </div>

    <!-- 手动创建/编辑试卷对话框 -->
    <el-dialog v-model="createDialog" :title="editingId ? '编辑试卷' : '手动创建试卷'" width="900px" destroy-on-close>
      <el-form ref="paperFormRef" :model="paperForm" :rules="paperRules" label-width="90px">
        <el-row :gutter="16">
          <el-col :span="12">
            <el-form-item label="试卷名称" prop="title">
              <el-input v-model="paperForm.title" placeholder="请输入试卷名称" />
            </el-form-item>
          </el-col>
          <el-col :span="6">
            <el-form-item label="学科" prop="subject">
              <el-input v-model="paperForm.subject" placeholder="如：数学" />
            </el-form-item>
          </el-col>
          <el-col :span="6">
            <el-form-item label="考试时长" prop="duration">
              <el-input-number v-model="paperForm.duration" :min="10" :max="300" />
            </el-form-item>
          </el-col>
        </el-row>

        <!-- 题目选择区域 -->
        <el-divider>选择题目</el-divider>
        <div class="question-search">
          <el-input v-model="qSearch" placeholder="搜索题目" style="width:200px" @keyup.enter="searchQuestions" />
          <el-select v-model="qSubject" placeholder="学科" clearable style="width:120px" @change="onQSubjectChange">
            <el-option v-for="s in subjects" :key="s" :label="s" :value="s" />
          </el-select>
          <el-select v-model="qKnowledgePointId" placeholder="知识点" clearable filterable style="width:180px">
            <el-option v-for="kp in qKnowledgePoints" :key="kp.id" :label="kp.name" :value="kp.id" />
          </el-select>
          <el-select v-model="qType" placeholder="题型" clearable style="width:120px">
            <el-option label="单选题" :value="1" />
            <el-option label="多选题" :value="2" />
            <el-option label="判断题" :value="3" />
            <el-option label="填空题" :value="4" />
            <el-option label="简答题" :value="5" />
          </el-select>
          <el-button @click="searchQuestions">搜索题目</el-button>
        </div>

        <el-row :gutter="16" style="margin-top:12px">
          <!-- 左：题库列表 -->
          <el-col :span="12">
            <div class="panel-label">题库（双击添加）</div>
            <el-table :data="questionPool" height="300" size="small" @row-dblclick="addQuestion">
              <el-table-column label="题目" prop="title" show-overflow-tooltip />
              <el-table-column label="类型" width="70" align="center">
                <template #default="{ row }">
                  <el-tag size="small" :type="typeTagMap[row.type]?.type">{{ typeTagMap[row.type]?.label }}</el-tag>
                </template>
              </el-table-column>
              <el-table-column label="难度" width="60" align="center">
                <template #default="{ row }">
                  <span class="diff-text" :class="`diff-${row.difficulty}`">{{ ['','易','中','难'][row.difficulty] }}</span>
                </template>
              </el-table-column>
            </el-table>
          </el-col>

          <!-- 右：已选题目 -->
          <el-col :span="12">
            <div class="panel-label">已选题目（{{ selectedQuestions.length }}题 | 共{{ totalScore }}分）</div>
            <el-table :data="selectedQuestions" height="300" size="small">
              <el-table-column label="#" type="index" width="40" />
              <el-table-column label="题目" prop="title" show-overflow-tooltip />
              <el-table-column label="分值" width="80" align="center">
                <template #default="{ row, $index }">
                  <el-input-number v-model="selectedScores[$index]" :min="1" :max="50" size="small" style="width:65px" />
                </template>
              </el-table-column>
              <el-table-column label="操作" width="60" align="center">
                <template #default="{ $index }">
                  <el-button size="small" link type="danger" @click="removeQuestion($index)">移除</el-button>
                </template>
              </el-table-column>
            </el-table>
          </el-col>
        </el-row>
      </el-form>
      <template #footer>
        <el-button @click="createDialog = false">取消</el-button>
        <el-button type="primary" :loading="submitting" @click="submitPaper">{{ editingId ? '保存' : '创建' }}</el-button>
      </template>
    </el-dialog>

    <!-- 遗传算法组卷对话框 -->
    <el-dialog v-model="geneticDialog" title="🧬 智能遗传算法组卷" width="620px" destroy-on-close>
      <el-alert type="info" :closable="false" style="margin-bottom:16px">
        系统将根据您的需求，使用遗传算法从题库中自动筛选最优试题组合。
      </el-alert>
      <el-form ref="geneticFormRef" :model="geneticForm" :rules="geneticRules" label-width="100px">
        <el-form-item label="试卷名称" prop="title">
          <el-input v-model="geneticForm.title" placeholder="请输入试卷名称" />
        </el-form-item>
        <el-row :gutter="16">
          <el-col :span="12">
            <el-form-item label="学科" prop="subject">
              <el-select
                v-model="geneticForm.subject"
                placeholder="请选择课程"
                filterable
                clearable
                style="width:100%"
                @change="onGeneticSubjectChange"
              >
                <el-option v-for="s in subjects" :key="s" :label="s" :value="s" />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="考试时长" prop="duration">
              <el-input-number v-model="geneticForm.duration" :min="10" :max="300" />
            </el-form-item>
          </el-col>
        </el-row>

        <el-form-item label="知识点约束">
          <el-select
            v-model="geneticForm.knowledgePoints"
            multiple
            filterable
            collapse-tags
            collapse-tags-tooltip
            placeholder="请选择该课程下的知识点"
            style="width:100%"
          >
            <el-option
              v-for="kp in geneticKnowledgePoints"
              :key="kp.id"
              :label="kp.name"
              :value="kp.name"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="目标难度">
          <el-slider v-model="geneticForm.targetDifficulty" :min="1" :max="3" :step="0.1"
            :marks="{ 1: '易', 2: '中', 3: '难' }" show-input />
        </el-form-item>
        <el-divider>题型配置</el-divider>
        <div v-for="type in typeConfigs" :key="type.value" class="type-config-row">
          <span class="type-label">{{ type.label }}</span>
          <div class="type-inputs">
            <span>数量：</span>
            <el-input-number v-model="geneticForm.typeRequirements[type.value]" :min="0" :max="30" size="small" style="width:80px" />
            <span style="margin-left:12px">每题分值：</span>
            <el-input-number v-model="geneticForm.scorePerType[type.value]" :min="1" :max="50" size="small" style="width:80px" />
          </div>
        </div>
        <div class="total-preview">
          预计总分：<strong>{{ geneticTotalScore }}</strong> 分
        </div>
      </el-form>
      <template #footer>
        <el-button @click="geneticDialog = false">取消</el-button>
        <el-button type="primary" :loading="geneticLoading" @click="submitGenetic">
          <el-icon><MagicStick /></el-icon>开始智能组卷
        </el-button>
      </template>
    </el-dialog>

    <!-- 质量报告对话框 -->
    <el-dialog v-model="qualityDialog" title="组卷质量报告" width="760px" destroy-on-close>
      <div v-if="qualityData" class="quality-wrap">
        <div class="quality-score-card">
          <div class="score-title">综合质量分</div>
          <div class="score-num">{{ qualityData.qualityScore }}</div>
          <div class="score-sub">总分 {{ qualityData.totalScore }} · 平均难度 {{ qualityData.avgDifficulty }}</div>
        </div>
        <el-row :gutter="12" style="margin-top: 12px;">
          <el-col :span="6"><div class="quality-kpi">重复率：<strong>{{ (qualityData.duplicateRate * 100).toFixed(2) }}%</strong></div></el-col>
          <el-col :span="6"><div class="quality-kpi">学科覆盖：<strong>{{ qualityData.subjectCoverage }}</strong></div></el-col>
          <el-col :span="6"><div class="quality-kpi">知识点覆盖：<strong>{{ ((qualityData.knowledgeCoverage ?? 1) * 100).toFixed(2) }}%</strong></div></el-col>
          <el-col :span="6"><div class="quality-kpi">题型种类：<strong>{{ Object.keys(qualityData.typeDistribution || {}).length }}</strong></div></el-col>
        </el-row>

        <el-divider>题型分布</el-divider>
        <el-table :data="typeDistRows" size="small" border>
          <el-table-column label="题型" prop="label" width="120" />
          <el-table-column label="数量" prop="count" width="90" align="center" />
          <el-table-column label="分值" prop="score" width="90" align="center" />
          <el-table-column label="占比">
            <template #default="{ row }">{{ row.rate }}</template>
          </el-table-column>
        </el-table>

        <el-divider>难度分布</el-divider>
        <el-table :data="difficultyRows" size="small" border>
          <el-table-column label="难度" prop="label" width="120" />
          <el-table-column label="数量" prop="count" width="90" align="center" />
          <el-table-column label="占比" prop="rate" />
        </el-table>
      </div>
    </el-dialog>

    <!-- 一键换题对话框 -->
    <el-dialog v-model="replaceDialog" title="一键换题" width="700px" destroy-on-close>
      <div v-if="replacePaperData" class="replace-wrap">
        <el-alert type="info" :closable="false" style="margin-bottom:12px">
          选择试卷中的一道题，系统将按“同学科 + 同题型 + 指定难度(默认原难度)”自动替换。
        </el-alert>
        <el-table :data="replacePaperData.questions || []" height="340" border @row-click="onSelectReplaceRow">
          <el-table-column label="#" type="index" width="50" />
          <el-table-column label="题目" min-width="280" show-overflow-tooltip>
            <template #default="{ row }">{{ row.question?.title || `题目#${row.questionId}` }}</template>
          </el-table-column>
          <el-table-column label="题型" width="90" align="center">
            <template #default="{ row }">{{ typeTagMap[row.question?.type]?.label }}</template>
          </el-table-column>
          <el-table-column label="难度" width="80" align="center">
            <template #default="{ row }">{{ ['','易','中','难'][row.question?.difficulty || 0] }}</template>
          </el-table-column>
          <el-table-column label="分值" width="80" align="center" prop="score" />
        </el-table>

        <div style="display:flex; gap:12px; align-items:center; margin-top:12px;">
          <span>目标难度：</span>
          <el-select v-model="replaceForm.targetDifficulty" clearable placeholder="默认原题难度" style="width:160px">
            <el-option label="容易" :value="1" />
            <el-option label="中等" :value="2" />
            <el-option label="困难" :value="3" />
          </el-select>
          <span v-if="replaceForm.questionId" style="color:#64748b">已选题目ID：{{ replaceForm.questionId }}</span>
        </div>
      </div>
      <template #footer>
        <el-button @click="replaceDialog = false">取消</el-button>
        <el-button type="primary" :loading="replaceLoading" @click="submitReplace">执行换题</el-button>
      </template>
    </el-dialog>

    <!-- 预览对话框 -->
    <el-dialog v-model="previewDialog" title="试卷预览" width="800px" destroy-on-close>
      <div v-if="previewPaperData" class="preview-content">
        <h2 class="preview-title">{{ previewPaperData.title }}</h2>
        <div class="preview-meta">
          学科：{{ previewPaperData.subject }} | 总分：{{ previewPaperData.totalScore }}分 | 时长：{{ previewPaperData.duration }}分钟
        </div>
        <div v-if="!previewPaperData.questions?.length" class="no-questions">暂无题目信息</div>
        <div v-for="(pq, idx) in previewPaperData.questions" :key="pq.questionId" class="preview-question">
          <div class="q-header">
            <span class="q-num">{{ idx + 1 }}.</span>
            <el-tag size="small" :type="typeTagMap[pq.question?.type]?.type">{{ typeTagMap[pq.question?.type]?.label }}</el-tag>
            <span class="q-score">（{{ pq.score }}分）</span>
          </div>
          <div class="q-title">{{ pq.question?.title }}</div>
          <div v-if="pq.question?.options" class="q-options">
            <div v-for="(opt, i) in parseOptions(pq.question.options)" :key="i"
              class="q-option" :class="{ correct: isCorrectOption(pq.question, String.fromCharCode(65+i)) }">
              {{ String.fromCharCode(65 + i) }}. {{ opt }}
            </div>
          </div>
          <div class="q-answer">答案：{{ pq.question?.answer }}</div>
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script lang="ts">
import { defineComponent, ref, reactive, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Search, Plus, MagicStick } from '@element-plus/icons-vue'
import { paperApi } from '@/api/paper'
import { questionApi } from '@/api/question'
import { knowledgePointApi, type KnowledgePoint } from '@/api/knowledgePoint'

export default defineComponent({
  name: 'PaperManagement',
  components: { Search, Plus, MagicStick },
  setup() {
    const loading = ref(false)
    const submitting = ref(false)
    const geneticLoading = ref(false)
    const papers = ref<any[]>([])
    const total = ref(0)
    const subjects = ref<string[]>([])
    const editingId = ref<number | null>(null)

    const query = reactive({ page: 1, size: 10, title: '', subject: '', status: undefined as number | undefined })

    // 对话框状态
    const createDialog = ref(false)
    const geneticDialog = ref(false)
    const previewDialog = ref(false)
    const previewPaperData = ref<any>(null)
    const qualityDialog = ref(false)
    const qualityData = ref<any>(null)
    const replaceDialog = ref(false)
    const replaceLoading = ref(false)
    const replacePaperData = ref<any>(null)
    const replaceForm = reactive({ questionId: undefined as number | undefined, targetDifficulty: undefined as number | undefined })

    // 手动组卷表单
    const paperFormRef = ref()
    const paperForm = reactive({ title: '', subject: '', duration: 90 })
    const paperRules = {
      title: [{ required: true, message: '请输入试卷名称', trigger: 'blur' }],
      subject: [{ required: true, message: '请输入学科', trigger: 'blur' }],
      duration: [{ required: true, message: '请输入时长', trigger: 'blur' }]
    }
    const selectedQuestions = ref<any[]>([])
    const selectedScores = ref<number[]>([])

    // 题目搜索
    const qSearch = ref('')
    const qSubject = ref('')
    const qKnowledgePointId = ref<number | undefined>()
    const qType = ref<number | undefined>()
    const questionPool = ref<any[]>([])
    const knowledgePoints = ref<KnowledgePoint[]>([])

    // 遗传算法表单
    const geneticFormRef = ref()
    const typeConfigs = [
      { value: 1, label: '单选题' },
      { value: 2, label: '多选题' },
      { value: 3, label: '判断题' },
      { value: 4, label: '填空题' },
      { value: 5, label: '简答题' }
    ]
    const geneticForm = reactive({
      title: '',
      subject: '',
      duration: 90,
      targetDifficulty: 2,
      knowledgePoints: [] as string[],
      typeRequirements: { 1: 10, 2: 5, 3: 5, 4: 5, 5: 3 } as Record<number, number>,
      scorePerType: { 1: 2, 2: 3, 3: 2, 4: 3, 5: 10 } as Record<number, number>
    })
    const geneticRules = {
      title: [{ required: true, message: '请输入试卷名称', trigger: 'blur' }],
      subject: [{ required: true, message: '请选择课程', trigger: 'change' }]
    }

    const typeTagMap: Record<number, { label: string; type: any }> = {
      1: { label: '单选', type: 'primary' },
      2: { label: '多选', type: 'warning' },
      3: { label: '判断', type: 'success' },
      4: { label: '填空', type: 'info' },
      5: { label: '简答', type: 'danger' }
    }

    const totalScore = computed(() =>
      selectedScores.value.reduce((s, v) => s + (v || 0), 0)
    )

    const geneticTotalScore = computed(() => {
      let t = 0
      for (const [type, count] of Object.entries(geneticForm.typeRequirements)) {
        t += (count || 0) * (geneticForm.scorePerType[Number(type)] || 0)
      }
      return t
    })

    const typeDistRows = computed(() => {
      if (!qualityData.value?.typeDistribution) return []
      const totalCount = Object.values(qualityData.value.typeDistribution).reduce((s: number, v: any) => s + Number(v || 0), 0)
      return Object.entries(qualityData.value.typeDistribution).map(([type, count]) => {
        const t = Number(type)
        const c = Number(count)
        const score = Number(qualityData.value?.typeScoreDistribution?.[t] || 0)
        return {
          label: typeTagMap[t]?.label || `类型${t}`,
          count: c,
          score,
          rate: totalCount > 0 ? `${((c / totalCount) * 100).toFixed(1)}%` : '0%'
        }
      })
    })

    const difficultyRows = computed(() => {
      if (!qualityData.value?.difficultyDistribution) return []
      const totalCount = Object.values(qualityData.value.difficultyDistribution).reduce((s: number, v: any) => s + Number(v || 0), 0)
      return Object.entries(qualityData.value.difficultyDistribution).map(([diff, count]) => {
        const d = Number(diff)
        const c = Number(count)
        return {
          label: ['','容易','中等','困难'][d] || `难度${d}`,
          count: c,
          rate: totalCount > 0 ? `${((c / totalCount) * 100).toFixed(1)}%` : '0%'
        }
      })
    })

    const loadData = async () => {
      loading.value = true
      try {
        const res = await paperApi.page(query)
        papers.value = res.data?.records || []
        total.value = res.data?.total || 0
      } catch (e) {
        ElMessage.error('加载失败')
      } finally {
        loading.value = false
      }
    }

    const loadSubjects = async () => {
      try {
        const res = await questionApi.listSubjects()
        subjects.value = res.data || []
      } catch {}
    }

    const loadKnowledgePoints = async () => {
      try {
        const res = await knowledgePointApi.list()
        knowledgePoints.value = (res.data || []).filter(kp => kp.status === 1)
      } catch {}
    }

    const qKnowledgePoints = computed(() => {
      if (!qSubject.value) return knowledgePoints.value
      return knowledgePoints.value.filter(kp => kp.subject === qSubject.value)
    })

    const geneticKnowledgePoints = computed(() => {
      if (!geneticForm.subject) return []
      return knowledgePoints.value.filter(kp => kp.subject === geneticForm.subject)
    })

    const onQSubjectChange = () => {
      qKnowledgePointId.value = undefined
    }

    const onGeneticSubjectChange = () => {
      geneticForm.knowledgePoints = []
    }

    const searchQuestions = async () => {
      try {
        const res = await questionApi.page({
          current: 1, size: 100,
          keyword: qSearch.value || undefined,
          subject: qSubject.value || undefined,
          knowledgePointId: qKnowledgePointId.value,
          type: qType.value
        })
        questionPool.value = res.data?.records || []
      } catch {
        ElMessage.error('搜索失败')
      }
    }

    const addQuestion = (row: any) => {
      if (selectedQuestions.value.find(q => q.id === row.id)) {
        ElMessage.warning('该题已添加')
        return
      }
      selectedQuestions.value.push(row)
      selectedScores.value.push(row.score || 5)
    }

    const removeQuestion = (index: number) => {
      selectedQuestions.value.splice(index, 1)
      selectedScores.value.splice(index, 1)
    }

    const openCreateDialog = () => {
      editingId.value = null
      Object.assign(paperForm, { title: '', subject: '', duration: 90 })
      selectedQuestions.value = []
      selectedScores.value = []
      questionPool.value = []
      createDialog.value = true
    }

    const editPaper = async (row: any) => {
      editingId.value = row.id
      try {
        const res = await paperApi.getById(row.id)
        const paper = res.data
        Object.assign(paperForm, { title: paper.title, subject: paper.subject, duration: paper.duration })
        selectedQuestions.value = (paper.questions || []).map((pq: any) => pq.question).filter(Boolean)
        selectedScores.value = (paper.questions || []).map((pq: any) => pq.score || 5)
        createDialog.value = true
      } catch {
        ElMessage.error('加载试卷详情失败')
      }
    }

    const submitPaper = async () => {
      try {
        await paperFormRef.value.validate()
      } catch { return }
      if (selectedQuestions.value.length === 0) {
        ElMessage.warning('请至少选择一道题目')
        return
      }
      submitting.value = true
      try {
        const questions = selectedQuestions.value.map((q, i) => ({
          questionId: q.id,
          score: selectedScores.value[i] || 5,
          sortOrder: i + 1
        }))
        const payload = { ...paperForm, questions }
        if (editingId.value) {
          await paperApi.update(editingId.value, payload)
          ElMessage.success('修改成功')
        } else {
          await paperApi.create(payload)
          ElMessage.success('创建成功')
        }
        createDialog.value = false
        loadData()
      } catch {
        ElMessage.error('保存失败')
      } finally {
        submitting.value = false
      }
    }

    const openGeneticDialog = () => {
      Object.assign(geneticForm, { title: '', subject: '', duration: 90, targetDifficulty: 2, knowledgePoints: [] })
      geneticDialog.value = true
    }

    const submitGenetic = async () => {
      try {
        await geneticFormRef.value.validate()
      } catch { return }
      const hasAny = Object.values(geneticForm.typeRequirements).some(v => v > 0)
      if (!hasAny) {
        ElMessage.warning('请至少配置一种题型的数量')
        return
      }
      geneticLoading.value = true
      try {
        await paperApi.genetic({
          title: geneticForm.title,
          subject: geneticForm.subject,
          duration: geneticForm.duration,
          targetDifficulty: geneticForm.targetDifficulty,
          knowledgePoints: [...(geneticForm.knowledgePoints || [])],
          typeRequirements: { ...geneticForm.typeRequirements },
          scorePerType: { ...geneticForm.scorePerType }
        })
        ElMessage.success('智能组卷成功！')
        geneticDialog.value = false
        loadData()
      } catch (e: any) {
        ElMessage.error(e?.response?.data?.message || '组卷失败，请检查题库是否满足需求')
      } finally {
        geneticLoading.value = false
      }
    }

    const publishPaper = async (row: any) => {
      try {
        await ElMessageBox.confirm(`确认发布《${row.title}》？发布后不可修改。`, '发布确认', { type: 'warning' })
        await paperApi.publish(row.id)
        ElMessage.success('发布成功')
        loadData()
      } catch {}
    }

    const deletePaper = async (row: any) => {
      try {
        await ElMessageBox.confirm(`确认删除《${row.title}》？`, '删除确认', { type: 'error' })
        await paperApi.delete(row.id)
        ElMessage.success('删除成功')
        loadData()
      } catch {}
    }

    const previewPaper = async (row: any) => {
      try {
        const res = await paperApi.getById(row.id)
        previewPaperData.value = res.data
        previewDialog.value = true
      } catch {
        ElMessage.error('加载预览失败')
      }
    }

    const exportPaper = async (row: any, includeAnswer = false) => {
      try {
        const blob = await paperApi.export(row.id, includeAnswer)
        const url = window.URL.createObjectURL(blob)
        const link = document.createElement('a')
        link.href = url
        link.download = `${(row.title || `paper-${row.id}`).replace(/[\\\\/:*?"<>|]/g, '_')}${includeAnswer ? '-含答案解析' : '-仅试题'}.doc`
        document.body.appendChild(link)
        link.click()
        document.body.removeChild(link)
        window.URL.revokeObjectURL(url)
      } catch {
        ElMessage.error('导出失败')
      }
    }

    const viewQuality = async (row: any) => {
      try {
        const res = await paperApi.qualityReport(row.id)
        qualityData.value = res.data
        qualityDialog.value = true
      } catch {
        ElMessage.error('加载质量报告失败')
      }
    }

    const openReplaceDialog = async (row: any) => {
      try {
        const res = await paperApi.getById(row.id)
        replacePaperData.value = res.data
        replaceForm.questionId = undefined
        replaceForm.targetDifficulty = undefined
        replaceDialog.value = true
      } catch {
        ElMessage.error('加载试卷详情失败')
      }
    }

    const onSelectReplaceRow = (row: any) => {
      replaceForm.questionId = row.questionId
      replaceForm.targetDifficulty = row.question?.difficulty
    }

    const submitReplace = async () => {
      if (!replacePaperData.value?.id) return
      if (!replaceForm.questionId) {
        ElMessage.warning('请先选择要替换的题目')
        return
      }
      replaceLoading.value = true
      try {
        await paperApi.replaceQuestion(replacePaperData.value.id, {
          questionId: replaceForm.questionId,
          targetDifficulty: replaceForm.targetDifficulty
        })
        ElMessage.success('换题成功')
        const latest = await paperApi.getById(replacePaperData.value.id)
        replacePaperData.value = latest.data
        loadData()
      } catch (e: any) {
        ElMessage.error(e?.response?.data?.message || '换题失败')
      } finally {
        replaceLoading.value = false
      }
    }

    const parseOptions = (optJson: string) => {
      try {
        const opts = JSON.parse(optJson)
        return Array.isArray(opts) ? opts.map((o: any) => o.content || o) : []
      } catch { return [] }
    }

    const isCorrectOption = (question: any, letter: string) => {
      if (!question?.answer) return false
      return question.answer.toUpperCase().includes(letter)
    }

    onMounted(() => {
      loadData()
      loadSubjects()
      loadKnowledgePoints()
      searchQuestions()
    })

    return {
      loading, submitting, geneticLoading, papers, total, subjects, editingId,
      query, createDialog, geneticDialog, previewDialog, previewPaperData,
      qualityDialog, qualityData, typeDistRows, difficultyRows,
      replaceDialog, replaceLoading, replacePaperData, replaceForm,
      paperFormRef, paperForm, paperRules, selectedQuestions, selectedScores, totalScore,
      qSearch, qSubject, qKnowledgePointId, qKnowledgePoints, onQSubjectChange, qType, questionPool,
      geneticFormRef, geneticForm, geneticRules, typeConfigs, geneticTotalScore, geneticKnowledgePoints, onGeneticSubjectChange,
      typeTagMap,
      loadData, searchQuestions, addQuestion, removeQuestion,
      openCreateDialog, editPaper, submitPaper,
      openGeneticDialog, submitGenetic,
      publishPaper, deletePaper, previewPaper, exportPaper, viewQuality,
      openReplaceDialog, onSelectReplaceRow, submitReplace,
      parseOptions, isCorrectOption
    }
  }
})
</script>

<style scoped lang="scss">
.paper-management {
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
  gap: 12px;
  flex-wrap: wrap;

  .toolbar-left, .toolbar-right {
    display: flex;
    gap: 8px;
    align-items: center;
    flex-wrap: wrap;
  }
}

.table-container {
  background: #fff;
  border-radius: 12px;
  box-shadow: 0 1px 4px rgba(0,0,0,0.06);
  padding: 20px;

  .pagination {
    display: flex;
    justify-content: flex-end;
    margin-top: 16px;
  }
}

.diff-dots {
  display: flex;
  gap: 3px;
  justify-content: center;
  .dot {
    width: 8px; height: 8px; border-radius: 50%;
    background: #e2e8f0;
    &.active { background: #1a56db; }
  }
}

.diff-text {
  font-weight: 600;
  &.diff-1 { color: #10b981; }
  &.diff-2 { color: #f59e0b; }
  &.diff-3 { color: #ef4444; }
}

.toolbar-input { width: 220px; }
.toolbar-select { width: 130px; }

.question-search {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.panel-label {
  font-size: 13px;
  font-weight: 600;
  color: #334155;
  margin-bottom: 8px;
  padding: 4px 8px;
  background: #f8fafc;
  border-radius: 6px;
}

.type-config-row {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 12px;
  .type-label {
    width: 60px;
    font-size: 14px;
    color: #475569;
  }
  .type-inputs {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 13px;
    color: #64748b;
  }
}

.total-preview {
  margin-top: 8px;
  padding: 10px 16px;
  background: #eff6ff;
  border-radius: 8px;
  color: #1e40af;
  font-size: 14px;
  strong { font-size: 18px; }
}

.quality-wrap {
  .quality-score-card {
    background: linear-gradient(135deg, #eff6ff, #f8fafc);
    border: 1px solid #dbeafe;
    border-radius: 12px;
    padding: 16px 20px;
    .score-title { color: #64748b; font-size: 13px; }
    .score-num { font-size: 36px; font-weight: 800; color: #1d4ed8; line-height: 1.2; }
    .score-sub { color: #64748b; font-size: 12px; }
  }
  .quality-kpi {
    background: #f8fafc;
    border-radius: 8px;
    padding: 10px 12px;
    font-size: 13px;
    color: #475569;
  }
}

.preview-content {
  max-height: 70vh;
  overflow-y: auto;
  padding-right: 8px;
}

.preview-title {
  text-align: center;
  font-size: 20px;
  font-weight: 700;
  color: #1e293b;
  margin-bottom: 8px;
}

.preview-meta {
  text-align: center;
  color: #64748b;
  font-size: 13px;
  margin-bottom: 20px;
  padding-bottom: 12px;
  border-bottom: 1px dashed #e2e8f0;
}

.no-questions {
  text-align: center;
  color: #94a3b8;
  padding: 40px;
}

.preview-question {
  margin-bottom: 20px;
  padding: 14px 16px;
  border: 1px solid #e2e8f0;
  border-radius: 8px;

  .q-header {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 8px;
  }
  .q-num { font-weight: 700; color: #1a56db; }
  .q-score { color: #64748b; font-size: 13px; }
  .q-title { font-size: 14px; color: #1e293b; margin-bottom: 10px; line-height: 1.6; }

  .q-options { display: flex; flex-direction: column; gap: 6px; margin-bottom: 8px; }
  .q-option {
    padding: 6px 10px;
    border-radius: 6px;
    font-size: 13px;
    background: #f8fafc;
    &.correct { background: #dcfce7; color: #166534; font-weight: 600; }
  }

  .q-answer {
    font-size: 12px;
    color: #10b981;
    padding: 4px 8px;
    background: #f0fdf4;
    border-radius: 4px;
  }
}

@media (max-width: 768px) {
  .toolbar {
    flex-direction: column;
    align-items: stretch;
    padding: 12px 14px;

    .toolbar-left, .toolbar-right {
      width: 100%;
    }
  }

  .toolbar-input, .toolbar-select { width: 100%; }

  .table-container {
    padding: 12px 8px;
    overflow-x: auto;
  }

  .table-container .pagination {
    justify-content: center;
  }

  .question-search {
    flex-direction: column;
  }
}
</style>
