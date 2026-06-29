import request from '@/utils/request'

// 查询设备列表
export function listDevice(query) {
  return request({
    url: '/nursing/device/list',
    method: 'get',
    params: query
  })
}

// 查询设备详情
export function getDevice(id) {
  return request({
    url: '/nursing/device/' + id,
    method: 'get'
  })
}

// 新增设备
export function addDevice(data) {
  return request({
    url: '/nursing/device',
    method: 'post',
    data: data
  })
}

// 修改设备
export function updateDevice(data) {
  return request({
    url: '/nursing/device',
    method: 'put',
    data: data
  })
}

// 删除设备
export function delDevice(id) {
  return request({
    url: '/nursing/device/' + id,
    method: 'delete'
  })
}

// 查询设备实时数据
export function getDeviceData(id) {
  return request({
    url: '/nursing/device/data/' + id,
    method: 'get'
  })
}

// 绑定设备到床位
export function bindDeviceBed(data) {
  return request({
    url: '/nursing/device/bindBed',
    method: 'put',
    data: data
  })
}

// 解绑设备
export function unbindDevice(id) {
  return request({
    url: '/nursing/device/unbind/' + id,
    method: 'put'
  })
}

// 查询设备历史数据
export function getDeviceHistory(id, query) {
  return request({
    url: '/nursing/device/history/' + id,
    method: 'get',
    params: query
  })
}
