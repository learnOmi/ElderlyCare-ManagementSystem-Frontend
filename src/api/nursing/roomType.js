import request from '@/utils/request'

// 查询房型列表
export function listRoomType(query) {
  return request({
    url: '/nursing/roomType/list',
    method: 'get',
    params: query
  })
}

// 查询房型详情
export function getRoomType(id) {
  return request({
    url: '/nursing/roomType/' + id,
    method: 'get'
  })
}

// 新增房型
export function addRoomType(data) {
  return request({
    url: '/nursing/roomType',
    method: 'post',
    data: data
  })
}

// 修改房型
export function updateRoomType(data) {
  return request({
    url: '/nursing/roomType',
    method: 'put',
    data: data
  })
}

// 删除房型
export function delRoomType(id) {
  return request({
    url: '/nursing/roomType/' + id,
    method: 'delete'
  })
}

// 查询全部房型（下拉框用）
export function listRoomTypeAll() {
  return request({
    url: '/nursing/roomType/listAll',
    method: 'get'
  })
}
