
// ==========================================
// 数据大屏常量配置
// ==========================================

// 顶部统计卡片数据
export const SCREEN_STATISTICS = {
  elderCount: { value: 643, label: '在院老人', icon: 'UserFilled', color: '#409EFF' },
  bedCount: { value: 812, label: '总床位数', icon: 'OfficeBuilding', color: '#67C23A' },
  occupancyRate: { value: 79.2, label: '入住率(%)', icon: 'TrendCharts', color: '#E6A23C' },
  staffCount: { value: 202, label: '护理人员', icon: 'Avatar', color: '#F56C6C' },
  serveOrders: { value: 10005, label: '本月服务单', icon: 'DocumentChecked', color: '#909399' },
  alertCount: { value: 12, label: '待处理预警', icon: 'BellFilled', color: '#F56C6C' }
}

// 入住趋势（月度）
export const ENTER_TREND_DATA = {
  months: ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'],
  enterData: [12, 18, 15, 22, 28, 24, 31, 35, 29, 26, 20, 18],
  quitData: [5, 8, 6, 10, 7, 9, 12, 8, 11, 6, 4, 7]
}

// 护理等级分布
export const LEVEL_DISTRIBUTION = [
  { value: 43, name: '特级护理' },
  { value: 89, name: '一级护理' },
  { value: 192, name: '二级护理' },
  { value: 186, name: '三级护理' },
  { value: 133, name: '四级护理' }
]

// 年龄段分布
export const AGE_DISTRIBUTION = {
  ranges: ['60岁以下', '60-70岁', '71-80岁', '81-90岁', '90岁以上'],
  male: [19, 51, 124, 98, 7],
  female: [22, 40, 164, 102, 16]
}

// 服务类型统计
export const SERVICE_TYPE_DATA = [
  { value: 335, name: '生活护理' },
  { value: 310, name: '医疗护理' },
  { value: 274, name: '康复护理' },
  { value: 235, name: '心理护理' },
  { value: 400, name: '其他服务' }
]

// 楼层入住热力图数据
export const FLOOR_OCCUPANCY = [
  { floor: '1层', total: 20, occupied: 18 },
  { floor: '2层', total: 25, occupied: 22 },
  { floor: '3层', total: 30, occupied: 25 },
  { floor: '4层', total: 28, occupied: 24 },
  { floor: '5层', total: 35, occupied: 30 }
]

// 预警趋势（近7日）
export const ALERT_TREND = {
  days: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
  highAlert: [3, 5, 2, 7, 4, 1, 2],
  mediumAlert: [8, 12, 6, 15, 10, 5, 7],
  lowAlert: [15, 20, 12, 25, 18, 10, 14]
}

// 实时动态（模拟）
export const REALTIME_EVENTS = [
  { time: '08:30', type: 'check_in', content: '张秀英完成晨间体温检测', level: 'success' },
  { time: '08:45', type: 'alert', content: '302床位心率异常预警', level: 'danger' },
  { time: '09:00', type: 'serve', content: '李建国服药护理服务执行中', level: 'primary' },
  { time: '09:15', type: 'meal', content: '午餐配送已开始', level: 'warning' },
  { time: '09:30', type: 'rehab', content: '王淑兰康复训练完成', level: 'success' },
  { time: '10:00', type: 'alert', content: '205床位离床超时提醒', level: 'danger' },
  { time: '10:15', type: 'serve', content: '赵德山血压监测服务执行中', level: 'primary' },
  { time: '10:30', type: 'check_in', content: '陈美华健康评估已完成', level: 'success' }
]
