import request from '@/utils/request'

export function getDashboardStat() {
  return request({
    url: '/nursing/dashboard/stat',
    method: 'get'
  })
}

export function getTrend(query) {
  return request({
    url: '/nursing/dashboard/trend',
    method: 'get',
    params: query
  })
}

export function getPie() {
  return request({
    url: '/nursing/dashboard/pie',
    method: 'get'
  })
}

export function getBar() {
  return request({
    url: '/nursing/dashboard/bar',
    method: 'get'
  })
}

export function getRadar() {
  return request({
    url: '/nursing/dashboard/radar',
    method: 'get'
  })
}

export function getServiceTrend(query) {
  return request({
    url: '/nursing/dashboard/serviceTrend',
    method: 'get',
    params: query
  })
}

export function getIncomeTrend(query) {
  return request({
    url: '/nursing/dashboard/incomeTrend',
    method: 'get',
    params: query
  })
}

export function getBacklogList() {
  return request({
    url: '/nursing/dashboard/backlog',
    method: 'get'
  })
}