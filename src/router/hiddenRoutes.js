/**
 * 养老护理模块隐藏路由配置
 * 说明：后端 getRouters 接口过滤了 visible='1' 的菜单，
 *       因此详情页等隐藏路由在此处集中配置
 * 路径规范：详情页使用独立路径，避免与菜单路由冲突
 */
export default [
  {
    path: '/nursing/elder/details',
    component: () => import('@/views/nursing/elder/details'),
    name: 'ElderDetails',
    meta: {
      title: '老人详情',
      activeMenu: '/nursing/elder/elderList',
      permissions: ['nursing:elder:list']
    }
  },
  {
    path: '/nursing/checkIn/details',
    component: () => import('@/views/nursing/checkIn/details'),
    name: 'CheckInDetails',
    meta: {
      title: '入住详情',
      activeMenu: '/nursing/elder/checkIn',
      permissions: ['nursing:checkIn:list']
    }
  }
]
