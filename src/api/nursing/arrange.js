import request from '@/utils/request'

// 查询护理任务列表
export function listNursingTask(query) {
  return request({
    url: '/nursing/arrange/list',
    method: 'get',
    params: query
  })
}

// 查询护理任务详情
export function getNursingTask(id) {
  return request({
    url: '/nursing/arrange/' + id,
    method: 'get'
  })
}

// 取消护理任务
export function cancelPlan(data) {
  return request({
    url: '/nursing/arrange/cancel',
    method: 'put',
    data: data
  })
}

// 执行护理任务
export function executePlan(data) {
  return request({
    url: '/nursing/arrange/do',
    method: 'put',
    data: data
  })
}

// 修改护理任务执行时间
export function changePlanTime(data) {
  return request({
    url: '/nursing/arrange/updateTime',
    method: 'put',
    data: data
  })
}
