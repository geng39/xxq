import request from './request'
import type { Question } from './question'

export interface KnowledgeErrorRate {
  knowledgePointId: number
  knowledgePointName: string
  subject: string
  totalAnswers: number
  errorCount: number
  errorRate: number
  studentCount: number
}

export interface HighFrequencyError {
  questionId: number
  title: string
  type: number
  difficulty: number
  subject: string
  options?: string
  answer: string
  explanation?: string
  totalAttempts: number
  errorCount: number
  errorRate: number
  knowledgePointNames: string[]
}

export interface VariantQuestionRequest {
  knowledgePointId: number
  knowledgePointName: string
  subject: string
  type: number
  difficulty: number
  count?: number
  errorRate?: number
}

export interface LadderQuestionRequest {
  knowledgePointId: number
  knowledgePointName: string
  subject: string
  type: number
  countPerLevel?: number
}

export interface SaveQuestionsRequest {
  questions: PreviewQuestion[]
}

export interface PreviewQuestion {
  title: string
  type: number
  subject: string
  difficulty: number
  options?: string
  answer: string
  explanation?: string
  knowledgePointId?: number
}

export const analysisApi = {
  knowledgeErrorRate: (examId: number) =>
    request.get<any, { data: KnowledgeErrorRate[] }>(`/analysis/exam/${examId}/knowledge-error-rate`),

  highFrequencyErrors: (examId: number, topN = 10) =>
    request.get<any, { data: HighFrequencyError[] }>(`/analysis/exam/${examId}/high-frequency-errors`, {
      params: { topN },
    }),

  generateVariant: (data: VariantQuestionRequest) =>
    request.post<any, { data: Question[] }>('/analysis/generate-variant', data, { timeout: 90000 }),

  generateLadder: (data: LadderQuestionRequest) =>
    request.post<any, { data: Question[] }>('/analysis/generate-ladder', data, { timeout: 120000 }),

  saveQuestions: (data: SaveQuestionsRequest) =>
    request.post<any, { data: number[] }>('/analysis/save-questions', data),
}
