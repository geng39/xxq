<template>
  <div class="mistake-book">

    <!-- 顶部统计条 -->
    <div class="stats-bar">
      <div class="stat-card" :class="{ active: filterMastery === undefined }" @click="filterMastery = undefined">
        <div class="stat-num total">{{ mistakes.length }}</div>
        <div class="stat-label">全部</div>
      </div>
      <div class="stat-card" :class="{ active: filterMastery === 0 }" @click="filterMastery = 0">
        <div class="stat-num danger">{{ stats.notMastered }}</div>
        <div class="stat-label">未掌握</div>
      </div>
      <div class="stat-card" :class="{ active: filterMastery === 1 }" @click="filterMastery = 1">
        <div class="stat-num warning">{{ stats.fuzzy }}</div>
        <div class="stat-label">模糊</div>
      </div>
      <div class="stat-card" :class="{ active: filterMastery === 2 }" @click="filterMastery = 2">
        <div class="stat-num success">{{ stats.mastered }}</div>
        <div class="stat-label">已掌握</div>
      </div>
    </div>

    <!-- 主体：列表 + 详情 -->
    <div class="main-area">

      <!-- 左侧：列表 -->
      <div class="list-panel">
        <div class="list-toolbar">
          <el-input
            v-model="keyword"
            placeholder="搜索题目…"
            :prefix-icon="Search"
            clearable
            size="small"
            class="search-input"
          />
          <el-select v-model="filterSubject" placeholder="全部学科" clearable size="small" class="subject-select">
            <el-option v-for="s in subjects" :key="s" :label="s" :value="s" />
          </el-select>
          <el-button :icon="Refresh" size="small" circle @click="loadData" :loading="loading" />
        </div>

        <div class="list-body" v-loading="loading">
          <div v-if="filtered.length === 0 && !loading" class="list-empty">
            <el-empty :image-size="80" description="暂无错题 🎉" />
          </div>
          <div
            v-for="(item, idx) in filtered"
            :key="item.id"
            class="list-item"
            :class="{ active: activeItem?.id === item.id, [`mastery-${item.masteryStatus}`]: true }"
            @click="selectItem(idx)"
          >
            <div class="item-status-bar"></div>
            <div class="item-body">
              <div class="item-top">
                <el-tag size="small" :type="typeTagMap[item.question?.type ?? 0]?.type" class="type-tag">
                  {{ typeTagMap[item.question?.type ?? 0]?.label }}
                </el-tag>
                <span class="subject-tag" v-if="item.question?.subject">{{ item.question.subject }}</span>
                <div class="diff-dots">
                  <span v-for="i in 3" :key="i" class="dot" :class="{ active: i <= (item.question?.difficulty || 0) }" />
                </div>
              </div>
              <div class="item-title">{{ item.question?.title }}</div>
              <div class="item-bottom">
                <span class="mastery-badge" :class="`m${item.masteryStatus}`">
                  {{ masteryLabel[item.masteryStatus] }}
                </span>
                <span class="item-index">第 {{ idx + 1 }} 题</span>
              </div>
            </div>
            <el-icon class="item-arrow"><ArrowRight /></el-icon>
          </div>
        </div>
      </div>

      <!-- 右侧：详情 -->
      <div class="detail-panel" :class="{ 'has-item': !!activeItem }">

        <!-- 无选中（桌面端占位） -->
        <div v-if="!activeItem" class="detail-empty">
          <div class="empty-icon">📖</div>
          <p>从左侧选择一道错题<br>查看题目详情与解析</p>
        </div>

        <!-- 详情内容 -->
        <template v-else>

          <!-- 详情顶栏：桌面版 -->
          <div class="detail-header desktop-header">
            <div class="detail-tags">
              <el-tag :type="typeTagMap[activeItem.question?.type ?? 0]?.type">
                {{ typeTagMap[activeItem.question?.type ?? 0]?.label }}
              </el-tag>
              <el-tag type="info" v-if="activeItem.question?.subject">
                {{ activeItem.question.subject }}
              </el-tag>
              <div class="diff-dots large">
                <span v-for="i in 3" :key="i" class="dot" :class="{ active: i <= (activeItem.question?.difficulty || 0) }" />
              </div>
              <span class="progress-text">{{ activeIndex + 1 }} / {{ filtered.length }}</span>
            </div>
            <div class="detail-actions">
              <el-button size="small" :disabled="activeIndex <= 0" :icon="ArrowLeft" @click="goPrev">上一题</el-button>
              <el-button size="small" :disabled="activeIndex >= filtered.length - 1" @click="goNext">下一题<el-icon class="el-icon--right"><ArrowRight /></el-icon></el-button>
              <el-button size="small" type="danger" plain :icon="Delete" @click="deleteMistake(activeItem)">删除</el-button>
            </div>
          </div>

          <!-- 详情顶栏：移动版 -->
          <div class="detail-header mobile-header">
            <button class="nav-btn back-btn" @click="activeIndex = -1">
              <el-icon><ArrowLeft /></el-icon>
              <span>返回</span>
            </button>
            <span class="mobile-progress">{{ activeIndex + 1 }} / {{ filtered.length }}</span>
            <button class="nav-btn delete-btn" @click="deleteMistake(activeItem)">
              <el-icon><Delete /></el-icon>
              <span>删除</span>
            </button>
          </div>

          <!-- 题目正文 -->
          <div class="detail-scroll">
            <!-- 标签（移动端在内容区展示） -->
            <div class="mobile-tags">
              <el-tag size="small" :type="typeTagMap[activeItem.question?.type ?? 0]?.type">
                {{ typeTagMap[activeItem.question?.type ?? 0]?.label }}
              </el-tag>
              <el-tag size="small" type="info" v-if="activeItem.question?.subject">
                {{ activeItem.question.subject }}
              </el-tag>
              <div class="diff-dots">
                <span v-for="i in 3" :key="i" class="dot" :class="{ active: i <= (activeItem.question?.difficulty || 0) }" />
              </div>
            </div>

            <div class="q-title">{{ activeItem.question?.title }}</div>

            <!-- 选项 -->
            <div v-if="activeItem.question?.options" class="options-list">
              <div
                v-for="(opt, i) in parseOptions(activeItem.question.options)"
                :key="i"
                class="option-row"
                :class="{ correct: isCorrect(activeItem.question, String.fromCharCode(65 + i)) }"
              >
                <div class="opt-label">{{ String.fromCharCode(65 + i) }}</div>
                <div class="opt-text">{{ opt }}</div>
                <el-icon v-if="isCorrect(activeItem.question, String.fromCharCode(65 + i))" color="#16a34a" class="check-icon"><CircleCheck /></el-icon>
              </div>
            </div>

            <!-- 正确答案 -->
            <div class="answer-block">
              <span class="answer-label">✅ 正确答案</span>
              <span class="answer-val">{{ activeItem.question?.answer }}</span>
            </div>

            <!-- 解析 -->
            <div v-if="activeItem.question?.explanation" class="explanation-block">
              <div class="exp-label">📖 题目解析</div>
              <div class="exp-text">{{ activeItem.question.explanation }}</div>
            </div>

            <!-- 掌握程度 -->
            <div class="mastery-section">
              <div class="mastery-title">我的掌握程度</div>
              <div class="mastery-options">
                <button
                  v-for="(opt, idx) in masteryOptions"
                  :key="idx"
                  class="mastery-opt"
                  :class="[`m${idx}`, { selected: activeItem.masteryStatus === idx }]"
                  @click="setMastery(activeItem, idx)"
                >
                  <span class="opt-icon">{{ opt.icon }}</span>
                  <span class="opt-name">{{ opt.label }}</span>
                </button>
              </div>
            </div>
          </div>

          <!-- 底部上一题/下一题导航 -->
          <div class="nav-footer">
            <button class="nav-footer-btn" :disabled="activeIndex <= 0" @click="goPrev">
              <el-icon><ArrowLeft /></el-icon> 上一题
            </button>
            <span class="nav-counter">{{ activeIndex + 1 }} / {{ filtered.length }}</span>
            <button class="nav-footer-btn" :disabled="activeIndex >= filtered.length - 1" @click="goNext">
              下一题 <el-icon><ArrowRight /></el-icon>
            </button>
          </div>

        </template>
      </div>

    </div>
  </div>
</template>

<script lang="ts">
import { defineComponent, ref, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Refresh, Search, ArrowRight, ArrowLeft, Delete, CircleCheck } from '@element-plus/icons-vue'
import { aiApi, type MistakeItem } from '@/api/ai'

export default defineComponent({
  name: 'MistakeBook',
  components: { Refresh, Search, ArrowRight, ArrowLeft, Delete, CircleCheck },
  setup() {
    const loading = ref(false)
    const mistakes = ref<MistakeItem[]>([])
    const filterSubject = ref('')
    const filterMastery = ref<number | undefined>()
    const keyword = ref('')
    const activeIndex = ref(-1)

    const typeTagMap: Record<number, { label: string; type: 'primary' | 'success' | 'warning' | 'danger' | 'info' }> = {
      0: { label: '未知', type: 'info' },
      1: { label: '单选', type: 'primary' },
      2: { label: '多选', type: 'warning' },
      3: { label: '判断', type: 'success' },
      4: { label: '填空', type: 'info' },
      5: { label: '简答', type: 'danger' }
    }

    const masteryLabel: Record<number, string> = { 0: '未掌握', 1: '模糊', 2: '已掌握' }
    const masteryOptions = [
      { label: '未掌握', icon: '😓' },
      { label: '模糊',   icon: '🤔' },
      { label: '已掌握', icon: '💪' },
    ]

    const subjects = computed(() => {
      const set = new Set<string>()
      mistakes.value.forEach(m => { if (m.question?.subject) set.add(m.question.subject) })
      return Array.from(set)
    })

    const stats = computed(() => ({
      notMastered: mistakes.value.filter(m => m.masteryStatus === 0).length,
      fuzzy:       mistakes.value.filter(m => m.masteryStatus === 1).length,
      mastered:    mistakes.value.filter(m => m.masteryStatus === 2).length
    }))

    const filtered = computed(() => {
      return mistakes.value.filter(m => {
        if (filterSubject.value && m.question?.subject !== filterSubject.value) return false
        if (filterMastery.value !== undefined && m.masteryStatus !== filterMastery.value) return false
        if (keyword.value && !m.question?.title?.includes(keyword.value)) return false
        return true
      })
    })

    const activeItem = computed(() =>
      activeIndex.value >= 0 && activeIndex.value < filtered.value.length
        ? filtered.value[activeIndex.value]
        : null
    )

    const loadData = async () => {
      loading.value = true
      try {
        const res = await aiApi.listMistakes()
        mistakes.value = res.data || []
      } catch {
        ElMessage.error('加载失败')
      } finally {
        loading.value = false
      }
    }

    const selectItem = (idx: number) => {
      activeIndex.value = idx
    }

    const goPrev = () => {
      if (activeIndex.value > 0) activeIndex.value--
    }

    const goNext = () => {
      if (activeIndex.value < filtered.value.length - 1) activeIndex.value++
    }

    const setMastery = async (item: MistakeItem, status: number) => {
      try {
        await aiApi.updateMastery(item.id, status)
        item.masteryStatus = status
      } catch {
        ElMessage.error('更新失败')
      }
    }

    const deleteMistake = async (item: MistakeItem) => {
      try {
        await ElMessageBox.confirm('确认从错题本中删除这道题？', '删除确认', { type: 'warning' })
        await aiApi.deleteMistake(item.id)
        mistakes.value = mistakes.value.filter(m => m.id !== item.id)
        // 删完后定位到同位置（或前一题）
        const newLen = filtered.value.length
        if (newLen === 0) {
          activeIndex.value = -1
        } else if (activeIndex.value >= newLen) {
          activeIndex.value = newLen - 1
        }
        ElMessage.success('已删除')
      } catch {}
    }

    const parseOptions = (optJson: string) => {
      try {
        const opts = JSON.parse(optJson)
        return Array.isArray(opts) ? opts.map((o: any) => o.value || o.content || o) : []
      } catch { return [] }
    }

    const isCorrect = (question: any, letter: string) =>
      question?.answer?.toUpperCase().includes(letter) || false

    onMounted(loadData)

    return {
      loading, mistakes, filterSubject, filterMastery, keyword,
      activeIndex, activeItem,
      typeTagMap, masteryLabel, masteryOptions, subjects, stats, filtered,
      Refresh, Search, ArrowRight, ArrowLeft, Delete, CircleCheck,
      loadData, selectItem, goPrev, goNext,
      setMastery, deleteMistake, parseOptions, isCorrect
    }
  }
})
</script>

<style scoped lang="scss">
.mistake-book {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

/* ===== 统计条 ===== */
.stats-bar {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 10px;
}

.stat-card {
  background: #fff;
  border-radius: 12px;
  padding: 14px 16px;
  text-align: center;
  border: 1.5px solid #e8edf5;
  box-shadow: 0 1px 3px rgba(0,0,0,0.04);
  cursor: pointer;
  transition: border-color 0.18s, box-shadow 0.18s, transform 0.18s;

  &:hover { border-color: #93c5fd; transform: translateY(-1px); }
  &.active { border-color: #1a56db; box-shadow: 0 0 0 3px rgba(26,86,219,0.1); }
}

.stat-num {
  font-size: 24px; font-weight: 800; line-height: 1.2;
  &.total   { color: #1e293b; }
  &.danger  { color: #ef4444; }
  &.warning { color: #f59e0b; }
  &.success { color: #10b981; }
}
.stat-label { font-size: 12px; color: #94a3b8; margin-top: 3px; }

/* ===== 主体布局 ===== */
.main-area {
  display: flex;
  gap: 14px;
  height: calc(100vh - 260px);
  min-height: 500px;
}

/* ===== 左侧列表 ===== */
.list-panel {
  width: 320px;
  flex-shrink: 0;
  background: #fff;
  border-radius: 12px;
  border: 1px solid #e8edf5;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.list-toolbar {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 12px 12px 10px;
  border-bottom: 1px solid #f1f5f9;
  flex-shrink: 0;

  .search-input { flex: 1; }
  .subject-select { width: 100px; }
}

.list-body {
  flex: 1;
  overflow-y: auto;
  padding: 4px 0;
  &::-webkit-scrollbar { width: 4px; }
  &::-webkit-scrollbar-thumb { background: #e2e8f0; border-radius: 2px; }
}

.list-empty { padding: 40px 16px; }

.list-item {
  display: flex;
  align-items: center;
  padding: 11px 12px 11px 0;
  cursor: pointer;
  transition: background 0.14s;
  border-bottom: 1px solid #f8fafc;

  &:hover { background: #f8faff; }
  &.active { background: #eff6ff; }

  &.mastery-0 .item-status-bar { background: #ef4444; }
  &.mastery-1 .item-status-bar { background: #f59e0b; }
  &.mastery-2 .item-status-bar { background: #10b981; }
}

.item-status-bar {
  width: 3px;
  align-self: stretch;
  border-radius: 0 2px 2px 0;
  flex-shrink: 0;
  margin-right: 11px;
}

.item-body { flex: 1; min-width: 0; }

.item-top {
  display: flex;
  align-items: center;
  gap: 5px;
  margin-bottom: 5px;
}

.type-tag { flex-shrink: 0; }

.subject-tag {
  font-size: 11px; color: #64748b;
  background: #f1f5f9;
  padding: 1px 6px; border-radius: 10px;
  white-space: nowrap; overflow: hidden; text-overflow: ellipsis;
  max-width: 70px;
}

.diff-dots {
  display: flex; gap: 3px; margin-left: auto; flex-shrink: 0;
  .dot {
    width: 6px; height: 6px; border-radius: 50%;
    background: #e2e8f0;
    &.active { background: #1a56db; }
  }
  &.large .dot { width: 9px; height: 9px; }
}

.item-title {
  font-size: 13px; color: #334155; line-height: 1.5;
  overflow: hidden;
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
  margin-bottom: 6px;
}

.item-bottom { display: flex; align-items: center; gap: 6px; }

.mastery-badge {
  font-size: 11px; padding: 2px 7px; border-radius: 10px; font-weight: 500;
  &.m0 { background: #fef2f2; color: #dc2626; }
  &.m1 { background: #fffbeb; color: #d97706; }
  &.m2 { background: #f0fdf4; color: #16a34a; }
}

.item-index { font-size: 11px; color: #cbd5e1; margin-left: auto; }

.item-arrow { color: #cbd5e1; font-size: 12px; flex-shrink: 0; margin-left: 6px; }

/* ===== 右侧详情 ===== */
.detail-panel {
  flex: 1;
  min-width: 0;
  background: #fff;
  border-radius: 12px;
  border: 1px solid #e8edf5;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.detail-empty {
  flex: 1; display: flex; flex-direction: column;
  align-items: center; justify-content: center;
  color: #94a3b8; gap: 12px;
  .empty-icon { font-size: 48px; }
  p { font-size: 14px; line-height: 1.8; text-align: center; margin: 0; }
}

/* 桌面顶栏 */
.desktop-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 20px;
  border-bottom: 1px solid #f1f5f9;
  flex-shrink: 0;
  gap: 12px;
  flex-wrap: wrap;

  .detail-tags { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
  .detail-actions { display: flex; align-items: center; gap: 6px; }
}

.progress-text { font-size: 12px; color: #94a3b8; margin-left: 4px; }

/* 移动顶栏 */
.mobile-header {
  display: none;
  align-items: center;
  justify-content: space-between;
  padding: 0 4px;
  height: 52px;
  border-bottom: 1px solid #f1f5f9;
  flex-shrink: 0;
  background: #fff;
}

.nav-btn {
  display: flex; align-items: center; gap: 5px;
  padding: 8px 12px; border: none; background: transparent;
  border-radius: 8px; cursor: pointer; font-size: 14px;
  font-family: inherit; font-weight: 500;
  transition: background 0.15s;

  .el-icon { font-size: 16px; }
}

.back-btn {
  color: #1a56db;
  &:hover { background: #eff6ff; }
}

.delete-btn {
  color: #ef4444;
  &:hover { background: #fef2f2; }
}

.mobile-progress {
  font-size: 13px; color: #94a3b8; font-weight: 500;
}

/* 移动端内容区标签（桌面隐藏） */
.mobile-tags { display: none; }

/* 内容滚动区 */
.detail-scroll {
  flex: 1;
  overflow-y: auto;
  padding: 20px 24px 16px;
  display: flex;
  flex-direction: column;
  gap: 16px;
  &::-webkit-scrollbar { width: 5px; }
  &::-webkit-scrollbar-thumb { background: #e2e8f0; border-radius: 3px; }
}

.q-title {
  font-size: 16px; font-weight: 600; color: #1e293b; line-height: 1.75;
}

/* 选项 */
.options-list { display: flex; flex-direction: column; gap: 8px; }

.option-row {
  display: flex; align-items: center; gap: 10px;
  padding: 10px 14px;
  background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px;
  font-size: 14px; color: #475569;

  &.correct { background: #f0fdf4; border-color: #86efac; color: #166534; font-weight: 600; }

  .opt-label {
    width: 26px; height: 26px; border-radius: 50%;
    background: #e2e8f0; flex-shrink: 0;
    display: flex; align-items: center; justify-content: center;
    font-size: 12px; font-weight: 700; color: #475569;
  }
  &.correct .opt-label { background: #bbf7d0; color: #15803d; }
  .opt-text { flex: 1; line-height: 1.5; }
  .check-icon { flex-shrink: 0; font-size: 16px; }
}

/* 答案 */
.answer-block {
  display: flex; align-items: center; gap: 10px;
  padding: 12px 16px; background: #f0fdf4;
  border-radius: 8px; border: 1px solid #bbf7d0;
  .answer-label { font-size: 13px; color: #64748b; font-weight: 600; }
  .answer-val { font-size: 15px; color: #16a34a; font-weight: 700; }
}

/* 解析 */
.explanation-block {
  background: #fffbeb; border: 1px solid #fde68a; border-radius: 8px; padding: 14px 16px;
  .exp-label { font-size: 13px; font-weight: 700; color: #92400e; margin-bottom: 8px; }
  .exp-text { font-size: 14px; color: #78350f; line-height: 1.75; }
}

/* 掌握程度 */
.mastery-section { border-top: 1px solid #f1f5f9; padding-top: 16px; }

.mastery-title {
  font-size: 12px; font-weight: 600; color: #94a3b8;
  margin-bottom: 10px; text-transform: uppercase; letter-spacing: 0.5px;
}

.mastery-options { display: flex; gap: 10px; }

.mastery-opt {
  flex: 1; display: flex; flex-direction: column; align-items: center; gap: 5px;
  padding: 12px 8px; border: 1.5px solid #e2e8f0; border-radius: 10px;
  background: #f8fafc; cursor: pointer; font-family: inherit; transition: all 0.15s;

  &:hover { border-color: #93c5fd; background: #eff6ff; }
  .opt-icon { font-size: 20px; }
  .opt-name { font-size: 12px; font-weight: 600; color: #475569; }

  &.m0.selected { border-color: #ef4444; background: #fef2f2; .opt-name { color: #dc2626; } }
  &.m1.selected { border-color: #f59e0b; background: #fffbeb; .opt-name { color: #d97706; } }
  &.m2.selected { border-color: #10b981; background: #f0fdf4; .opt-name { color: #059669; } }
}

/* ===== 底部导航 ===== */
.nav-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 20px;
  border-top: 1px solid #f1f5f9;
  flex-shrink: 0;
  background: #fafbff;
}

.nav-footer-btn {
  display: flex; align-items: center; gap: 6px;
  padding: 8px 16px; border: 1px solid #e2e8f0; border-radius: 8px;
  background: #fff; cursor: pointer; font-size: 13px;
  font-family: inherit; font-weight: 500; color: #475569;
  transition: all 0.15s;

  .el-icon { font-size: 14px; }
  &:hover:not(:disabled) { border-color: #1a56db; color: #1a56db; background: #eff6ff; }
  &:disabled { opacity: 0.35; cursor: not-allowed; }
}

.nav-counter { font-size: 13px; color: #94a3b8; }

/* ===== 移动端 ===== */
@media (max-width: 768px) {
  .stats-bar { grid-template-columns: repeat(2, 1fr); }

  .main-area {
    flex-direction: column;
    height: auto;
    min-height: unset;
  }

  .list-panel {
    width: 100%;
    height: 55vh;
  }

  /* 详情在移动端默认隐藏，选中后全屏浮层 */
  .detail-panel {
    display: none;
    &.has-item {
      display: flex;
      position: fixed;
      inset: 0;
      z-index: 150;
      border-radius: 0;
      border: none;
    }
  }

  .desktop-header { display: none; }
  .mobile-header  { display: flex; }
  .mobile-tags    { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }

  .detail-scroll { padding: 14px 16px 10px; }

  .mastery-options { gap: 8px; }

  .nav-footer { padding: 10px 14px; }
  .nav-footer-btn { padding: 8px 12px; font-size: 13px; }
}
</style>
