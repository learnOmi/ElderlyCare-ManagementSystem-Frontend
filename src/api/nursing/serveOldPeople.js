import request from '@/utils/request'

export function listServeOldPeople(query) {
  return request({
    url: '/nursing/serveOldPeople/list',
    method: 'get',
    params: query
  })
}

export function getServeOldPeople(id) {
  return request({
    url: '/nursing/serveOldPeople/' + id,
    method: 'get'
  })
}

export function addServeOldPeople(data) {
  return request({
    url: '/nursing/serveOldPeople',
    method: 'post',
    data: data
  })
}

export function updateServeOldPeople(data) {
  return request({
    url: '/nursing/serveOldPeople',
    method: 'put',
    data: data
  })
}

export function delServeOldPeople(ids) {
  return request({
    url: '/nursing/serveOldPeople/' + ids,
    method: 'delete'
  })
}