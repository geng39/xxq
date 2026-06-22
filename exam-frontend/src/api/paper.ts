import request from './request'

export interface PaperQuestion {
  questionId: number
  score: number
  sortOrder?: number
  section?: string
  question?: Question
}

export interface Question {
  id: number
  title: string
  type: number
  subject: string
  difficulty: number
  score: number
  options?: string
  answer?: string
  explanation?: string
}

export interface ExamPaper {
  id: number
  title: string
  subject: string
  totalScore: number
  duration: number
  composeType: number
  generateMode?: string
  qualityScore?: number
  qualityReportJson?: string
  knowledgePoints?: string
  difficultyAvg: number
  status: number
  teacherId: number
  createTime: string
  questions?: PaperQuestion[]
}

export interface PaperQualityReport {
  paperId: number
  totalScore: number
  avgDifficulty: number
  difficultyDistribution: Record<number, number>
  typeDistribution: Record<number, number>
  typeScoreDistribution: Record<number, number>
  subjectCoverage: number
  duplicateRate: number
  qualityScore: number
}

export interface PaperQuery {
  page?: number
  size?: number
  title?: string
  subject?: string
  status?: number
}

export interface PaperCreateDto {
  title: string
  subject: string
  duration: number
  questions: { questionId: number; score: number; sortOrder?: number; section?: string }[]
}

export interface GeneticPaperDto {
  title: string
  subject: string
  duration: number
  typeRequirements: Record<number, number>
  scorePerType: Record<number, number>
  targetDifficulty: number
  knowledgePoints?: string[]
}

export interface ReplaceQuestionDto {
  questionId: number
  targetDifficulty?: number
}

export const paperApi = {
  page(params: PaperQuery) {
    return request.get('/paper/page', { params })
  },
  getById(id: number) {
    return request.get(`/paper/${id}`)
  },
  create(data: PaperCreateDto) {
    return request.post('/paper', data)
  },
  genetic(data: GeneticPaperDto) {
    return request.post('/paper/genetic', data)
  },
  update(id: number, data: Partial<PaperCreateDto>) {
    return request.put(`/paper/${id}`, data)
  },
  delete(id: number) {
    return request.delete(`/paper/${id}`)
  },
  publish(id: number) {
    return request.put(`/paper/${id}/publish`)
  },
  qualityReport(id: number) {
    return request.get<any, { data: PaperQualityReport }>(`/paper/${id}/quality-report`)
  },
  replaceQuestion(id: number, data: ReplaceQuestionDto) {
    return request.post(`/paper/${id}/replace-question`, data)
  },
  export(id: number, includeAnswer = false) {
    return request.get<any, Blob>(`/paper/${id}/export`, {
      responseType: 'blob',
      params: { includeAnswer }
    })
  }
}
