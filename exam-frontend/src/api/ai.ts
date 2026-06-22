import request from './request'

export interface ChatMessage {
  id?: number
  sessionId?: number
  role: 'user' | 'assistant'
  content: string
  createTime?: string
}

export interface QaSession {
  id: number
  studentId: number
  questionId?: number
  title: string
  status: number
  createTime: string
  messages?: ChatMessage[]
}

export interface MistakeItem {
  id: number
  studentId: number
  questionId: number
  examId?: number
  masteryStatus: number
  redoCount: number
  createTime: string
  question?: {
    id: number
    title: string
    type: number
    subject: string
    difficulty: number
    options?: string
    answer?: string
    explanation?: string
  }
}

export const aiApi = {
  // Q&A
  createSession(data: { title?: string; questionId?: number }) {
    return request.post('/ai/qa/session', data)
  },
  chat(data: { sessionId: number; message: string }) {
    return request.post('/ai/qa/chat', data)
  },
  listSessions() {
    return request.get('/ai/qa/sessions')
  },
  getSession(id: number) {
    return request.get(`/ai/qa/session/${id}`)
  },

  // Mistake book
  listMistakes() {
    return request.get('/ai/mistake/list')
  },
  collectMistakes(recordId: number) {
    return request.post(`/ai/mistake/collect/${recordId}`)
  },
  updateMastery(id: number, status: number) {
    return request.put(`/ai/mistake/${id}/mastery/${status}`)
  },
  deleteMistake(id: number) {
    return request.delete(`/ai/mistake/${id}`)
  },

  // AI grading
  gradeRecord(recordId: number) {
    return request.post(`/ai/grade/${recordId}`)
  },
  gradeDetail(detailId: number) {
    return request.post(`/ai/grade/detail/${detailId}`)
  },

  // Stats
  overview() {
    return request.get('/stats/overview')
  },
  adminDashboard() {
    return request.get('/stats/admin/dashboard')
  },
  examScoreDist(examId: number) {
    return request.get(`/stats/exam/${examId}/score-dist`)
  },
  myStats() {
    return request.get('/stats/student/me')
  }
}
