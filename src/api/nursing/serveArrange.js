import request from '@/utils/request'

export function listServeArrange(query) {
  return request({
    url: '/nursing/serveArrange/list',
    method: 'get',
    params: query
  })
}

export function getServeArrange(id) {
  return request({
    url: '/nursing/serveArrange/' + id,
    method: 'get'
  })
}

export function addServeArrange(data) {
  return request({
    url: '/nursing/serveArrange',
    method: 'post',
    data: data
  })
}

export function updateServeArrange(data) {
  return request({
    url: '/nursing/serveArrange',
    method: 'put',
    data: data
  })
}

export function delServeArrange(ids) {
  return request({
    url: '/nursing/serveArrange/' + ids,
    method: 'delete'
  })
}