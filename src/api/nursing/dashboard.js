import request from '@/utils/request'

export function getDashboardStats() {
  return request({
    url: '/nursing/dashboard/stats',
    method: 'get'
  })
}

export function getCheckInTrend(query) {
  return request({
    url: '/nursing/dashboard/checkInTrend',
    method: 'get',
    params: query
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

export function getElderRankDistribution() {
  return request({
    url: '/nursing/dashboard/elderRankDistribution',
    method: 'get'
  })
}

export function getElderAgeDistribution() {
  return request({
    url: '/nursing/dashboard/elderAgeDistribution',
    method: 'get'
  })
}

export function getBacklogList() {
  return request({
    url: '/nursing/dashboard/backlog',
    method: 'get'
  })
}