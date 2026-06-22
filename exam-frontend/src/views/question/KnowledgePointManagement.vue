<template>
  <div class="kp-page">
    <div class="layout">
      <!-- 左侧：学科管理 -->
      <div class="subject-panel">
        <div class="subject-header">
          <span class="panel-title">学科</span>
          <el-button :icon="Plus" size="small" type="primary" text @click="openAddSubject">添加</el-button>
        </div>
        <div class="subject-list">
          <div
            class="subject-item"
            :class="{ active: activeSubject === '' }"
            @click="selectSubject('')"
          >
            <el-icon><Grid /></el-icon>
            <span>全部</span>
            <el-badge :value="list.length" class="kp-count" type="info" />
          </div>
          <div
            v-for="s in subjects"
            :key="s"
            class="subject-item"
            :class="{ active: activeSubject === s }"
            @click="selectSubject(s)"
          >
            <el-icon><Collection /></el-icon>
            <span class="subject-name">{{ s }}</span>
            <el-badge :value="countBySubject(s)" class="kp-count" type="primary" />
          </div>
          <div v-if="subjects.length === 0" class="empty-subject">
            暂无学科，点击「添加」
          </div>
        </div>
      </div>

      <!-- 右侧：知识点管理 -->
      <div class="kp-panel">
        <div class="toolbar">
          <span class="panel-title">
            {{ activeSubject ? `「${activeSubject}」的知识点` : '全部知识点' }}
            <el-tag size="small" type="info" style="margin-left:6px">{{ displayList.length }} 个</el-tag>
          </span>
          <el-button type="primary" :icon="Plus" @click="openCreate">新增知识点</el-button>
        </div>

        <el-card shadow="never" class="table-card">
          <el-table :data="displayList" v-loading="loading" stripe>
            <el-table-column prop="subject" label="学科" width="120" />
            <el-table-column prop="name" label="知识点" min-width="200" />
            <el-table-column prop="description" label="描述" min-width="240" show-overflow-tooltip />
            <el-table-column label="状态" width="90" align="center">
              <template #default="{ row }">
                <el-tag :type="row.status === 1 ? 'success' : 'info'" size="small">
                  {{ row.status === 1 ? '启用' : '停用' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="140" fixed="right">
              <template #default="{ row }">
                <el-button link type="primary" size="small" @click="openEdit(row)">编辑</el-button>
                <el-button link type="danger" size="small" @click="remove(row)">删除</el-button>
              </template>
            </el-table-column>
          </el-table>
          <div v-if="displayList.length === 0 && !loading" class="empty-kp">
            <el-empty :description="activeSubject ? `「${activeSubject}」暂无知识点` : '暂无知识点'" :image-size="80">
              <el-button type="primary" @click="openCreate">新增知识点</el-button>
            </el-empty>
          </div>
        </el-card>
      </div>
    </div>

    <!-- 添加学科对话框 -->
    <el-dialog v-model="subjectDialog" title="添加学科" width="400px" destroy-on-close>
      <el-form ref="subjectFormRef" :model="subjectForm" :rules="subjectRules" label-width="80px">
        <el-form-item label="学科名称" prop="name">
          <el-input v-model="subjectForm.name" placeholder="例如：数学、Java、英语" maxlength="50" show-word-limit />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="subjectDialog = false">取消</el-button>
        <el-button type="primary" @click="confirmAddSubject">确定</el-button>
      </template>
    </el-dialog>

    <!-- 新增/编辑知识点对话框 -->
    <el-dialog v-model="dialogVisible" :title="editingId ? '编辑知识点' : '新增知识点'" width="560px" destroy-on-close>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
        <el-form-item label="学科" prop="subject">
          <el-select
            v-model="form.subject"
            filterable
            allow-create
            placeholder="选择或输入学科"
            style="width: 100%"
            @change="onSubjectChange"
          >
            <el-option v-for="s in allSubjects" :key="s" :label="s" :value="s" />
          </el-select>
          <div class="field-hint">可从下拉选择已有学科，也可直接输入新学科名称</div>
        </el-form-item>
        <el-form-item label="知识点" prop="name">
          <el-input v-model="form.name" placeholder="例如：二次函数、多态、现在完成时" />
        </el-form-item>
        <el-form-item label="状态">
          <el-radio-group v-model="form.status">
            <el-radio :value="1">启用</el-radio>
            <el-radio :value="0">停用</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="描述">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="可选，简单描述该知识点" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="submitting" @click="submit">保存</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox, type FormInstance } from 'element-plus'
import { Collection, Grid, Plus } from '@element-plus/icons-vue'
import { knowledgePointApi, type KnowledgePoint } from '@/api/knowledgePoint'

const loading = ref(false)
const submitting = ref(false)
const list = ref<KnowledgePoint[]>([])
const subjects = ref<string[]>([])   // 来自服务端的学科列表
const pendingSubjects = ref<string[]>([])  // 本地新增但还没有KP的学科
const activeSubject = ref('')

// 所有学科（服务端 + 本地新增）
const allSubjects = computed(() => {
  const all = [...subjects.value]
  pendingSubjects.value.forEach(s => { if (!all.includes(s)) all.push(s) })
  return all
})

const displayList = computed(() =>
  activeSubject.value ? list.value.filter(k => k.subject === activeSubject.value) : list.value
)

function countBySubject(s: string) {
  return list.value.filter(k => k.subject === s).length
}

function selectSubject(s: string) {
  activeSubject.value = s
}

// ===== 学科管理 =====
const subjectDialog = ref(false)
const subjectFormRef = ref<FormInstance>()
const subjectForm = reactive({ name: '' })
const subjectRules = {
  name: [
    { required: true, message: '请输入学科名称', trigger: 'blur' },
    { min: 1, max: 50, message: '学科名称长度 1~50 字符', trigger: 'blur' }
  ]
}

function openAddSubject() {
  subjectForm.name = ''
  subjectDialog.value = true
}

async function confirmAddSubject() {
  const ok = await subjectFormRef.value?.validate().catch(() => false)
  if (!ok) return
  const name = subjectForm.name.trim()
  if (allSubjects.value.includes(name)) {
    ElMessage.warning('该学科已存在')
    return
  }
  pendingSubjects.value.push(name)
  subjectDialog.value = false
  ElMessage.success(`学科「${name}」已添加，请在该学科下新增知识点`)
  activeSubject.value = name
  // 自动打开新增知识点弹窗
  openCreate()
}

// ===== 知识点管理 =====
const dialogVisible = ref(false)
const editingId = ref<number | null>(null)
const formRef = ref<FormInstance>()
const form = reactive({ subject: '', name: '', description: '', status: 1 })
const rules = {
  subject: [{ required: true, message: '请选择或输入学科', trigger: 'change' }],
  name: [{ required: true, message: '请输入知识点名称', trigger: 'blur' }]
}

function onSubjectChange(val: string) {
  form.subject = val
}

function openCreate() {
  editingId.value = null
  Object.assign(form, {
    subject: activeSubject.value,
    name: '',
    description: '',
    status: 1
  })
  dialogVisible.value = true
}

function openEdit(row: KnowledgePoint) {
  editingId.value = row.id
  Object.assign(form, {
    subject: row.subject,
    name: row.name,
    description: row.description || '',
    status: row.status ?? 1,
  })
  dialogVisible.value = true
}

async function submit() {
  const ok = await formRef.value?.validate().catch(() => false)
  if (!ok) return
  submitting.value = true
  try {
    if (editingId.value) {
      await knowledgePointApi.update(editingId.value, { ...form })
      ElMessage.success('修改成功')
    } else {
      await knowledgePointApi.create({ ...form })
      ElMessage.success('新增成功')
    }
    dialogVisible.value = false
    // 如果是新学科，从 pending 移除（已持久化）
    const idx = pendingSubjects.value.indexOf(form.subject)
    if (idx !== -1) pendingSubjects.value.splice(idx, 1)
    await loadAll()
  } finally {
    submitting.value = false
  }
}

async function remove(row: KnowledgePoint) {
  await ElMessageBox.confirm(`确认删除知识点「${row.name}」吗？`, '删除确认', { type: 'warning' })
  await knowledgePointApi.delete(row.id)
  ElMessage.success('删除成功')
  await loadAll()
}

async function loadSubjects() {
  const res = await knowledgePointApi.subjects().catch(() => ({ data: [] as string[] }))
  subjects.value = res.data || []
}

async function loadList() {
  loading.value = true
  try {
    const res = await knowledgePointApi.list()
    list.value = res.data || []
  } finally {
    loading.value = false
  }
}

async function loadAll() {
  await Promise.all([loadSubjects(), loadList()])
}

onMounted(loadAll)
</script>

<style scoped>
.kp-page { height: 100%; }

.layout {
  display: flex;
  gap: 16px;
  height: 100%;
  align-items: flex-start;
}

/* 左侧学科面板 */
.subject-panel {
  width: 200px;
  flex-shrink: 0;
  background: #fff;
  border-radius: 10px;
  border: 1px solid #e5e7eb;
  overflow: hidden;
}

.subject-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 14px 10px;
  border-bottom: 1px solid #f0f0f0;
}

.panel-title {
  font-size: 14px;
  font-weight: 600;
  color: #1e293b;
}

.subject-list {
  padding: 6px 0;
}

.subject-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 9px 14px;
  cursor: pointer;
  transition: background 0.15s;
  color: #4b5563;
  font-size: 13px;
  position: relative;
}

.subject-item:hover {
  background: #f5f7ff;
}

.subject-item.active {
  background: #eff6ff;
  color: #2563eb;
  font-weight: 500;
}

.subject-name {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.kp-count {
  margin-left: auto;
}

.empty-subject {
  padding: 24px 14px;
  text-align: center;
  color: #9ca3af;
  font-size: 12px;
}

/* 右侧知识点面板 */
.kp-panel {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 12px;
  min-width: 0;
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.table-card {
  border-radius: 10px;
}

.empty-kp {
  padding: 32px 0;
}

.field-hint {
  font-size: 11px;
  color: #94a3b8;
  margin-top: 4px;
}

@media (max-width: 768px) {
  .layout {
    flex-direction: column;
    height: auto;
  }

  .subject-panel {
    width: 100% !important;
    flex-shrink: 1;
  }

  .subject-list {
    display: flex;
    flex-wrap: wrap;
    padding: 8px;
    gap: 6px;
  }

  .subject-item {
    border: 1px solid #e5e7eb;
    border-radius: 20px;
    padding: 6px 12px;
    width: auto;
  }

  .subject-item.active {
    border-color: #2563eb;
  }

  .kp-panel {
    width: 100%;
  }
}
</style>
