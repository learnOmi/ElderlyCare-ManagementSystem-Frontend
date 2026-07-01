import request from '@/utils/request'

// 服务老人管理复用老人档案接口（nursing/elder）
export function listServeOldPeople(query) {
  return request({
    url: '/nursing/elder/list',
    method: 'get',
    params: query
  })
}

export function getServeOldPeople(id) {
  return request({
    url: '/nursing/elder/' + id,
    method: 'get'
  })
}

export function addServeOldPeople(data) {
  return request({
    url: '/nursing/elder',
    method: 'post',
    data: data
  })
}

export function updateServeOldPeople(data) {
  return request({
    url: '/nursing/elder',
    method: 'put',
    data: data
  })
}

export function delServeOldPeople(ids) {
  return request({
    url: '/nursing/elder/' + ids,
    method: 'delete'
  })
}
