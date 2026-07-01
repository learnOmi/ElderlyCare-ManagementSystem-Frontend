import request from '@/utils/request'

export function listNursingTask(query) {
  return request({
    url: '/nursing/arrange/list',
    method: 'get',
    params: query
  })
}

export function getNursingTask(id) {
  return request({
    url: '/nursing/arrange/' + id,
    method: 'get'
  })
}

export function cancelPlan(id) {
  return request({
    url: '/nursing/arrange/cancel/' + id,
    method: 'put'
  })
}

export function executePlan(id, data) {
  return request({
    url: '/nursing/arrange/execute/' + id,
    method: 'put',
    data: data
  })
}

export function changePlanTime(data) {
  return request({
    url: '/nursing/arrange',
    method: 'put',
    data: data
  })
}