import request from './request'

export interface KnowledgePoint {
  id: number
  subject: string
  name: string
  description?: string
  status: number
  creatorId: number
  createTime: string
}

export interface KnowledgePointCreateDto {
  subject: string
  name: string
  description?: string
  status?: number
}

export const knowledgePointApi = {
  subjects() {
    return request.get<any, { data: string[] }>('/knowledge-point/subjects')
  },
  list(subject?: string) {
    return request.get<any, { data: KnowledgePoint[] }>('/knowledge-point/list', {
      params: { subject }
    })
  },
  create(data: KnowledgePointCreateDto) {
    return request.post<any, { data: KnowledgePoint }>('/knowledge-point', data)
  },
  update(id: number, data: KnowledgePointCreateDto) {
    return request.put<any, { data: KnowledgePoint }>(`/knowledge-point/${id}`, data)
  },
  delete(id: number) {
    return request.delete(`/knowledge-point/${id}`)
  }
}
