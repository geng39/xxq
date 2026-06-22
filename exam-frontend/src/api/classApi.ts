import request from './request'

export interface EduClass {
  id: number
  className: string
  classCode: string
  teacherId: number
  grade?: string
  description?: string
  studentCount: number
  createTime: string
}

export interface ClassStudent {
  id: number
  username: string
  realName: string
  email?: string
  role: string
  status: number
}

export interface ClassCreateDto {
  className: string
  classCode?: string
  grade?: string
  description?: string
}

export const classApi = {
  list() {
    return request.get<any, { data: EduClass[] }>('/class/list')
  },
  create(data: ClassCreateDto) {
    return request.post<any, { data: EduClass }>('/class', data)
  },
  update(id: number, data: ClassCreateDto) {
    return request.put<any, { data: EduClass }>(`/class/${id}`, data)
  },
  delete(id: number) {
    return request.delete(`/class/${id}`)
  },
  getStudents(id: number) {
    return request.get<any, { data: ClassStudent[] }>(`/class/${id}/students`)
  },
  addStudents(id: number, studentIds: number[]) {
    return request.post(`/class/${id}/students`, { studentIds })
  },
  importStudents(id: number, file: File) {
    const fd = new FormData()
    fd.append('file', file)
    return request.post<any, { data: number }>(`/class/${id}/students/import`, fd, {
      headers: { 'Content-Type': 'multipart/form-data' }
    })
  },
  removeStudent(classId: number, studentId: number) {
    return request.delete(`/class/${classId}/students/${studentId}`)
  },
  downloadTemplate() {
    return request.get('/class/students/template', { responseType: 'blob' })
  }
}
