<template>
  <div class="class-page">
    <div class="layout">

      <!-- ===== 左侧：班级列表 ===== -->
      <div class="class-panel">
        <div class="panel-header">
          <span class="panel-title">班级列表</span>
          <el-button type="primary" :icon="Plus" size="small" @click="openCreateClass">新建</el-button>
        </div>

        <div class="class-list" v-loading="classLoading">
          <div
            v-for="c in classes"
            :key="c.id"
            class="class-item"
            :class="{ active: activeClass?.id === c.id }"
            @click="selectClass(c)"
          >
            <div class="class-item-main">
              <div class="class-name">{{ c.className }}</div>
              <div class="class-meta">
                <span class="code">{{ c.classCode }}</span>
                <span class="dot">·</span>
                <span>{{ c.grade || '未设年级' }}</span>
              </div>
            </div>
            <div class="class-item-right">
              <el-badge :value="c.studentCount" type="primary" class="count-badge" />
              <el-dropdown trigger="click" @command="(cmd: string) => onClassCmd(cmd, c)" @click.stop>
                <el-icon class="more-icon"><MoreFilled /></el-icon>
                <template #dropdown>
                  <el-dropdown-menu>
                    <el-dropdown-item command="edit">编辑</el-dropdown-item>
                    <el-dropdown-item command="delete" divided style="color:#ef4444">删除</el-dropdown-item>
                  </el-dropdown-menu>
                </template>
              </el-dropdown>
            </div>
          </div>

          <div v-if="classes.length === 0 && !classLoading" class="empty-class">
            <el-empty description="暂无班级" :image-size="60">
              <el-button type="primary" size="small" @click="openCreateClass">新建班级</el-button>
            </el-empty>
          </div>
        </div>
      </div>

      <!-- ===== 右侧：学生列表 ===== -->
      <div class="student-panel">
        <template v-if="activeClass">
          <div class="panel-header">
            <div class="header-left">
              <span class="panel-title">{{ activeClass.className }}</span>
              <el-tag size="small" type="info" style="margin-left:8px">{{ students.length }} 人</el-tag>
              <span v-if="activeClass.description" class="class-desc">{{ activeClass.description }}</span>
            </div>
            <div class="header-actions">
              <el-button :icon="Download" size="small" @click="downloadTpl">下载模板</el-button>
              <el-button type="success" :icon="Upload" size="small" @click="openImport">Excel导入</el-button>
              <el-button type="primary" :icon="UserFilled" size="small" @click="openAddStudents">添加学生</el-button>
            </div>
          </div>

          <!-- 搜索 -->
          <el-input
            v-model="studentKeyword"
            :prefix-icon="Search"
            placeholder="搜索姓名或用户名…"
            clearable
            style="margin-bottom:12px"
          />

          <el-table :data="filteredStudents" v-loading="studentLoading" stripe border>
            <el-table-column type="index" label="#" width="50" />
            <el-table-column label="用户ID" prop="id" width="90" />
            <el-table-column label="用户名" prop="username" width="130" />
            <el-table-column label="姓名" prop="realName" min-width="120" />
            <el-table-column label="邮箱" prop="email" min-width="180" show-overflow-tooltip />
            <el-table-column label="状态" width="80" align="center">
              <template #default="{ row }">
                <el-tag :type="row.status === 1 ? 'success' : 'danger'" size="small">
                  {{ row.status === 1 ? '正常' : '停用' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="80" fixed="right">
              <template #default="{ row }">
                <el-button link type="danger" size="small" @click="removeStudent(row)">移除</el-button>
              </template>
            </el-table-column>
          </el-table>
        </template>

        <div v-else class="no-class">
          <el-empty description="请从左侧选择班级" :image-size="120" />
        </div>
      </div>
    </div>

    <!-- ===== 新建/编辑班级 ===== -->
    <el-dialog v-model="classDialog" :title="editingClass ? '编辑班级' : '新建班级'" width="480px" destroy-on-close>
      <el-form ref="classFormRef" :model="classForm" :rules="classRules" label-width="90px">
        <el-form-item label="班级名称" prop="className">
          <el-input v-model="classForm.className" placeholder="如：2024级计算机1班" maxlength="50" />
        </el-form-item>
        <el-form-item label="班级代码">
          <el-input v-model="classForm.classCode" placeholder="不填则自动生成" maxlength="20" />
        </el-form-item>
        <el-form-item label="年级">
          <el-input v-model="classForm.grade" placeholder="如：2024级" maxlength="20" />
        </el-form-item>
        <el-form-item label="描述">
          <el-input v-model="classForm.description" type="textarea" :rows="2" placeholder="可选" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="classDialog = false">取消</el-button>
        <el-button type="primary" :loading="classSubmitting" @click="submitClass">保存</el-button>
      </template>
    </el-dialog>

    <!-- ===== 添加学生（按用户ID） ===== -->
    <el-dialog v-model="addDialog" title="添加学生" width="520px" destroy-on-close>
      <div class="add-hint">
        <el-icon><InfoFilled /></el-icon>
        输入学生的「用户ID」，多个用逗号或换行分隔。仅 STUDENT 角色的用户可以被添加。
      </div>
      <el-input
        v-model="addIdsText"
        type="textarea"
        :rows="5"
        placeholder="例如：3, 4, 5 或每行一个ID"
        style="margin-top:12px"
      />
      <div v-if="addResult" class="add-result">
        <el-alert :title="addResult" type="success" :closable="false" />
      </div>
      <template #footer>
        <el-button @click="addDialog = false">关闭</el-button>
        <el-button type="primary" :loading="addSubmitting" @click="submitAddStudents">添加</el-button>
      </template>
    </el-dialog>

    <!-- ===== Excel 导入 ===== -->
    <el-dialog v-model="importDialog" title="Excel 批量导入学生" width="480px" destroy-on-close>
      <div class="import-tip">
        <p>请先下载模板，按格式填写后上传。</p>
        <p>• 第一列填写「用户ID」（必填）</p>
        <p>• 第二列为用户名，仅供参考，不会被导入</p>
        <p>• 非 STUDENT 角色或不存在的 ID 会自动跳过</p>
      </div>
      <el-upload
        ref="uploadRef"
        :auto-upload="false"
        :limit="1"
        accept=".xlsx,.xls"
        :on-change="onFileChange"
        drag
        style="margin-top:12px"
      >
        <el-icon class="el-icon--upload"><Upload /></el-icon>
        <div class="el-upload__text">拖拽文件至此或 <em>点击上传</em></div>
        <template #tip>
          <div class="el-upload__tip">支持 .xlsx / .xls 格式</div>
        </template>
      </el-upload>
      <template #footer>
        <el-button @click="importDialog = false">取消</el-button>
        <el-button type="success" :loading="importLoading" :disabled="!importFile" @click="submitImport">
          开始导入
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox, type FormInstance } from 'element-plus'
import {
  Download, InfoFilled, MoreFilled, Plus, Search, Upload, UserFilled
} from '@element-plus/icons-vue'
import { classApi, type ClassStudent, type EduClass } from '@/api/classApi'

// ===== 班级列表 =====
const classLoading = ref(false)
const classes = ref<EduClass[]>([])
const activeClass = ref<EduClass | null>(null)

async function loadClasses() {
  classLoading.value = true
  try {
    const res = await classApi.list()
    classes.value = res.data || []
  } finally {
    classLoading.value = false
  }
}

function selectClass(c: EduClass) {
  activeClass.value = c
  loadStudents(c.id)
}

// ===== 班级 CRUD =====
const classDialog = ref(false)
const classSubmitting = ref(false)
const classFormRef = ref<FormInstance>()
const editingClass = ref<EduClass | null>(null)
const classForm = reactive({ className: '', classCode: '', grade: '', description: '' })
const classRules = {
  className: [{ required: true, message: '请输入班级名称', trigger: 'blur' }]
}

function openCreateClass() {
  editingClass.value = null
  Object.assign(classForm, { className: '', classCode: '', grade: '', description: '' })
  classDialog.value = true
}

function onClassCmd(cmd: string, c: EduClass) {
  if (cmd === 'edit') {
    editingClass.value = c
    Object.assign(classForm, { className: c.className, classCode: c.classCode, grade: c.grade || '', description: c.description || '' })
    classDialog.value = true
  } else if (cmd === 'delete') {
    deleteClass(c)
  }
}

async function deleteClass(c: EduClass) {
  await ElMessageBox.confirm(`确认删除班级「${c.className}」？将同时解除所有学生关联。`, '删除确认', { type: 'warning' })
  await classApi.delete(c.id)
  ElMessage.success('删除成功')
  if (activeClass.value?.id === c.id) {
    activeClass.value = null
    students.value = []
  }
  await loadClasses()
}

async function submitClass() {
  const ok = await classFormRef.value?.validate().catch(() => false)
  if (!ok) return
  classSubmitting.value = true
  try {
    if (editingClass.value) {
      const res = await classApi.update(editingClass.value.id, { ...classForm })
      ElMessage.success('修改成功')
      // 更新本地
      const idx = classes.value.findIndex(c => c.id === editingClass.value!.id)
      if (idx !== -1) classes.value[idx] = { ...classes.value[idx], ...res.data }
      if (activeClass.value?.id === editingClass.value.id) activeClass.value = { ...activeClass.value, ...res.data }
    } else {
      const res = await classApi.create({ ...classForm })
      ElMessage.success('创建成功')
      classes.value.unshift(res.data)
    }
    classDialog.value = false
  } finally {
    classSubmitting.value = false
  }
}

// ===== 学生列表 =====
const studentLoading = ref(false)
const students = ref<ClassStudent[]>([])
const studentKeyword = ref('')

const filteredStudents = computed(() => {
  if (!studentKeyword.value) return students.value
  const kw = studentKeyword.value.toLowerCase()
  return students.value.filter(s =>
    s.username?.toLowerCase().includes(kw) || s.realName?.toLowerCase().includes(kw)
  )
})

async function loadStudents(classId: number) {
  studentLoading.value = true
  try {
    const res = await classApi.getStudents(classId)
    students.value = res.data || []
  } finally {
    studentLoading.value = false
  }
}

async function removeStudent(row: ClassStudent) {
  if (!activeClass.value) return
  await ElMessageBox.confirm(`确认将「${row.realName || row.username}」从班级移除？`, '移除确认', { type: 'warning' })
  await classApi.removeStudent(activeClass.value.id, row.id)
  ElMessage.success('已移除')
  students.value = students.value.filter(s => s.id !== row.id)
  // 更新班级人数
  const cls = classes.value.find(c => c.id === activeClass.value!.id)
  if (cls) cls.studentCount = Math.max(0, cls.studentCount - 1)
  if (activeClass.value) activeClass.value.studentCount = Math.max(0, activeClass.value.studentCount - 1)
}

// ===== 添加学生 =====
const addDialog = ref(false)
const addIdsText = ref('')
const addSubmitting = ref(false)
const addResult = ref('')

function openAddStudents() {
  addIdsText.value = ''
  addResult.value = ''
  addDialog.value = true
}

async function submitAddStudents() {
  const raw = addIdsText.value.replace(/[,，\s\n]+/g, ',').split(',')
  const ids = raw.map(s => parseInt(s.trim())).filter(n => !isNaN(n) && n > 0)
  if (ids.length === 0) {
    ElMessage.warning('请输入有效的用户ID')
    return
  }
  addSubmitting.value = true
  try {
    await classApi.addStudents(activeClass.value!.id, ids)
    addResult.value = `操作成功，请关闭后查看最新名单`
    ElMessage.success('添加成功')
    await loadStudents(activeClass.value!.id)
    await loadClasses()
  } finally {
    addSubmitting.value = false
  }
}

// ===== Excel 导入 =====
const importDialog = ref(false)
const importLoading = ref(false)
const importFile = ref<File | null>(null)
const uploadRef = ref()

function openImport() {
  importFile.value = null
  importDialog.value = true
}

function onFileChange(uploadFile: any) {
  importFile.value = uploadFile.raw
}

async function submitImport() {
  if (!importFile.value || !activeClass.value) return
  importLoading.value = true
  try {
    const res = await classApi.importStudents(activeClass.value.id, importFile.value)
    ElMessage.success(`成功导入 ${res.data} 名学生`)
    importDialog.value = false
    await loadStudents(activeClass.value.id)
    await loadClasses()
  } finally {
    importLoading.value = false
  }
}

// ===== 下载模板 =====
async function downloadTpl() {
  const blob = await classApi.downloadTemplate() as unknown as Blob
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url
  a.download = 'student_import_template.xlsx'
  a.click()
  URL.revokeObjectURL(url)
}

onMounted(loadClasses)
</script>

<style scoped>
.class-page { height: 100%; }

.layout {
  display: flex;
  gap: 16px;
  height: 100%;
  align-items: flex-start;
}

@media (max-width: 768px) {
  .layout {
    flex-direction: column;
    height: auto;
  }

  .class-panel {
    width: 100% !important;
    flex-shrink: 1;
  }

  .student-panel {
    width: 100%;
  }

  .header-actions {
    flex-wrap: wrap;
    gap: 6px;
  }

  .no-class {
    min-height: 180px;
  }
}

/* 左侧班级面板 */
.class-panel {
  width: 240px;
  flex-shrink: 0;
  background: #fff;
  border-radius: 10px;
  border: 1px solid #e5e7eb;
  overflow: hidden;
}

.panel-header {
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

.class-list { padding: 4px 0; }

.class-item {
  display: flex;
  align-items: center;
  padding: 10px 14px;
  cursor: pointer;
  transition: background 0.15s;
  gap: 8px;
}
.class-item:hover { background: #f5f7ff; }
.class-item.active { background: #eff6ff; }

.class-item-main { flex: 1; min-width: 0; }
.class-name {
  font-size: 13px;
  font-weight: 500;
  color: #1e293b;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}
.class-meta {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 11px;
  color: #94a3b8;
  margin-top: 2px;
}
.dot { color: #cbd5e1; }

.class-item-right { display: flex; align-items: center; gap: 6px; }
.count-badge { flex-shrink: 0; }
.more-icon {
  font-size: 16px;
  color: #94a3b8;
  cursor: pointer;
  padding: 2px;
  border-radius: 4px;
}
.more-icon:hover { background: #e2e8f0; color: #475569; }

.empty-class { padding: 24px 14px; }

/* 右侧学生面板 */
.student-panel {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.header-left {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 8px;
}
.class-desc { font-size: 12px; color: #94a3b8; }

.header-actions { display: flex; gap: 8px; }

.no-class {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fff;
  border-radius: 10px;
  border: 1px dashed #e5e7eb;
  min-height: 400px;
}

/* 添加学生弹窗 */
.add-hint {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  background: #eff6ff;
  border: 1px solid #bfdbfe;
  border-radius: 8px;
  padding: 10px 14px;
  font-size: 13px;
  color: #1d4ed8;
}
.add-result { margin-top: 12px; }

/* 导入提示 */
.import-tip {
  background: #f8faff;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  padding: 12px 16px;
  font-size: 13px;
  color: #475569;
  line-height: 1.8;
}
.import-tip p { margin: 0; }
</style>
