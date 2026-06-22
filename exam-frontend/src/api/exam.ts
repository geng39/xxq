import request from './request'

export interface Exam {
  id: number
  title: string
  paperId: number
  classId?: number
  teacherId: number
  startTime: string
  endTime: string
  duration: number
  status: number
  antiCheat: number
  shuffleQuestion: number
  shuffleOption: number
  description?: string
  createTime: string
  scopeType?: 'class' | 'import'
  studentIds?: number[]
}

export interface ExamRecord {
  id: number
  examId: number
  studentId: number
  paperId: number
  startTime: string
  submitTime?: string
  status: number
  score?: number
  objectiveScore?: number
  subjectiveScore?: number
  cheatCount: number
  ipAddress?: string
  exam?: Exam
  answerDetails?: AnswerDetail[]
}

export interface AnswerDetail {
  id: number
  recordId: number
  questionId: number
  studentAnswer?: string
  score?: number
  isCorrect?: number
  aiComment?: string
  teacherComment?: string
  gradingStatus: number
  question?: {
    id: number
    title: string
    type: number
    options?: string
    answer?: string
    explanation?: string
    score?: number
  }
}

export interface ManualGradeDto {
  score: number
  teacherComment?: string
}

export interface ExamCreateDto {
  title: string
  paperId: number
  classId?: number
  scopeType?: 'class' | 'import'
  studentIds?: number[]
  startTime: string
  endTime: string
  duration: number
  antiCheat?: number
  shuffleQuestion?: number
  shuffleOption?: number
  description?: string
}

export interface SaveAnswerDto {
  recordId: number
  answers: Record<number, string>
}

export interface MonitorData {
  total: number
  started: number
  submitted: number
  online: number
}

export const examApi = {
  // 教师端
  teacherList() {
    return request.get('/exam/teacher/list')
  },
  detail(id: number) {
    return request.get(`/exam/${id}`)
  },
  create(data: ExamCreateDto) {
    return request.post('/exam', data)
  },
  update(id: number, data: ExamCreateDto) {
    return request.put(`/exam/${id}`, data)
  },
  delete(id: number) {
    return request.delete(`/exam/${id}`)
  },
  updateStatus(id: number, status: number) {
    return request.put(`/exam/${id}/status/${status}`)
  },
  monitor(id: number) {
    return request.get(`/exam/${id}/monitor`)
  },
  records(id: number) {
    return request.get(`/exam/${id}/records`)
  },
  getRecord(recordId: number) {
    return request.get(`/exam/record/${recordId}`)
  },
  manualGrade(recordId: number, detailId: number, data: ManualGradeDto) {
    return request.put(`/exam/record/${recordId}/detail/${detailId}/grade`, data)
  },

  // 学生端
  studentAvailable() {
    return request.get('/exam/student/available')
  },
  studentRecords() {
    return request.get('/exam/student/records')
  },
  startExam(examId: number) {
    return request.post(`/exam/${examId}/start`)
  },
  saveAnswers(data: SaveAnswerDto) {
    return request.post('/exam/answer/save', data)
  },
  submit(recordId: number, data?: SaveAnswerDto) {
    return request.post(`/exam/record/${recordId}/submit`, data)
  },
  reportCheat(recordId: number) {
    return request.post(`/exam/record/${recordId}/cheat`)
  }
}
