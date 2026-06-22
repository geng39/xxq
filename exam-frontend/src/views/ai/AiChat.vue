<template>
  <div class="ai-chat-page">
    <!-- Mobile backdrop -->
    <div v-if="mobileSessionOpen" class="mobile-backdrop" @click="mobileSessionOpen = false"></div>
    <!-- ===== 左侧会话列表 ===== -->
    <div class="session-panel" :class="{ 'mobile-open': mobileSessionOpen }">
      <div class="panel-header">
        <div class="brand">
          <div class="brand-icon">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none">
              <path d="M12 2a10 10 0 110 20A10 10 0 0112 2z" stroke="currentColor" stroke-width="1.5"/>
              <path d="M8 12h8M12 8l4 4-4 4" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
            </svg>
          </div>
          <span>AI 答疑</span>
        </div>
        <button class="new-btn" @click="newSession" :disabled="creating">
          <svg width="13" height="13" viewBox="0 0 24 24" fill="none">
            <line x1="12" y1="5" x2="12" y2="19" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
            <line x1="5" y1="12" x2="19" y2="12" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
          </svg>
          新对话
        </button>
      </div>

      <!-- 科目快捷入口 -->
      <div class="subject-shortcuts">
        <p class="shortcuts-label">快速提问</p>
        <div class="subject-list">
          <button
            v-for="sub in subjects"
            :key="sub.name"
            class="subject-btn"
            @click="startWithSubject(sub)"
          >
            <span class="sub-emoji">{{ sub.emoji }}</span>
            <span>{{ sub.name }}</span>
          </button>
        </div>
      </div>

      <div class="divider"></div>

      <!-- 历史会话 -->
      <div class="session-list">
        <p v-if="sessions.length === 0" class="empty-tip">
          <svg width="22" height="22" viewBox="0 0 24 24" fill="none"><path d="M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></svg>
          暂无对话记录
        </p>

        <div
          v-for="s in sessions"
          :key="s.id"
          class="session-item"
          :class="{ active: currentSessionId === s.id }"
          @click="loadSession(s.id)"
        >
          <svg class="sess-icon" width="13" height="13" viewBox="0 0 24 24" fill="none">
            <path d="M21 15a2 2 0 01-2 2H7l-4 4V5a2 2 0 012-2h14a2 2 0 012 2z" stroke="currentColor" stroke-width="2"/>
          </svg>
          <div class="sess-info">
            <div class="sess-title">{{ s.title }}</div>
            <div class="sess-time">{{ formatTime(s.createTime) }}</div>
          </div>
          <button class="sess-del" @click.stop="deleteSession(s.id)" title="删除">
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none">
              <line x1="18" y1="6" x2="6" y2="18" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
              <line x1="6" y1="6" x2="18" y2="18" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
            </svg>
          </button>
        </div>
      </div>
    </div>

    <!-- ===== 右侧聊天区 ===== -->
    <div class="chat-panel">

      <!-- Mobile topbar (only on welcome screen) -->
      <div v-if="!currentSessionId" class="mobile-topbar">
        <button class="topbar-btn mobile-sessions-btn" @click="mobileSessionOpen = !mobileSessionOpen" title="会话列表">
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none">
            <line x1="3" y1="6" x2="21" y2="6" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
            <line x1="3" y1="12" x2="21" y2="12" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
            <line x1="3" y1="18" x2="21" y2="18" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
          </svg>
        </button>
        <span style="font-size:13px;font-weight:600;color:#1e293b">AI 答疑助手</span>
      </div>

      <!-- 欢迎页 -->
      <div v-if="!currentSessionId" class="chat-welcome">
        <div class="welcome-orb"></div>
        <div class="welcome-body">
          <div class="welcome-logo">
            <svg width="28" height="28" viewBox="0 0 24 24" fill="none">
              <path d="M12 2a10 10 0 110 20A10 10 0 0112 2z" stroke="white" stroke-width="1.5"/>
              <path d="M8 12h8M12 8l4 4-4 4" stroke="white" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
            </svg>
          </div>
          <h2>AI 智能答疑助手</h2>
          <p>基于大模型，帮你解析题目、理解知识点、分析错误原因<br>支持多轮对话，随时追问</p>

          <div class="capability-row">
            <div v-for="cap in capabilities" :key="cap.text" class="cap-item">
              <span class="cap-icon">{{ cap.icon }}</span>
              <span>{{ cap.text }}</span>
            </div>
          </div>

          <div class="suggest-grid">
            <button
              v-for="q in suggestQuestions"
              :key="q.text"
              class="suggest-card"
              @click="startWithQuestion(q.text)"
            >
              <span class="suggest-emoji">{{ q.emoji }}</span>
              <span class="suggest-text">{{ q.text }}</span>
              <svg class="suggest-arrow" width="14" height="14" viewBox="0 0 24 24" fill="none">
                <path d="M5 12h14M12 5l7 7-7 7" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>
            </button>
          </div>

          <button class="start-btn" @click="newSession" :disabled="creating">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none">
              <line x1="12" y1="5" x2="12" y2="19" stroke="white" stroke-width="2" stroke-linecap="round"/>
              <line x1="5" y1="12" x2="19" y2="12" stroke="white" stroke-width="2" stroke-linecap="round"/>
            </svg>
            开始新对话
          </button>
        </div>
      </div>

      <!-- 对话区 -->
      <template v-else>
        <!-- 顶栏 -->
        <div class="chat-topbar">
          <div class="topbar-left">
            <!-- Mobile: session panel toggle -->
            <button class="topbar-btn mobile-sessions-btn" @click="mobileSessionOpen = !mobileSessionOpen" title="会话列表">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none">
                <line x1="3" y1="6" x2="21" y2="6" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                <line x1="3" y1="12" x2="21" y2="12" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                <line x1="3" y1="18" x2="21" y2="18" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
              </svg>
            </button>
            <div class="ai-dot"></div>
            <span class="topbar-title">{{ currentSession?.title || '新对话' }}</span>
          </div>
          <div class="topbar-actions">
            <button class="topbar-btn" @click="clearAndNew" title="新建对话">
              <svg width="15" height="15" viewBox="0 0 24 24" fill="none">
                <path d="M12 2v4M12 18v4M4.93 4.93l2.83 2.83M16.24 16.24l2.83 2.83M2 12h4M18 12h4M4.93 19.07l2.83-2.83M16.24 7.76l2.83-2.83" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
              </svg>
            </button>
          </div>
        </div>

        <!-- 消息列表 -->
        <div class="messages-area" ref="messagesRef">

          <div v-if="messages.length === 0" class="inline-welcome">
            <div class="ai-chip-sm">AI</div>
            <div class="inline-text">
              你好！有什么问题尽管问我 👋<br>
              我擅长解析题目、讲解知识点和分析错误原因。
            </div>
          </div>

          <template v-for="(msg, idx) in messages" :key="idx">
            <!-- AI消息 -->
            <div v-if="msg.role === 'assistant'" class="msg-row ai-row">
              <div class="msg-avatar ai-av">AI</div>
              <div class="msg-body">
                <div class="bubble ai-bubble">
                  <div class="markdown-body" v-html="renderMarkdown(msg.content)"></div>
                </div>
                <div class="msg-meta">
                  <span class="msg-time">{{ formatTime(msg.createTime) }}</span>
                  <button class="copy-btn" @click="copyMsg(msg.content, idx)" :class="{ done: copiedIdx === idx }">
                    <svg v-if="copiedIdx !== idx" width="11" height="11" viewBox="0 0 24 24" fill="none"><rect x="9" y="9" width="13" height="13" rx="2" stroke="currentColor" stroke-width="2"/><path d="M5 15H4a2 2 0 01-2-2V4a2 2 0 012-2h9a2 2 0 012 2v1" stroke="currentColor" stroke-width="2"/></svg>
                    <svg v-else width="11" height="11" viewBox="0 0 24 24" fill="none"><polyline points="20 6 9 17 4 12" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>
                    {{ copiedIdx === idx ? '已复制' : '复制' }}
                  </button>
                </div>
              </div>
            </div>

            <!-- 用户消息 -->
            <div v-else class="msg-row user-row">
              <div class="msg-body user-body">
                <div class="bubble user-bubble">{{ msg.content }}</div>
                <div class="msg-meta user-meta">
                  <span class="msg-time">{{ formatTime(msg.createTime) }}</span>
                </div>
              </div>
              <div class="msg-avatar user-av">我</div>
            </div>
          </template>

          <!-- 加载中 -->
          <div v-if="responding" class="msg-row ai-row">
            <div class="msg-avatar ai-av">AI</div>
            <div class="msg-body">
              <div class="bubble ai-bubble thinking">
                <span class="dot"></span><span class="dot"></span><span class="dot"></span>
              </div>
            </div>
          </div>
        </div>

        <!-- 快捷提问 chips -->
        <div class="quick-chips">
          <button v-for="q in quickChips" :key="q" class="chip" @click="fillInput(q)" :disabled="responding">
            {{ q }}
          </button>
        </div>

        <!-- 输入区 -->
        <div class="input-area">
          <div class="input-box" :class="{ focused: inputFocused, disabled: responding }">
            <textarea
              ref="inputRef"
              v-model="inputText"
              class="chat-textarea"
              placeholder="输入问题...（Enter 发送，Shift+Enter 换行）"
              @keydown="handleKeydown"
              @focus="inputFocused = true"
              @blur="inputFocused = false"
              @input="autoResize"
              :disabled="responding"
              rows="1"
            ></textarea>
            <div class="input-right">
              <span class="char-count" :class="{ warn: inputText.length > 800 }">
                {{ inputText.length }}/1000
              </span>
              <button
                class="send-btn"
                :class="{ active: inputText.trim() && !responding }"
                :disabled="!inputText.trim() || responding || inputText.length > 1000"
                @click="sendMessage"
              >
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none">
                  <line x1="22" y1="2" x2="11" y2="13" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                  <polygon points="22 2 15 22 11 13 2 9 22 2" stroke="currentColor" stroke-width="2" stroke-linejoin="round"/>
                </svg>
              </button>
            </div>
          </div>
          <p class="input-tip">AI 回答仅供参考，请结合教材核实</p>
        </div>
      </template>
    </div>
  </div>
</template>

<script lang="ts" setup>
import { ref, nextTick, onMounted, computed } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { marked } from 'marked'
import hljs from 'highlight.js/lib/core'
import plaintext from 'highlight.js/lib/languages/plaintext'
import java from 'highlight.js/lib/languages/java'
import javascript from 'highlight.js/lib/languages/javascript'
import typescript from 'highlight.js/lib/languages/typescript'
import json from 'highlight.js/lib/languages/json'
import xml from 'highlight.js/lib/languages/xml'
import bash from 'highlight.js/lib/languages/bash'
import sql from 'highlight.js/lib/languages/sql'
import css from 'highlight.js/lib/languages/css'
import markdown from 'highlight.js/lib/languages/markdown'
import yaml from 'highlight.js/lib/languages/yaml'
import { aiApi, type QaSession, type ChatMessage } from '@/api/ai'

hljs.registerLanguage('plaintext', plaintext)
hljs.registerLanguage('text', plaintext)
hljs.registerLanguage('java', java)
hljs.registerLanguage('javascript', javascript)
hljs.registerLanguage('js', javascript)
hljs.registerLanguage('typescript', typescript)
hljs.registerLanguage('ts', typescript)
hljs.registerLanguage('json', json)
hljs.registerLanguage('xml', xml)
hljs.registerLanguage('html', xml)
hljs.registerLanguage('bash', bash)
hljs.registerLanguage('sh', bash)
hljs.registerLanguage('shell', bash)
hljs.registerLanguage('sql', sql)
hljs.registerLanguage('css', css)
hljs.registerLanguage('markdown', markdown)
hljs.registerLanguage('md', markdown)
hljs.registerLanguage('yaml', yaml)
hljs.registerLanguage('yml', yaml)

// ---- marked 配置 ----
const renderer = new marked.Renderer()
renderer.code = (code: string, infostring?: string) => {
  const lang = (infostring || '').trim().split(/\s+/)[0]
  const language = lang && hljs.getLanguage(lang) ? lang : 'plaintext'
  const highlighted = hljs.highlight(code, { language }).value
  const id = `code-${Math.random().toString(36).slice(2)}`
  return `<div class="code-block">
    <div class="code-header">
      <span class="code-lang">${language}</span>
      <button class="code-copy-btn" onclick="copyCode(this)" data-id="${id}">复制</button>
    </div>
    <pre><code id="${id}" class="hljs language-${language}">${highlighted}</code></pre>
  </div>`
}
marked.setOptions({ renderer, breaks: true, gfm: true })
;(window as any).copyCode = (btn: HTMLButtonElement) => {
  const code = document.getElementById(btn.getAttribute('data-id')!)?.textContent || ''
  navigator.clipboard.writeText(code).then(() => {
    btn.textContent = '已复制 ✓'
    setTimeout(() => { btn.textContent = '复制' }, 2000)
  })
}

// ---- 状态 ----
const mobileSessionOpen = ref(false)
const sessions = ref<QaSession[]>([])
const currentSessionId = ref<number | null>(null)
const messages = ref<ChatMessage[]>([])
const inputText = ref('')
const responding = ref(false)
const creating = ref(false)
const inputFocused = ref(false)
const copiedIdx = ref<number | null>(null)
const messagesRef = ref<HTMLElement | null>(null)
const inputRef = ref<HTMLTextAreaElement | null>(null)

const currentSession = computed(() => sessions.value.find(s => s.id === currentSessionId.value))

// ---- 静态数据 ----
const subjects = [
  { emoji: '☕', name: 'Java', prompt: '我想提问关于Java编程的问题' },
  { emoji: '🌐', name: '计算机网络', prompt: '我想提问关于计算机网络的问题' },
  { emoji: '💻', name: '操作系统', prompt: '我想提问关于操作系统的问题' },
  { emoji: '📊', name: '数据结构', prompt: '我想提问关于数据结构与算法的问题' },
]

const capabilities = [
  { icon: '🧩', text: '题目解析' },
  { icon: '📖', text: '知识讲解' },
  { icon: '🔍', text: '错误分析' },
  { icon: '💡', text: '学习建议' },
]

const suggestQuestions = [
  { emoji: '🎯', text: '如何分析选择题的干扰项？' },
  { emoji: '📐', text: 'TCP三次握手的过程是什么？' },
  { emoji: '🔢', text: '快速排序和归并排序哪个更快？' },
  { emoji: '⚡', text: '进程和线程有什么区别？' },
]

const quickChips = [
  '帮我解析这道题',
  '这个知识点怎么理解？',
  '为什么我的答案是错的？',
  '举个例子说明',
  '和上一个知识点有什么联系？',
]

// ---- 工具函数 ----
const formatTime = (t?: string) => {
  if (!t) return ''
  const date = new Date(t)
  const diff = Date.now() - date.getTime()
  if (diff < 60000) return '刚刚'
  if (diff < 3600000) return `${Math.floor(diff / 60000)}分钟前`
  if (diff < 86400000) return `${Math.floor(diff / 3600000)}小时前`
  return t.replace('T', ' ').substring(0, 16)
}

const renderMarkdown = (content: string) => marked(content) as string

const scrollToBottom = (smooth = false) => {
  nextTick(() => {
    messagesRef.value?.scrollTo({ top: messagesRef.value.scrollHeight, behavior: smooth ? 'smooth' : 'auto' })
  })
}

const autoResize = () => {
  const el = inputRef.value
  if (!el) return
  el.style.height = 'auto'
  el.style.height = Math.min(el.scrollHeight, 160) + 'px'
}

const handleKeydown = (e: KeyboardEvent) => {
  if (e.key === 'Enter' && !e.shiftKey) {
    e.preventDefault()
    sendMessage()
  }
}

const fillInput = (text: string) => {
  inputText.value = text
  nextTick(() => {
    autoResize()
    inputRef.value?.focus()
  })
}

// ---- 流式打字效果 ----
const streamText = async (msgRef: ChatMessage, fullContent: string) => {
  const len = fullContent.length
  let i = 0
  msgRef.content = ''
  while (i < len) {
    const batch = Math.min(6, len - i)
    msgRef.content += fullContent.slice(i, i + batch)
    i += batch
    if (i % 60 === 0) scrollToBottom()
    await new Promise(r => setTimeout(r, 16))
  }
  msgRef.content = fullContent
  scrollToBottom(true)
}

// ---- 复制 ----
const copyMsg = (content: string, idx: number) => {
  navigator.clipboard.writeText(content).then(() => {
    copiedIdx.value = idx
    setTimeout(() => { copiedIdx.value = null }, 2000)
  })
}

// ---- 会话操作 ----
const loadSessions = async () => {
  try {
    const res = await aiApi.listSessions()
    sessions.value = (res.data || []) as QaSession[]
  } catch {}
}

const loadSession = async (id: number) => {
  if (currentSessionId.value === id) { mobileSessionOpen.value = false; return }
  currentSessionId.value = id
  mobileSessionOpen.value = false
  try {
    const res = await aiApi.getSession(id)
    messages.value = (res.data as any)?.messages || []
    scrollToBottom()
  } catch {
    ElMessage.error('加载会话失败')
  }
}

const newSession = async () => {
  creating.value = true
  try {
    const res = await aiApi.createSession({ title: '新对话' })
    const session = res.data as any
    sessions.value.unshift({ ...session, messages: undefined })
    currentSessionId.value = session.id
    messages.value = []
    nextTick(() => inputRef.value?.focus())
  } catch {
    ElMessage.error('创建会话失败')
  } finally {
    creating.value = false
  }
}

const deleteSession = async (id: number) => {
  try {
    await ElMessageBox.confirm('确认删除该对话？', '提示', {
      confirmButtonText: '删除', cancelButtonText: '取消', type: 'warning',
    })
    sessions.value = sessions.value.filter(s => s.id !== id)
    if (currentSessionId.value === id) {
      currentSessionId.value = null
      messages.value = []
    }
  } catch {}
}

const clearAndNew = () => {
  currentSessionId.value = null
  messages.value = []
  newSession()
}

const startWithQuestion = async (q: string) => {
  await newSession()
  inputText.value = q
  nextTick(() => { autoResize(); sendMessage() })
}

const startWithSubject = async (sub: { name: string; prompt: string }) => {
  await newSession()
  inputText.value = sub.prompt
  nextTick(() => { autoResize(); sendMessage() })
}

// ---- 发送消息 ----
const sendMessage = async () => {
  const text = inputText.value.trim()
  if (!text || !currentSessionId.value || responding.value || text.length > 1000) return

  messages.value.push({ role: 'user', content: text } as ChatMessage)
  inputText.value = ''
  nextTick(() => {
    if (inputRef.value) inputRef.value.style.height = 'auto'
  })
  responding.value = true
  scrollToBottom(true)

  // 自动更新会话标题
  const isFirst = messages.value.filter(m => m.role === 'user').length === 1
  if (isFirst) {
    const title = text.length > 18 ? text.slice(0, 18) + '…' : text
    const idx = sessions.value.findIndex(s => s.id === currentSessionId.value)
    if (idx !== -1) sessions.value[idx].title = title
  }

  try {
    const res = await aiApi.chat({ sessionId: currentSessionId.value!, message: text })
    const aiMsg = res.data as any
    const fullContent = aiMsg?.content || 'AI 暂无回应，请稍后重试。'

    // 先 push 一个空占位，再流式展示
    responding.value = false
    const msgIdx = messages.value.length
    messages.value.push({
      id: aiMsg?.id,
      role: 'assistant',
      content: '',
      createTime: aiMsg?.createTime,
    } as ChatMessage)
    scrollToBottom(true)
    await streamText(messages.value[msgIdx], fullContent)
  } catch {
    responding.value = false
    messages.value.push({ role: 'assistant', content: 'AI 服务暂时不可用，请稍后重试。' } as ChatMessage)
  }
}

onMounted(loadSessions)
</script>

<style lang="scss">
@import 'highlight.js/styles/github-dark.css';
</style>

<style scoped lang="scss">
@import url('https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700&display=swap');

$panel-bg: #131920;
$panel-border: rgba(255,255,255,0.06);
$accent: #3b82f6;
$accent-soft: rgba(59,130,246,0.15);

.ai-chat-page {
  font-family: 'Outfit', 'PingFang SC', sans-serif;
  display: flex;
  height: calc(100vh - 120px);
  background: #f8fafc;
  border-radius: 18px;
  overflow: hidden;
  box-shadow: 0 4px 32px rgba(0,0,0,0.1);
  position: relative;
}

/* ======= 左侧面板 ======= */
.session-panel {
  width: 240px;
  flex-shrink: 0;
  background: $panel-bg;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 14px 12px;
  border-bottom: 1px solid $panel-border;
}

.brand {
  display: flex;
  align-items: center;
  gap: 8px;
  color: #e2e8f0;
  font-weight: 700;
  font-size: 14px;

  .brand-icon {
    width: 26px;
    height: 26px;
    background: linear-gradient(135deg, $accent, #8b5cf6);
    border-radius: 7px;
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
  }
}

.new-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 5px 10px;
  background: $accent-soft;
  border: 1px solid rgba(59,130,246,0.35);
  border-radius: 7px;
  color: #93c5fd;
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.15s;
  font-family: inherit;

  &:hover:not(:disabled) { background: rgba(59,130,246,0.25); }
  &:disabled { opacity: 0.5; cursor: not-allowed; }
}

/* 科目快捷 */
.subject-shortcuts {
  padding: 12px 12px 8px;
}

.shortcuts-label {
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.8px;
  color: #475569;
  margin: 0 0 8px;
}

.subject-list {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 6px;
}

.subject-btn {
  display: flex;
  align-items: center;
  gap: 5px;
  padding: 6px 8px;
  background: rgba(255,255,255,0.04);
  border: 1px solid $panel-border;
  border-radius: 8px;
  color: #94a3b8;
  font-size: 11px;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.15s;
  font-family: inherit;
  text-align: left;

  .sub-emoji { font-size: 13px; flex-shrink: 0; }

  &:hover {
    background: rgba(59,130,246,0.12);
    border-color: rgba(59,130,246,0.3);
    color: #93c5fd;
  }
}

.divider { height: 1px; background: $panel-border; margin: 6px 12px; }

/* 会话列表 */
.session-list {
  flex: 1;
  overflow-y: auto;
  padding: 6px 8px;
  scrollbar-width: thin;
  scrollbar-color: rgba(255,255,255,0.08) transparent;
  &::-webkit-scrollbar { width: 3px; }
  &::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.08); border-radius: 2px; }
}

.empty-tip {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  padding: 24px 12px;
  color: #475569;
  font-size: 12px;
  text-align: center;
}

.session-item {
  display: flex;
  align-items: center;
  gap: 7px;
  padding: 8px 9px;
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.13s;
  color: #64748b;
  margin-bottom: 2px;

  &:hover {
    background: rgba(255,255,255,0.05);
    color: #cbd5e1;
    .sess-del { opacity: 1; }
  }

  &.active {
    background: $accent-soft;
    color: #93c5fd;
    .sess-icon { color: $accent; }
  }

  .sess-icon { flex-shrink: 0; opacity: 0.6; }
}

.sess-info {
  flex: 1;
  min-width: 0;

  .sess-title { font-size: 12px; font-weight: 500; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
  .sess-time { font-size: 10px; color: #334155; margin-top: 1px; }
}

.sess-del {
  opacity: 0;
  transition: opacity 0.13s;
  background: none;
  border: none;
  color: #475569;
  cursor: pointer;
  padding: 2px;
  flex-shrink: 0;
  display: flex;

  &:hover { color: #f87171; }
}

/* ======= 右侧聊天区 ======= */
.chat-panel {
  flex: 1;
  display: flex;
  flex-direction: column;
  background: #fff;
  overflow: hidden;
}

/* 欢迎页 */
.chat-welcome {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
  overflow-y: auto;
  position: relative;
  padding: 40px 20px;
}

.welcome-orb {
  position: absolute;
  width: 500px;
  height: 500px;
  border-radius: 50%;
  background: radial-gradient(circle, rgba(59,130,246,0.06) 0%, transparent 70%);
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  pointer-events: none;
}

.welcome-body {
  position: relative;
  text-align: center;
  max-width: 580px;
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 18px;
}

.welcome-logo {
  width: 60px;
  height: 60px;
  background: linear-gradient(135deg, #2563eb, #7c3aed);
  border-radius: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 10px 40px rgba(37,99,235,0.35);
  animation: float 3s ease-in-out infinite;
}

@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-6px); }
}

.welcome-body h2 {
  font-size: 24px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
  letter-spacing: -0.5px;
}

.welcome-body p {
  font-size: 14px;
  color: #64748b;
  line-height: 1.7;
  margin: 0;
}

.capability-row {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
  justify-content: center;
}

.cap-item {
  display: flex;
  align-items: center;
  gap: 5px;
  padding: 6px 12px;
  background: #f1f5f9;
  border-radius: 20px;
  font-size: 12px;
  color: #475569;
  font-weight: 500;

  .cap-icon { font-size: 14px; }
}

.suggest-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 10px;
  width: 100%;
}

.suggest-card {
  display: flex;
  align-items: center;
  gap: 9px;
  padding: 13px 14px;
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 12px;
  cursor: pointer;
  font-family: inherit;
  transition: all 0.17s;
  text-align: left;

  .suggest-emoji { font-size: 16px; flex-shrink: 0; }
  .suggest-text { flex: 1; font-size: 13px; color: #475569; font-weight: 500; }
  .suggest-arrow { color: #94a3b8; flex-shrink: 0; transition: transform 0.17s; }

  &:hover {
    background: #eff6ff;
    border-color: #93c5fd;
    .suggest-text { color: #1d4ed8; }
    .suggest-arrow { color: $accent; transform: translateX(3px); }
  }
}

.start-btn {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 12px 28px;
  background: linear-gradient(135deg, #2563eb, #7c3aed);
  color: white;
  border: none;
  border-radius: 12px;
  font-size: 15px;
  font-weight: 700;
  font-family: inherit;
  cursor: pointer;
  box-shadow: 0 6px 24px rgba(37,99,235,0.35);
  transition: all 0.2s;

  &:hover:not(:disabled) { transform: translateY(-2px); box-shadow: 0 10px 32px rgba(37,99,235,0.45); }
  &:disabled { opacity: 0.6; cursor: not-allowed; }
}

/* 顶栏 */
.chat-topbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 18px;
  border-bottom: 1px solid #f1f5f9;
  background: #fff;
  flex-shrink: 0;
}

.topbar-left {
  display: flex;
  align-items: center;
  gap: 9px;
}

.ai-dot {
  width: 8px;
  height: 8px;
  background: #22c55e;
  border-radius: 50%;
  box-shadow: 0 0 0 2px rgba(34,197,94,0.2);
  animation: pulse-dot 2s infinite;
}

@keyframes pulse-dot {
  0%, 100% { box-shadow: 0 0 0 2px rgba(34,197,94,0.2); }
  50% { box-shadow: 0 0 0 5px rgba(34,197,94,0.1); }
}

.topbar-title {
  font-size: 14px;
  font-weight: 700;
  color: #1e293b;
  max-width: 300px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.topbar-btn {
  width: 30px;
  height: 30px;
  background: none;
  border: 1px solid #e2e8f0;
  border-radius: 8px;
  color: #64748b;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.15s;

  &:hover { background: #f1f5f9; color: #1e293b; }
}

/* 消息列表 */
.messages-area {
  flex: 1;
  overflow-y: auto;
  padding: 20px 20px 10px;
  display: flex;
  flex-direction: column;
  gap: 18px;
  scrollbar-width: thin;
  scrollbar-color: #e2e8f0 transparent;
  &::-webkit-scrollbar { width: 5px; }
  &::-webkit-scrollbar-thumb { background: #e2e8f0; border-radius: 3px; }
}

/* 内联欢迎 */
.inline-welcome {
  display: flex;
  gap: 10px;
  align-items: flex-start;
}

.ai-chip-sm {
  width: 30px;
  height: 30px;
  background: linear-gradient(135deg, $accent, #8b5cf6);
  border-radius: 9px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 10px;
  font-weight: 800;
  flex-shrink: 0;
}

.inline-text {
  background: #f8fafc;
  border: 1px solid #e2e8f0;
  border-radius: 4px 14px 14px 14px;
  padding: 11px 14px;
  font-size: 14px;
  color: #475569;
  line-height: 1.7;
}

/* 消息行 */
.msg-row {
  display: flex;
  gap: 10px;
  align-items: flex-start;
  animation: msgIn 0.22s ease;

  &.user-row { flex-direction: row-reverse; }
}

@keyframes msgIn {
  from { opacity: 0; transform: translateY(10px); }
  to { opacity: 1; transform: translateY(0); }
}

.msg-avatar {
  width: 30px;
  height: 30px;
  border-radius: 9px;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 11px;
  font-weight: 800;

  &.ai-av { background: linear-gradient(135deg, $accent, #8b5cf6); color: white; }
  &.user-av { background: linear-gradient(135deg, #0ea5e9, $accent); color: white; }
}

.msg-body { max-width: 74%; display: flex; flex-direction: column; gap: 5px; }
.user-body { align-items: flex-end; }

.bubble {
  padding: 11px 15px;
  border-radius: 4px 14px 14px 14px;
  font-size: 14px;
  line-height: 1.7;
  word-break: break-word;

  &.ai-bubble {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    color: #1e293b;
  }

  &.user-bubble {
    background: linear-gradient(135deg, $accent, #2563eb);
    color: white;
    border-radius: 14px 4px 14px 14px;
  }

  &.thinking {
    display: flex;
    gap: 5px;
    align-items: center;
    padding: 14px 18px;
    background: #f8fafc;
    border: 1px solid #e2e8f0;

    .dot {
      width: 7px;
      height: 7px;
      border-radius: 50%;
      background: #94a3b8;
      animation: bounce 1.4s infinite ease-in-out;
      &:nth-child(1) { animation-delay: 0s; }
      &:nth-child(2) { animation-delay: 0.2s; }
      &:nth-child(3) { animation-delay: 0.4s; }
    }
  }
}

@keyframes bounce {
  0%, 80%, 100% { transform: scale(0.7); opacity: 0.4; }
  40% { transform: scale(1.2); opacity: 1; }
}

.msg-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  &.user-meta { justify-content: flex-end; }
}

.msg-time { font-size: 10px; color: #94a3b8; }

.copy-btn {
  display: flex;
  align-items: center;
  gap: 3px;
  font-size: 10px;
  color: #94a3b8;
  background: none;
  border: none;
  cursor: pointer;
  padding: 2px 5px;
  border-radius: 4px;
  transition: all 0.15s;
  font-family: inherit;

  &:hover { background: #f1f5f9; color: #475569; }
  &.done { color: #22c55e; }
}

/* 快捷 chips */
.quick-chips {
  padding: 8px 16px 4px;
  display: flex;
  gap: 7px;
  flex-wrap: nowrap;
  overflow-x: auto;
  scrollbar-width: none;
  &::-webkit-scrollbar { display: none; }
  flex-shrink: 0;
}

.chip {
  flex-shrink: 0;
  padding: 5px 12px;
  background: #f1f5f9;
  border: 1px solid #e2e8f0;
  border-radius: 20px;
  font-size: 12px;
  color: #475569;
  cursor: pointer;
  font-family: inherit;
  font-weight: 500;
  transition: all 0.15s;
  white-space: nowrap;

  &:hover:not(:disabled) { background: #eff6ff; border-color: #93c5fd; color: #1d4ed8; }
  &:disabled { opacity: 0.5; cursor: not-allowed; }
}

/* 输入区 */
.input-area {
  padding: 10px 16px 16px;
  border-top: 1px solid #f1f5f9;
  flex-shrink: 0;
}

.input-box {
  display: flex;
  align-items: flex-end;
  gap: 10px;
  background: #f8fafc;
  border: 1.5px solid #e2e8f0;
  border-radius: 14px;
  padding: 10px 12px;
  transition: all 0.2s;

  &.focused { border-color: $accent; background: #fff; box-shadow: 0 0 0 3px rgba(59,130,246,0.09); }
  &.disabled { opacity: 0.7; }
}

.chat-textarea {
  flex: 1;
  border: none;
  outline: none;
  background: transparent;
  font-size: 14px;
  line-height: 1.6;
  color: #1e293b;
  resize: none;
  min-height: 24px;
  max-height: 160px;
  font-family: inherit;

  &::placeholder { color: #94a3b8; }
}

.input-right {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
}

.char-count {
  font-size: 11px;
  color: #94a3b8;
  &.warn { color: #f59e0b; }
}

.send-btn {
  width: 34px;
  height: 34px;
  border-radius: 10px;
  border: none;
  background: #e2e8f0;
  color: #94a3b8;
  cursor: not-allowed;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.15s;
  flex-shrink: 0;

  &.active {
    background: linear-gradient(135deg, $accent, #7c3aed);
    color: white;
    cursor: pointer;
    box-shadow: 0 4px 14px rgba(37,99,235,0.35);
    &:hover { transform: scale(1.07); }
  }
}

.input-tip {
  font-size: 11px;
  color: #94a3b8;
  margin: 7px 0 0 2px;
  display: flex;
  align-items: center;
  gap: 4px;
}

/* ======= Markdown 样式 ======= */
:deep(.markdown-body) {
  font-size: 14px;
  line-height: 1.8;
  color: #1e293b;

  h1, h2, h3, h4 { font-weight: 700; margin: 14px 0 8px; color: #0f172a; &:first-child { margin-top: 0; } }
  h1 { font-size: 18px; } h2 { font-size: 16px; } h3 { font-size: 15px; }

  p { margin: 0 0 10px; &:last-child { margin-bottom: 0; } }

  ul, ol { padding-left: 20px; margin: 8px 0; li { margin: 3px 0; } }

  strong { font-weight: 700; color: #0f172a; }
  em { font-style: italic; color: #475569; }

  blockquote {
    border-left: 3px solid $accent;
    margin: 10px 0;
    padding: 8px 14px;
    background: #eff6ff;
    border-radius: 0 8px 8px 0;
    color: #1d4ed8;
    font-size: 13px;
  }

  code:not(pre code) {
    background: #f1f5f9;
    border: 1px solid #e2e8f0;
    border-radius: 4px;
    padding: 1px 6px;
    font-family: 'JetBrains Mono', 'Fira Code', monospace;
    font-size: 13px;
    color: #e11d48;
  }

  table {
    border-collapse: collapse;
    width: 100%;
    margin: 10px 0;
    font-size: 13px;
    th, td { border: 1px solid #e2e8f0; padding: 6px 12px; text-align: left; }
    th { background: #f8fafc; font-weight: 600; }
  }

  .code-block {
    margin: 12px 0;
    border-radius: 10px;
    overflow: hidden;
    border: 1px solid #334155;
    box-shadow: 0 4px 16px rgba(0,0,0,0.15);

    .code-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 7px 14px;
      background: #1e293b;

      .code-lang { font-size: 11px; color: #64748b; font-family: monospace; text-transform: uppercase; }
      .code-copy-btn {
        font-size: 11px; color: #64748b; background: rgba(255,255,255,0.06);
        border: 1px solid rgba(255,255,255,0.1); border-radius: 4px; padding: 2px 9px; cursor: pointer;
        &:hover { color: #e2e8f0; background: rgba(255,255,255,0.12); }
      }
    }

    pre { margin: 0; padding: 14px; overflow-x: auto; background: #0f172a;
      code { font-family: 'JetBrains Mono', 'Fira Code', monospace; font-size: 13px; line-height: 1.7; background: none !important; border: none !important; padding: 0 !important; }
    }
  }
}

/* ======= Mobile ======= */
.mobile-backdrop {
  display: none;
  position: absolute;
  inset: 0;
  background: rgba(0,0,0,0.45);
  z-index: 49;
}

.mobile-topbar {
  display: none;
  align-items: center;
  gap: 10px;
  padding: 12px 16px 8px;
  border-bottom: 1px solid #f1f5f9;
  flex-shrink: 0;
}

.mobile-sessions-btn { display: none; }

@media (max-width: 768px) {
  .mobile-backdrop { display: block; }

  .ai-chat-page {
    flex-direction: column;
    height: calc(100vh - 100px);
    border-radius: 12px;
  }

  /* 左侧面板：默认隐藏，open 时滑入（绝对定位覆盖） */
  .session-panel {
    position: absolute;
    top: 0;
    left: 0;
    height: 100%;
    width: 260px;
    transform: translateX(-100%);
    transition: transform 0.25s ease;
    z-index: 50;
    box-shadow: 4px 0 20px rgba(0,0,0,0.3);

    &.mobile-open {
      transform: translateX(0);
    }
  }

  .chat-panel { flex: 1; min-height: 0; }

  .mobile-topbar { display: flex; }
  .mobile-sessions-btn { display: flex; }

  .msg-body { max-width: 88%; }

  .suggest-grid { grid-template-columns: 1fr; }

  .welcome-body h2 { font-size: 18px; }
  .welcome-body p { font-size: 13px; }
}
</style>
