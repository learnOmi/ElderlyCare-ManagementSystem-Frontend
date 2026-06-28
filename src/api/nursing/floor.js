import request from '@/utils/request'

// 查询楼层列表
export function listFloor(query) {
  return request({
    url: '/nursing/floor/list',
    method: 'get',
    params: query
  })
}

// 查询楼层详情
export function getFloor(id) {
  return request({
    url: '/nursing/floor/' + id,
    method: 'get'
  })
}

// 新增楼层
export function addFloor(data) {
  return request({
    url: '/nursing/floor',
    method: 'post',
    data: data
  })
}

// 修改楼层
export function updateFloor(data) {
  return request({
    url: '/nursing/floor',
    method: 'put',
    data: data
  })
}

// 删除楼层
export function delFloor(id) {
  return request({
    url: '/nursing/floor/' + id,
    method: 'delete'
  })
}

// 获取楼层下的房间和床位（用于可视化展示）
export function getRoomBedList(floorId) {
  return request({
    url: '/nursing/floor/' + floorId + '/tree',
    method: 'get'
  })
}
