
// ==========================================
// 仪表盘常量配置
// 包含：统计数据、模拟数据、字典配置等
// ==========================================

// ---------- 数据概览 - 老人数量 ----------
export const OLDMAN_NUM = {
  total: '643',
  data: [
    { value: 21, name: '外出中' },
    { value: 622, name: '在院中' }
  ]
}

// ---------- 数据概览 - 床位数量 ----------
export const BED_NUM = {
  total: '812',
  data: [
    { value: 169, name: '空闲中' },
    { value: 643, name: '入住中' }
  ]
}

// ---------- 数据概览 - 服务单数量 ----------
export const SERVE_NUM = {
  total: 100.05,
  data: [
    { value: 6.17, name: '护理计划外' },
    { value: 93.88, name: '护理计划内' }
  ]
}

// ---------- 数据概览 - 员工数量 ----------
export const STAFF_NUM = {
  total: 202,
  data: [
    { value: 18, name: '管理层' },
    { value: 184, name: '普通员工' }
  ]
}

// ---------- 数据概览 - 收入金额 ----------
export const MONEY_NUM = {
  total: 401.23,
  data: [
    { value: 92.59, name: '服务费用' },
    { value: 308.64, name: '月度费用' }
  ]
}

// ---------- 图表时间维度 ----------
// 今日24小时
export const TODAY_TIME = [
  '0:00', '1:00', '2:00', '3:00', '4:00', '5:00',
  '6:00', '7:00', '8:00', '9:00', '10:00', '11:00',
  '12:00', '13:00', '14:00', '15:00', '16:00', '17:00',
  '18:00', '19:00', '20:00', '21:00', '22:00', '23:00'
]

// 本周7天
export const WEEK_DATA = ['周一', '周二', '周三', '周四', '周五', '周六', '周日']

// ---------- 收益情况数据 ----------
export const INCOME_DATA = {
  // 今日
  today: {
    incomeData: [
      0.0, 0.0, 0.0, 0.0, 0.0, 629.22, 450, 480.45, 2032.22, 5900.12, 4569, 3476,
      1020.22, 2409.39, 3647.13, 3838.2, 2232.29, 1753.45, 2777.93, 2459.27,
      2495.92, 722.8, 489.22, 0.0
    ],
    refundData: [
      0.0, 0.0, 0.0, 0.0, 0.0, 110, 200, 1300, 3799.22, 3567.23, 2200, 1387,
      374.33, 2389.38, 4877.13, 2890.22, 1343.73, 1347.69, 1351.83, 350.27,
      2342.86, 346.06, 350.88, 0.0
    ]
  },
  // 本周
  week: {
    incomeData: ['14248', '13593', '14297', '13929', '14919', '13932', '14066'],
    refundData: ['3393', '3024', '2970', '3254', '3170', '3223', '2964']
  }
}

// ---------- 入退情况数据 ----------
export const CHECK_IN_OUT_DATA = {
  today: {
    incomeData: [0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 0, 2, 4, 1, 4, 3, 0, 2, 3, 1, 1, 0, 0, 0],
    refundData: [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 1, 1, 1, 4, 4, 0, 0, 0, 0]
  },
  week: {
    incomeData: [24, 0, 14, 13, 11, 10, 20],
    refundData: [21, 17, 12, 13, 19, 24, 12]
  }
}

// ---------- 服务情况数据 ----------
export const SERVE_DATA = {
  today: [54, 64, 34, 50, 63, 89, 102, 132, 124, 179, 147, 142, 160, 99, 112, 138, 102, 167, 144, 122, 94, 63, 59, 52],
  week: [2492, 2656, 2789, 2578, 2656, 2767, 2521]
}

// ---------- 待办事项 ----------
export const BACKLOG_DATA = [
  {
    type: 3,
    num: 'RZ202310181126491',
    title: '刘信俊的入住申请',
    name: '宋湘婷',
    date: '2023-10-18 11:26:00'
  },
  {
    type: 3,
    num: 'RZ202310181144772',
    title: '李美治的入住申请',
    name: '王姿吟',
    date: '2023-10-18 11:44:00'
  },
  {
    type: 1,
    num: 'TZ202310181217777',
    title: '汤筠霞的退住申请',
    name: '马荣真',
    date: '2023-10-18 12:17:00'
  }
]

// ---------- 老人等级分布 ----------
export const ELDER_RANK_DATA = [
  { value: 43, name: '特级护理等级' },
  { value: 89, name: '一级护理等级' },
  { value: 192, name: '二级护理等级' },
  { value: 319, name: '三级护理等级' }
]

// ---------- 老人年龄分布 ----------
export const ELDER_AGE_DATA = {
  man: [19, 51, 124, 98, 7],
  woman: [22, 40, 164, 102, 16]
}

// ---------- 预约总览 ----------
export const SUBSCRIBE_DATA = [
  { type: 1, phone: '17062479244', name: '张伟', time: '09:00' },
  { type: 1, phone: '17395096135', name: '林建华', time: '12:00' },
  { type: 2, phone: '13470504971', name: '马荣真', time: '18:00' }
]

// ---------- Tab 配置 ----------
export const TAB_LIST = [
  { id: 0, name: '收益情况' },
  { id: 1, name: '入退情况' },
  { id: 2, name: '服务情况' }
]

// ---------- 时间维度选项 ----------
export const DATE_OPTIONS = ['今日', '本周', '本月']

// ---------- 快捷功能入口 ----------
export const QUICK_ENTRIES = [
  { name: '来访管理', path: '/appointment/comeVisit', icon: 'Calendar' },
  { name: '入住申请', path: '/enterQuit/enter', icon: 'Plus' },
  { name: '退住申请', path: '/enterQuit/quit', icon: 'Close' },
  { name: '床位预览', path: '/nursing/roomType', icon: 'House' },
  { name: '用户管理', path: '/system/user', icon: 'User' },
  { name: '护理等级', path: '/nursing/nursinglevel', icon: 'Star' },
  { name: '护理项目', path: '/nursing/project', icon: 'Document' },
  { name: '预警规则', path: '/nursing/alertRule', icon: 'Bell' }
]

// ---------- 状态颜色映射 ----------
export const STATUS_COLOR_MAP = {
  0: 'info',     // 待处理
  1: 'success',  // 已完成
  2: 'warning',  // 进行中
  3: 'danger'    // 已取消
}

// ---------- 待办类型映射 ----------
export const BACKLOG_TYPE_MAP = {
  1: { text: '退住申请', type: 'warning' },
  2: { text: '预约申请', type: 'info' },
  3: { text: '入住申请', type: 'success' }
}
