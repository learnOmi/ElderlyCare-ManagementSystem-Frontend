import request from '@/utils/request'

export function getScreenStatistics() {
  return request({
    url: '/nursing/dataScreen/statistics',
    method: 'get'
  })
}

export function getEnterTrend(query) {
  return request({
    url: '/nursing/dataScreen/enterTrend',
    method: 'get',
    params: query
  })
}

export function getLevelDistribution() {
  return request({
    url: '/nursing/dataScreen/levelDistribution',
    method: 'get'
  })
}

export function getFloorOccupancy() {
  return request({
    url: '/nursing/dataScreen/floorOccupancy',
    method: 'get'
  })
}

export function getAlertTrend(query) {
  return request({
    url: '/nursing/dataScreen/alertTrend',
    method: 'get',
    params: query
  })
}

export function getServiceTypeData() {
  return request({
    url: '/nursing/dataScreen/serviceTypeData',
    method: 'get'
  })
}

export function getAgeDistribution() {
  return request({
    url: '/nursing/dataScreen/ageDistribution',
    method: 'get'
  })
}

export function getRealtimeEvents() {
  return request({
    url: '/nursing/dataScreen/realtimeEvents',
    method: 'get'
  })
}