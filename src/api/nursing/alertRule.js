import request from '@/utils/request'

// 查询预警规则列表
export function listAlertRule(query) {
  return request({
    url: '/nursing/alertRule/list',
    method: 'get',
    params: query
  })
}

// 查询预警规则详情
export function getAlertRule(id) {
  return request({
    url: '/nursing/alertRule/' + id,
    method: 'get'
  })
}

// 新增预警规则
export function addAlertRule(data) {
  return request({
    url: '/nursing/alertRule',
    method: 'post',
    data: data
  })
}

// 修改预警规则
export function updateAlertRule(data) {
  return request({
    url: '/nursing/alertRule',
    method: 'put',
    data: data
  })
}

// 删除预警规则
export function delAlertRule(id) {
  return request({
    url: '/nursing/alertRule/' + id,
    method: 'delete'
  })
}

// 修改预警规则状态
export function changeAlertRuleStatus(id, status) {
  return request({
    url: '/nursing/alertRule/changeStatus',
    method: 'put',
    data: { id, status }
  })
}
