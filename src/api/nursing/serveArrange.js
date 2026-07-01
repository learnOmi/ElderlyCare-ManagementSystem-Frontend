import request from '@/utils/request'

// 临时服务排班复用护理排班接口（nursing/arrange）
export function listServeArrange(query) {
  return request({
    url: '/nursing/arrange/list',
    method: 'get',
    params: query
  })
}

export function getServeArrange(id) {
  return request({
    url: '/nursing/arrange/' + id,
    method: 'get'
  })
}

export function addServeArrange(data) {
  return request({
    url: '/nursing/arrange',
    method: 'post',
    data: data
  })
}

export function updateServeArrange(data) {
  return request({
    url: '/nursing/arrange',
    method: 'put',
    data: data
  })
}

export function delServeArrange(ids) {
  return request({
    url: '/nursing/arrange/' + ids,
    method: 'delete'
  })
}
