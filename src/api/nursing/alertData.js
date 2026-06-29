import request from '@/utils/request'

// 查询预警数据列表
export function listAlertData(query) {
  return request({
    url: '/nursing/alertData/list',
    method: 'get',
    params: query
  })
}

// 查询预警数据详情
export function getAlertData(id) {
  return request({
    url: '/nursing/alertData/' + id,
    method: 'get'
  })
}

// 处理预警
export function handleAlert(data) {
  return request({
    url: '/nursing/alertData/handle',
    method: 'put',
    data: data
  })
}

// 批量处理预警
export function batchHandleAlert(ids, handleResult) {
  return request({
    url: '/nursing/alertData/batchHandle',
    method: 'put',
    data: { ids, handleResult }
  })
}

// 获取未处理预警数量
export function getUnhandleCount() {
  return request({
    url: '/nursing/alertData/unhandleCount',
    method: 'get'
  })
}
