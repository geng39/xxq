import request from './request'
import type { PageResult } from './user'

export interface QuestionOption {
  key: string
  value: string
}

export interface Question {
  id: number
  title: string
  type: number
  subject: string
  difficulty: number
  score: number
  options?: string       // JSON string
  answer: string
  explanation?: string
  source: number         // 1-手动 2-AI
  aiConfidence?: number
  teacherId: number
  useCount: number
  correctRate?: number
  knowledgePointIds?: number[]
  reviewStatus?: number  // 0-待审核 1-通过 2-驳回
  reviewerId?: number
  reviewTime?: string
  rejectReason?: string
  createTime: string
}

export interface QuestionQuery {
  keyword?: string
  subject?: string
  type?: number
  difficulty?: number
  source?: number
  reviewStatus?: number
  knowledgePointId?: number
  current?: number
  size?: number
}

export interface QuestionCreateDto {
  title: string
  type: number
  subject: string
  difficulty: number
  score?: number
  options?: string
  answer: string
  explanation?: string
  knowledgePointIds?: number[]
}

export interface AiGenerateDto {
  subject: string
  knowledgePoints: string
  type: number
  difficulty: number
  count: number
  extraRequirement?: string
}

export const questionApi = {
  page: (params: QuestionQuery) =>
    request.get<any, { data: PageResult<Question> }>('/question/page', { params }),

  getById: (id: number) =>
    request.get<any, { data: Question }>(`/question/${id}`),

  create: (data: QuestionCreateDto) =>
    request.post<any, { data: Question }>('/question', data),

  update: (id: number, data: QuestionCreateDto) =>
    request.put<any, { data: Question }>(`/question/${id}`, data),

  delete: (id: number) =>
    request.delete(`/question/${id}`),

  batchDelete: (ids: number[]) =>
    request.delete('/question/batch', { data: ids }),

  aiGenerate: (data: AiGenerateDto) =>
    request.post<any, { data: Question[] }>('/question/ai-generate', data),

  reviewPass: (id: number) =>
    request.put(`/question/${id}/review/pass`),

  reviewReject: (id: number, reason: string) =>
    request.put(`/question/${id}/review/reject`, null, { params: { reason } }),

  batchReviewPass: (ids: number[]) =>
    request.post('/question/review/batch-pass', ids),

  listSubjects: () =>
    request.get<any, { data: string[] }>('/question/subjects'),
}
