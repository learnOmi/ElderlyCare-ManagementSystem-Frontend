import request from '@/utils/request'

// 查询智能床位列表
export function listSmartBed(query) {
  return request({
    url: '/nursing/smartBed/list',
    method: 'get',
    params: query
  })
}

// 查询智能床位详情
export function getSmartBed(id) {
  return request({
    url: '/nursing/smartBed/' + id,
    method: 'get'
  })
}

// 获取床位实时数据
export function getBedRealtimeData(id) {
  return request({
    url: '/nursing/smartBed/realtime/' + id,
    method: 'get'
  })
}

// 获取床位历史数据
export function getBedHistoryData(id, query) {
  return request({
    url: '/nursing/smartBed/history/' + id,
    method: 'get',
    params: query
  })
}

// 查询所有楼层床位状态概览
export function getBedStatusOverview() {
  return request({
    url: '/nursing/smartBed/overview',
    method: 'get'
  })
}
