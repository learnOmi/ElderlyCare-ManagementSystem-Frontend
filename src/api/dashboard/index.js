import request from '@/utils/request'

// 获取工作台统计数据
export function getStatistics() {
  return request({
    url: '/dashboard/statistics',
    method: 'get'
  })
}

// 获取入住趋势数据
export function getEnterTrend() {
  return request({
    url: '/dashboard/enterTrend',
    method: 'get'
  })
}

// 获取护理等级分布数据
export function getNursingLevelDistribution() {
  return request({
    url: '/dashboard/nursingLevelDistribution',
    method: 'get'
  })
}

// 获取最近预约列表
export function getRecentAppointment() {
  return request({
    url: '/dashboard/recentAppointment',
    method: 'get'
  })
}

// 获取待办任务列表
export function getTodoTask() {
  return request({
    url: '/dashboard/todoTask',
    method: 'get'
  })
}
