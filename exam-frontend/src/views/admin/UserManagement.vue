<template>
  <div class="page-container">
    <div class="page-header">
      <h2 class="page-title">用户管理</h2>
      <el-button type="primary" :icon="Plus" @click="openCreateDialog">新增用户</el-button>
    </div>

    <!-- Search bar -->
    <div class="search-bar page-card">
      <el-input v-model="keyword" placeholder="搜索用户名/姓名/邮箱" :prefix-icon="Search" style="width: 280px" @keyup.enter="loadUsers" clearable @clear="loadUsers" />
      <el-select v-model="roleFilter" placeholder="角色筛选" style="width: 140px" @change="loadUsers" clearable>
        <el-option label="管理员" value="ADMIN" />
        <el-option label="教师" value="TEACHER" />
        <el-option label="学生" value="STUDENT" />
      </el-select>
      <el-button type="primary" @click="loadUsers" :icon="Search">搜索</el-button>
    </div>

    <!-- Table -->
    <div class="page-card">
      <el-table :data="users" v-loading="loading" stripe>
        <el-table-column type="index" width="55" label="#" />
        <el-table-column prop="username" label="用户名" width="120" />
        <el-table-column prop="realName" label="真实姓名" width="120" />
        <el-table-column prop="email" label="邮箱" min-width="160" />
        <el-table-column prop="role" label="角色" width="100">
          <template #default="{ row }">
            <el-tag :type="roleTagType[row.role]" size="small" round>{{ roleLabel[row.role] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="90">
          <template #default="{ row }">
            <el-switch :model-value="row.status === 1" @change="(val: string | number | boolean) => toggleStatus(row, val as boolean)" />
          </template>
        </el-table-column>
        <el-table-column prop="lastLogin" label="最近登录" width="165" />
        <el-table-column prop="createTime" label="注册时间" width="165" />
        <el-table-column label="操作" width="140" fixed="right">
          <template #default="{ row }">
            <el-button text type="primary" size="small" @click="resetPwd(row)">重置密码</el-button>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination">
        <el-pagination
          v-model:current-page="pagination.current"
          v-model:page-size="pagination.size"
          :total="pagination.total"
          :page-sizes="[10, 20, 50]"
          layout="total, sizes, prev, pager, next"
          @change="loadUsers"
        />
      </div>
    </div>

    <!-- 新增用户对话框 -->
    <el-dialog v-model="createDialogVisible" title="新增用户" width="480px" :close-on-click-modal="false" @close="resetCreateForm">
      <el-form ref="createFormRef" :model="createForm" :rules="createRules" label-width="80px">
        <el-form-item label="用户名" prop="username">
          <el-input v-model="createForm.username" placeholder="3-20位字母/数字/下划线" />
        </el-form-item>
        <el-form-item label="密码" prop="password">
          <el-input v-model="createForm.password" type="password" placeholder="至少6位" show-password />
        </el-form-item>
        <el-form-item label="真实姓名" prop="realName">
          <el-input v-model="createForm.realName" placeholder="请输入真实姓名" />
        </el-form-item>
        <el-form-item label="角色" prop="role">
          <el-select v-model="createForm.role" style="width: 100%">
            <el-option label="管理员" value="ADMIN" />
            <el-option label="教师" value="TEACHER" />
            <el-option label="学生" value="STUDENT" />
          </el-select>
        </el-form-item>
        <el-form-item label="邮箱" prop="email">
          <el-input v-model="createForm.email" placeholder="可选" />
        </el-form-item>
        <el-form-item label="手机号" prop="phone">
          <el-input v-model="createForm.phone" placeholder="可选" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="createDialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="createLoading" @click="submitCreate">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { Plus, Search } from '@element-plus/icons-vue'
import { userApi, type UserInfo } from '@/api/user'

const keyword = ref('')
const roleFilter = ref('')
const loading = ref(false)
const users = ref<UserInfo[]>([])
const pagination = reactive({ current: 1, size: 10, total: 0 })

const roleLabel: Record<string, string> = { ADMIN: '管理员', TEACHER: '教师', STUDENT: '学生' }
const roleTagType: Record<string, 'warning' | 'primary' | 'success'> = { ADMIN: 'warning', TEACHER: 'primary', STUDENT: 'success' }

async function loadUsers() {
  loading.value = true
  try {
    const res = await userApi.listUsers({
      current: pagination.current,
      size: pagination.size,
      keyword: keyword.value || undefined,
      role: roleFilter.value || undefined,
    })
    users.value = res.data.records
    pagination.total = res.data.total
  } finally {
    loading.value = false
  }
}

async function toggleStatus(row: UserInfo, val: boolean) {
  await userApi.updateStatus(row.id, val ? 1 : 0)
  row.status = val ? 1 : 0
  ElMessage.success(val ? '已启用' : '已禁用')
}

async function resetPwd(row: UserInfo) {
  const { value } = await ElMessageBox.prompt(`请输入 ${row.username} 的新密码`, '重置密码', {
    confirmButtonText: '确定', cancelButtonText: '取消',
    inputPattern: /^.{6,}$/, inputErrorMessage: '密码至少6位',
  })
  await userApi.resetPassword(row.id, value)
  ElMessage.success('密码已重置')
}

// ========== 新增用户 ==========

const createDialogVisible = ref(false)
const createLoading = ref(false)
const createFormRef = ref<FormInstance>()

const createForm = reactive({
  username: '',
  password: '',
  realName: '',
  role: 'STUDENT',
  email: '',
  phone: '',
})

const createRules: FormRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 20, message: '用户名长度为3-20位', trigger: 'blur' },
    { pattern: /^[a-zA-Z0-9_]+$/, message: '只能包含字母、数字和下划线', trigger: 'blur' },
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码至少6位', trigger: 'blur' },
  ],
  realName: [{ required: true, message: '请输入真实姓名', trigger: 'blur' }],
  role: [{ required: true, message: '请选择角色', trigger: 'change' }],
  email: [{ type: 'email', message: '邮箱格式不正确', trigger: 'blur' }],
}

function openCreateDialog() {
  createDialogVisible.value = true
}

function resetCreateForm() {
  createForm.username = ''
  createForm.password = ''
  createForm.realName = ''
  createForm.role = 'STUDENT'
  createForm.email = ''
  createForm.phone = ''
  createFormRef.value?.clearValidate()
}

async function submitCreate() {
  const valid = await createFormRef.value?.validate().catch(() => false)
  if (!valid) return
  createLoading.value = true
  try {
    await userApi.createUser({
      username: createForm.username,
      password: createForm.password,
      realName: createForm.realName,
      role: createForm.role,
      email: createForm.email || undefined,
      phone: createForm.phone || undefined,
    })
    ElMessage.success('用户创建成功')
    createDialogVisible.value = false
    loadUsers()
  } finally {
    createLoading.value = false
  }
}

onMounted(loadUsers)
</script>

<style scoped lang="scss">
.page-container { display: flex; flex-direction: column; gap: 18px; }
.page-header { display: flex; justify-content: space-between; align-items: center; }
.page-title { font-size: 20px; font-weight: 700; color: #1e293b; }
.page-card { background: #fff; border-radius: 14px; padding: 20px; box-shadow: 0 1px 4px rgba(0,0,0,0.05); border: 1px solid #e2e8f0; }
.search-bar { display: flex; gap: 12px; align-items: center; }
.pagination { margin-top: 16px; display: flex; justify-content: flex-end; }
</style>
