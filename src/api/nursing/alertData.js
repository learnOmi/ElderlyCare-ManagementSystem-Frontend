import request from '@/utils/request'

export function listAlertData(query) {
  return request({
    url: '/nursing/alertData/list',
    method: 'get',
    params: query
  })
}

export function getAlertData(id) {
  return request({
    url: '/nursing/alertData/' + id,
    method: 'get'
  })
}

export function handleAlert(id, data) {
  return request({
    url: '/nursing/alertData/handle/' + id,
    method: 'put',
    data: data
  })
}

export function batchHandleAlert(ids, handleResult) {
  return request({
    url: '/nursing/alertData/batchHandle',
    method: 'put',
    data: { ids, handleResult }
  })
}

export function getUnhandleCount() {
  return request({
    url: '/nursing/alertData/unhandleCount',
    method: 'get'
  })
}