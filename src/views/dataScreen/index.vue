<template>
  <div class="data-screen" :class="{ 'screen-full': isFullScreen }">
    <!-- 顶部标题栏 -->
    <header class="screen-header">
      <div class="header-left">
        <el-icon class="logo-icon"><Monitor /></el-icon>
        <span class="screen-title">中州智慧养老数据大屏</span>
      </div>
      <div class="header-center">
        <h1 class="screen-main-title">中州智慧养老管理平台 · 实时运营看板</h1>
      </div>
      <div class="header-right">
        <span class="screen-time">{{ currentTime }}</span>
        <el-button
          :icon="isFullScreen ? 'FullScreen' : 'FullScreen'"
          circle
          size="small"
          class="fullscreen-btn"
          @click="toggleFullScreen"
        />
      </div>
    </header>

    <!-- 主内容区 -->
    <main class="screen-body">
      <!-- 左列 -->
      <section class="screen-col screen-left">
        <!-- 入住趋势 -->
        <div class="screen-panel trend-panel">
          <div class="panel-header">
            <span class="panel-title">📈 月度入退住趋势</span>
            <span class="panel-subtitle">单位：人</span>
          </div>
          <div ref="trendChartRef" class="chart-container"></div>
        </div>

        <!-- 护理等级分布 -->
        <div class="screen-panel level-panel">
          <div class="panel-header">
            <span class="panel-title">🏥 护理等级分布</span>
            <span class="panel-subtitle">在院老人</span>
          </div>
          <div ref="levelChartRef" class="chart-container"></div>
        </div>

        <!-- 楼层入住率 -->
        <div class="screen-panel floor-panel">
          <div class="panel-header">
            <span class="panel-title">🏢 楼层入住率</span>
            <span class="panel-subtitle">单位：张</span>
          </div>
          <div ref="floorChartRef" class="chart-container"></div>
        </div>
      </section>

      <!-- 中列 -->
      <section class="screen-col screen-center">
        <!-- 核心统计数字 -->
        <div class="stat-grid">
          <div
            v-for="(item, index) in statistics"
            :key="index"
            class="stat-card"
            :style="{ '--stat-color': item.color }"
          >
            <div class="stat-icon">
              <el-icon :size="28"><component :is="item.icon" /></el-icon>
            </div>
            <div class="stat-info">
              <div class="stat-value">{{ item.displayValue }}</div>
              <div class="stat-label">{{ item.label }}</div>
            </div>
          </div>
        </div>

        <!-- 实时动态 -->
        <div class="live-feed">
          <div class="panel-header">
            <span class="panel-title">🔔 实时动态</span>
            <span class="live-dot"></span>
          </div>
          <div class="feed-list">
            <div
              v-for="(event, index) in liveEvents"
              :key="index"
              class="feed-item"
              :class="'feed-' + event.level"
            >
              <span class="feed-time">{{ event.time }}</span>
              <span class="feed-content">{{ event.content }}</span>
            </div>
          </div>
        </div>
      </section>

      <!-- 右列 -->
      <section class="screen-col screen-right">
        <!-- 预警趋势 -->
        <div class="screen-panel alert-panel">
          <div class="panel-header">
            <span class="panel-title">⚠️ 本周预警趋势</span>
            <span class="panel-subtitle">单位：次</span>
          </div>
          <div ref="alertChartRef" class="chart-container"></div>
        </div>

        <!-- 服务类型分布 -->
        <div class="screen-panel service-panel">
          <div class="panel-header">
            <span class="panel-title">💊 服务类型占比</span>
            <span class="panel-subtitle">本月累计</span>
          </div>
          <div ref="serviceChartRef" class="chart-container"></div>
        </div>

        <!-- 老人年龄分布 -->
        <div class="screen-panel age-panel">
          <div class="panel-header">
            <span class="panel-title">👴 在院老人年龄分布</span>
            <span class="panel-subtitle">性别对比</span>
          </div>
          <div ref="ageChartRef" class="chart-container"></div>
        </div>
      </section>
    </main>

    <!-- 底部装饰线 -->
    <div class="screen-footer">
      <div class="footer-line"></div>
      <span class="footer-text">数据每 30 秒自动刷新 · 中州智慧养老管理平台</span>
      <div class="footer-line"></div>
    </div>
  </div>
</template>

<script setup name="DataScreen">
import { ref, reactive, computed, onMounted, onUnmounted, nextTick } from 'vue'
import { Monitor, UserFilled, OfficeBuilding, TrendCharts, Avatar, DocumentChecked, BellFilled, FullScreen } from '@element-plus/icons-vue'
import * as echarts from 'echarts/core'
import {
  TooltipComponent, LegendComponent, GridComponent, TitleComponent
} from 'echarts/components'
import {
  BarChart, LineChart, PieChart
} from 'echarts/charts'
import { CanvasRenderer } from 'echarts/renderers'
import {
  getScreenStatistics,
  getEnterTrend,
  getLevelDistribution,
  getFloorOccupancy,
  getAlertTrend,
  getServiceTypeData,
  getAgeDistribution,
  getRealtimeEvents
} from '@/api/nursing/dataScreen'

echarts.use([
  TooltipComponent, LegendComponent, GridComponent, TitleComponent,
  BarChart, LineChart, PieChart, CanvasRenderer
])

// ========== 全屏 ==========
const isFullScreen = ref(false)
function toggleFullScreen() {
  if (!document.fullscreenElement) {
    document.documentElement.requestFullscreen().then(() => { isFullScreen.value = true })
  } else {
    document.exitFullscreen().then(() => { isFullScreen.value = false })
  }
}

// ========== 实时时钟 ==========
const currentTime = computed(() => {
  const now = new Date()
  const pad = n => String(n).padStart(2, '0')
  return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())} ${pad(now.getHours())}:${pad(now.getMinutes())}:${pad(now.getSeconds())}`
})

// ========== 统计数据 ==========
const statistics = ref([])

// 默认统计数据（降级）
const defaultStatistics = [
  { value: 643, label: '在院老人', icon: 'UserFilled', color: '#409EFF', displayValue: 0 },
  { value: 812, label: '总床位数', icon: 'OfficeBuilding', color: '#67C23A', displayValue: 0 },
  { value: 79.2, label: '入住率(%)', icon: 'TrendCharts', color: '#E6A23C', displayValue: 0 },
  { value: 202, label: '护理人员', icon: 'Avatar', color: '#F56C6C', displayValue: 0 },
  { value: 10005, label: '本月服务单', icon: 'DocumentChecked', color: '#909399', displayValue: 0 },
  { value: 12, label: '待处理预警', icon: 'BellFilled', color: '#F56C6C', displayValue: 0 }
]

// 图表数据
const enterTrendData = ref(null)
const levelDistributionData = ref(null)
const serviceTypeData = ref(null)
const floorOccupancyData = ref(null)
const alertTrendData = ref(null)
const ageDistributionData = ref(null)

// 默认图表数据（降级）
const defaultEnterTrend = {
  months: ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月'],
  enterData: [12, 18, 15, 22, 28, 24, 31, 35, 29, 26, 20, 18],
  quitData: [5, 8, 6, 10, 7, 9, 12, 8, 11, 6, 4, 7]
}

const defaultLevelDistribution = [
  { value: 43, name: '特级护理' },
  { value: 89, name: '一级护理' },
  { value: 192, name: '二级护理' },
  { value: 186, name: '三级护理' },
  { value: 133, name: '四级护理' }
]

const defaultServiceTypeData = [
  { value: 335, name: '生活护理' },
  { value: 310, name: '医疗护理' },
  { value: 274, name: '康复护理' },
  { value: 235, name: '心理护理' },
  { value: 400, name: '其他服务' }
]

const defaultFloorOccupancy = [
  { floor: '1层', total: 20, occupied: 18 },
  { floor: '2层', total: 25, occupied: 22 },
  { floor: '3层', total: 30, occupied: 25 },
  { floor: '4层', total: 28, occupied: 24 },
  { floor: '5层', total: 35, occupied: 30 }
]

const defaultAlertTrend = {
  days: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
  highAlert: [3, 5, 2, 7, 4, 1, 2],
  mediumAlert: [8, 12, 6, 15, 10, 5, 7],
  lowAlert: [15, 20, 12, 25, 18, 10, 14]
}

const defaultAgeDistribution = {
  ranges: ['60岁以下', '60-70岁', '71-80岁', '81-90岁', '90岁以上'],
  male: [19, 51, 124, 98, 7],
  female: [22, 40, 164, 102, 16]
}

const defaultRealtimeEvents = [
  { time: '08:30', type: 'check_in', content: '张秀英完成晨间体温检测', level: 'success' },
  { time: '08:45', type: 'alert', content: '302床位心率异常预警', level: 'danger' },
  { time: '09:00', type: 'serve', content: '李建国服药护理服务执行中', level: 'primary' },
  { time: '09:15', type: 'meal', content: '午餐配送已开始', level: 'warning' },
  { time: '09:30', type: 'rehab', content: '王淑兰康复训练完成', level: 'success' },
  { time: '10:00', type: 'alert', content: '205床位离床超时提醒', level: 'danger' },
  { time: '10:15', type: 'serve', content: '赵德山血压监测服务执行中', level: 'primary' },
  { time: '10:30', type: 'check_in', content: '陈美华健康评估已完成', level: 'success' }
]

// 数字滚动动画
function animateNumbers(data) {
  data.forEach(stat => {
    const target = stat.value
    const duration = 1500
    const start = performance.now()
    const isDecimal = typeof target === 'number' && String(target).includes('.')

    function step(timestamp) {
      const progress = Math.min((timestamp - start) / duration, 1)
      const eased = 1 - Math.pow(1 - progress, 3)
      const current = target * eased
      stat.displayValue = isDecimal ? current.toFixed(1) : Math.floor(current).toLocaleString()
      if (progress < 1) requestAnimationFrame(step)
    }
    requestAnimationFrame(step)
  })
}

// ========== 图表配置工厂 ==========
const GRADIENT_START = ['#00F2FE', '#4FACFE', '#7B61FF', '#FF6B6B', '#FFD93D', '#6BCB77']

function getTrendOption(data) {
  return {
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(0, 20, 40, 0.85)',
      borderColor: 'rgba(0, 242, 254, 0.3)',
      textStyle: { color: '#fff', fontSize: 12 }
    },
    legend: {
      data: ['入住', '退住'],
      textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 },
      top: 0, right: 10
    },
    grid: { left: 40, right: 20, top: 30, bottom: 25 },
    xAxis: {
      type: 'category', data: data.months,
      axisLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.15)' } },
      axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 },
      axisTick: { show: false }
    },
    yAxis: {
      type: 'value',
      splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.06)' } },
      axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 }
    },
    series: [
      {
        name: '入住', type: 'line', smooth: true, symbol: 'circle', symbolSize: 6,
        data: data.enterData,
        itemStyle: { color: GRADIENT_START[0] },
        lineStyle: { width: 2, color: GRADIENT_START[0] },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: GRADIENT_START[0] + '40' },
            { offset: 1, color: GRADIENT_START[0] + '00' }
          ])
        }
      },
      {
        name: '退住', type: 'line', smooth: true, symbol: 'circle', symbolSize: 6,
        data: data.quitData,
        itemStyle: { color: GRADIENT_START[3] },
        lineStyle: { width: 2, color: GRADIENT_START[3] },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: GRADIENT_START[3] + '30' },
            { offset: 1, color: GRADIENT_START[3] + '00' }
          ])
        }
      }
    ]
  }
}

function getPieOption(data, colors) {
  return {
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(0, 20, 40, 0.85)',
      borderColor: 'rgba(0, 242, 254, 0.3)',
      textStyle: { color: '#fff', fontSize: 12 }
    },
    legend: {
      orient: 'vertical', right: 10, top: 'center',
      textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 },
      itemWidth: 10, itemHeight: 10
    },
    series: [{
      type: 'pie', radius: ['45%', '70%'], center: ['35%', '50%'],
      avoidLabelOverlap: false,
      itemStyle: { borderRadius: 4, borderColor: 'rgba(0, 20, 40, 0.8)', borderWidth: 2 },
      label: { show: false },
      emphasis: {
        label: { show: true, fontSize: 14, fontWeight: 'bold', color: '#fff' }
      },
      data,
      color: colors || GRADIENT_START
    }]
  }
}

function getBarOption(data, series) {
  return {
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(0, 20, 40, 0.85)',
      borderColor: 'rgba(0, 242, 254, 0.3)',
      textStyle: { color: '#fff', fontSize: 12 },
      axisPointer: { type: 'shadow' }
    },
    legend: {
      data: series.map(s => s.name),
      textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 },
      top: 0
    },
    grid: { left: 50, right: 20, top: 35, bottom: 20 },
    xAxis: {
      type: 'value',
      splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.06)' } },
      axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 }
    },
    yAxis: {
      type: 'category',
      data: data.map(d => d.label).reverse(),
      axisLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.15)' } },
      axisLabel: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 }
    },
    series: series.map(s => ({
      ...s,
      data: s.data.map(d => d.value).reverse(),
      itemStyle: {
        color: s.color,
        borderRadius: s.radius || 0
      },
      barWidth: 14
    }))
  }
}

// ========== 图表实例 ==========
const trendChartRef = ref(null)
const levelChartRef = ref(null)
const floorChartRef = ref(null)
const alertChartRef = ref(null)
const serviceChartRef = ref(null)
const ageChartRef = ref(null)
let charts = []

function initChart(dom, option) {
  if (!dom) return null
  const chart = echarts.init(dom)
  chart.setOption(option)
  return chart
}

// ========== 实时动态 ==========
const liveEvents = ref([])
let feedIndex = 0
let refreshTimer = null
let eventTimer = null

// 获取趋势数据
function getTrendData() {
  return enterTrendData.value || defaultEnterTrend
}

// 获取楼层数据
function getFloorData() {
  return floorOccupancyData.value || defaultFloorOccupancy
}

// 获取预警趋势数据
function getAlertTrendData() {
  return alertTrendData.value || defaultAlertTrend
}

// 获取年龄分布数据
function getAgeData() {
  return ageDistributionData.value || defaultAgeDistribution
}

// 加载所有数据
function loadAllData() {
  Promise.all([
    getScreenStatistics(),
    getEnterTrend({ dateRange: 'month' }),
    getLevelDistribution(),
    getFloorOccupancy(),
    getAlertTrend({ dateRange: 'week' }),
    getServiceTypeData(),
    getAgeDistribution(),
    getRealtimeEvents()
  ]).then(([statsRes, trendRes, levelRes, floorRes, alertRes, serviceRes, ageRes, eventsRes]) => {
    // 统计数据
    const statsData = statsRes.data || {}
    statistics.value = [
      { value: statsData.elderCount || 643, label: '在院老人', icon: 'UserFilled', color: '#409EFF', displayValue: 0 },
      { value: statsData.bedCount || 812, label: '总床位数', icon: 'OfficeBuilding', color: '#67C23A', displayValue: 0 },
      { value: statsData.occupancyRate || 79.2, label: '入住率(%)', icon: 'TrendCharts', color: '#E6A23C', displayValue: 0 },
      { value: statsData.staffCount || 202, label: '护理人员', icon: 'Avatar', color: '#F56C6C', displayValue: 0 },
      { value: statsData.serveOrders || 10005, label: '本月服务单', icon: 'DocumentChecked', color: '#909399', displayValue: 0 },
      { value: statsData.alertCount || 12, label: '待处理预警', icon: 'BellFilled', color: '#F56C6C', displayValue: 0 }
    ]

    // 图表数据
    enterTrendData.value = trendRes.data || defaultEnterTrend
    levelDistributionData.value = levelRes.data || defaultLevelDistribution
    serviceTypeData.value = serviceRes.data || defaultServiceTypeData
    floorOccupancyData.value = floorRes.data || defaultFloorOccupancy
    alertTrendData.value = alertRes.data || defaultAlertTrend
    ageDistributionData.value = ageRes.data || defaultAgeDistribution

    // 实时事件
    liveEvents.value = eventsRes.data || [...defaultRealtimeEvents]

    setTimeout(() => {
      animateNumbers(statistics.value)
      updateCharts()
    }, 300)
  }).catch(() => {
    statistics.value = [...defaultStatistics]
    liveEvents.value = [...defaultRealtimeEvents]
    setTimeout(() => {
      animateNumbers(statistics.value)
      updateCharts()
    }, 300)
  })
}

// 更新图表
function updateCharts() {
  if (trendChartRef.value) {
    const trendChart = echarts.init(trendChartRef.value)
    trendChart.setOption(getTrendOption(getTrendData()))
    charts.push(trendChart)
  }

  if (levelChartRef.value) {
    const levelChart = echarts.init(levelChartRef.value)
    levelChart.setOption(getPieOption(levelDistributionData.value || defaultLevelDistribution))
    charts.push(levelChart)
  }

  if (serviceChartRef.value) {
    const serviceChart = echarts.init(serviceChartRef.value)
    serviceChart.setOption(getPieOption(serviceTypeData.value || defaultServiceTypeData))
    charts.push(serviceChart)
  }

  // 楼层柱状图
  if (floorChartRef.value) {
    const floorChart = echarts.init(floorChartRef.value)
    const floorData = getFloorData()
    floorChart.setOption({
      tooltip: {
        trigger: 'axis',
        backgroundColor: 'rgba(0, 20, 40, 0.85)',
        borderColor: 'rgba(0, 242, 254, 0.3)',
        textStyle: { color: '#fff', fontSize: 12 },
        axisPointer: { type: 'shadow' }
      },
      legend: {
        data: ['已入住', '空置'],
        textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 },
        top: 0
      },
      grid: { left: 50, right: 20, top: 35, bottom: 20 },
      xAxis: {
        type: 'value',
        splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.06)' } },
        axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 }
      },
      yAxis: {
        type: 'category',
        data: floorData.map(d => d.floor).reverse(),
        axisLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.15)' } },
        axisLabel: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 }
      },
      series: [
        {
          name: '已入住', type: 'bar',
          data: floorData.map(d => d.occupied).reverse(),
          itemStyle: {
            color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
              { offset: 0, color: GRADIENT_START[1] },
              { offset: 1, color: GRADIENT_START[0] }
            ]),
            borderRadius: [0, 4, 4, 0]
          },
          barWidth: 14
        },
        {
          name: '空置', type: 'bar',
          data: floorData.map(d => d.total - d.occupied).reverse(),
          itemStyle: { color: 'rgba(255, 255, 255, 0.08)', borderRadius: [0, 4, 4, 0] },
          barWidth: 14
        }
      ]
    })
    charts.push(floorChart)
  }

  // 预警趋势
  if (alertChartRef.value) {
    const alertChart = echarts.init(alertChartRef.value)
    const alertData = getAlertTrendData()
    alertChart.setOption({
      tooltip: {
        trigger: 'axis',
        backgroundColor: 'rgba(0, 20, 40, 0.85)',
        borderColor: 'rgba(0, 242, 254, 0.3)',
        textStyle: { color: '#fff', fontSize: 12 }
      },
      legend: {
        data: ['高危', '中级', '低危'],
        textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 10 },
        top: 0, right: 10
      },
      grid: { left: 40, right: 20, top: 30, bottom: 25 },
      xAxis: {
        type: 'category', boundaryGap: false,
        data: alertData.days,
        axisLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.15)' } },
        axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 },
        axisTick: { show: false }
      },
      yAxis: {
        type: 'value',
        splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.06)' } },
        axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 }
      },
      series: [
        {
          name: '高危', type: 'line', stack: 'total', smooth: true, symbol: 'none',
          lineStyle: { width: 1 }, data: alertData.highAlert,
          areaStyle: { color: GRADIENT_START[3] + '80' }
        },
        {
          name: '中级', type: 'line', stack: 'total', smooth: true, symbol: 'none',
          lineStyle: { width: 1 }, data: alertData.mediumAlert,
          areaStyle: { color: GRADIENT_START[4] + '60' }
        },
        {
          name: '低危', type: 'line', stack: 'total', smooth: true, symbol: 'none',
          lineStyle: { width: 1 }, data: alertData.lowAlert,
          areaStyle: { color: GRADIENT_START[0] + '40' }
        }
      ]
    })
    charts.push(alertChart)
  }

  // 年龄分布柱状图
  if (ageChartRef.value) {
    const ageChart = echarts.init(ageChartRef.value)
    const ageData = getAgeData()
    ageChart.setOption({
      tooltip: {
        trigger: 'axis',
        backgroundColor: 'rgba(0, 20, 40, 0.85)',
        borderColor: 'rgba(0, 242, 254, 0.3)',
        textStyle: { color: '#fff', fontSize: 12 }
      },
      legend: {
        data: ['男', '女'],
        textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 },
        top: 0
      },
      grid: { left: 50, right: 15, top: 30, bottom: 20 },
      xAxis: {
        type: 'category', data: ageData.ranges,
        axisLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.15)' } },
        axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 },
        axisTick: { show: false }
      },
      yAxis: {
        type: 'value',
        splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.06)' } },
        axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 }
      },
      series: [
        {
          name: '男', type: 'bar', data: ageData.male,
          itemStyle: {
            color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
              { offset: 0, color: GRADIENT_START[0] },
              { offset: 1, color: GRADIENT_START[0] + '40' }
            ]),
            borderRadius: [4, 4, 0, 0]
          },
          barWidth: 16
        },
        {
          name: '女', type: 'bar', data: ageData.female,
          itemStyle: {
            color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
              { offset: 0, color: GRADIENT_START[3] },
              { offset: 1, color: GRADIENT_START[3] + '40' }
            ]),
            borderRadius: [4, 4, 0, 0]
          },
          barWidth: 16
        }
      ]
    })
    charts.push(ageChart)
  }
}

// ========== 初始化 ==========
onMounted(() => {
  nextTick(() => {
    loadAllData()

    eventTimer = setInterval(() => {
      feedIndex = (feedIndex + 1) % (liveEvents.value.length || defaultRealtimeEvents.length)
      const events = liveEvents.value.length > 0 ? liveEvents.value : defaultRealtimeEvents
      liveEvents.value.unshift({ ...events[feedIndex] })
      if (liveEvents.value.length > 8) liveEvents.value.pop()
    }, 4000)
  })

  refreshTimer = setInterval(loadAllData, 30000)

  document.addEventListener('fullscreenchange', () => {
    isFullScreen.value = !!document.fullscreenElement
  })
})

onUnmounted(() => {
  charts.forEach(c => c && c.dispose())
  if (refreshTimer) clearInterval(refreshTimer)
  if (eventTimer) clearInterval(eventTimer)
})
</script>

<style lang="scss" scoped>
// ========== 全局变量 ==========
$bg-primary: #0a0e27;
$bg-secondary: #0f1535;
$border-color: rgba(0, 242, 254, 0.15);
$text-primary: rgba(255, 255, 255, 0.9);
$text-secondary: rgba(255, 255, 255, 0.55);
$accent: #00F2FE;
$accent-blue: #4FACFE;

// ========== 外层容器 ==========
.data-screen {
  min-height: 100vh;
  background: $bg-primary;
  color: $text-primary;
  font-family: 'PingFang SC', 'Microsoft YaHei', sans-serif;
  overflow-x: hidden;
  position: relative;

  // 背景网格装饰
  &::before {
    content: '';
    position: fixed;
    inset: 0;
    background-image:
      linear-gradient(rgba(0, 242, 254, 0.03) 1px, transparent 1px),
      linear-gradient(90deg, rgba(0, 242, 254, 0.03) 1px, transparent 1px);
    background-size: 60px 60px;
    pointer-events: none;
    z-index: 0;
  }
}

.screen-full {
  .screen-header,
  .screen-footer { display: none; }
}

// ========== 顶部标题栏 ==========
.screen-header {
  position: relative;
  z-index: 10;
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 64px;
  padding: 0 32px;
  background: linear-gradient(180deg, rgba(0, 20, 60, 0.95) 0%, rgba(0, 10, 30, 0.6) 100%);
  border-bottom: 1px solid $border-color;

  .header-left {
    display: flex;
    align-items: center;
    gap: 12px;
    .logo-icon {
      font-size: 28px;
      color: $accent;
    }
    .screen-title {
      font-size: 16px;
      font-weight: 600;
      color: $accent;
      letter-spacing: 2px;
    }
  }

  .header-center {
    .screen-main-title {
      font-size: 22px;
      font-weight: 700;
      margin: 0;
      background: linear-gradient(90deg, $accent, $accent-blue, #B088FF);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
      letter-spacing: 4px;
      text-align: center;
    }
  }

  .header-right {
    display: flex;
    align-items: center;
    gap: 16px;
    .screen-time {
      font-size: 14px;
      color: $accent;
      font-family: 'Courier New', monospace;
      letter-spacing: 1px;
    }
    .fullscreen-btn {
      border-color: $border-color;
      color: $accent;
      &:hover {
        background: rgba(0, 242, 254, 0.1);
        border-color: $accent;
      }
    }
  }
}

// ========== 主内容区 ==========
.screen-body {
  position: relative;
  z-index: 1;
  display: flex;
  gap: 16px;
  padding: 16px 24px;
  height: calc(100vh - 112px);
}

.screen-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.screen-left { flex: 0 0 28%; min-width: 0; }
.screen-center { flex: 1 1 44%; min-width: 0; }
.screen-right { flex: 0 0 28%; min-width: 0; }

// ========== 通用面板 ==========
.screen-panel {
  background: linear-gradient(135deg, rgba(15, 21, 53, 0.9) 0%, rgba(10, 14, 39, 0.95) 100%);
  border: 1px solid $border-color;
  border-radius: 8px;
  padding: 12px 16px;
  flex: 1;
  min-height: 0;
  position: relative;
  overflow: hidden;

  // 四角装饰
  &::before {
    content: '';
    position: absolute;
    top: 0; left: 0;
    width: 20px; height: 20px;
    border-top: 2px solid $accent;
    border-left: 2px solid $accent;
  }
  &::after {
    content: '';
    position: absolute;
    bottom: 0; right: 0;
    width: 20px; height: 20px;
    border-bottom: 2px solid $accent;
    border-right: 2px solid $accent;
  }

  .panel-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 8px;
    .panel-title {
      font-size: 14px;
      font-weight: 600;
      color: $text-primary;
    }
    .panel-subtitle {
      font-size: 11px;
      color: $text-secondary;
    }
  }

  .chart-container {
    width: 100%;
    height: calc(100% - 30px);
    min-height: 140px;
  }
}

// ========== 中列 - 统计卡片 ==========
.stat-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 12px;
  flex-shrink: 0;
}

.stat-card {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 14px 16px;
  background: linear-gradient(135deg, rgba(15, 21, 53, 0.9) 0%, rgba(10, 14, 39, 0.95) 100%);
  border: 1px solid $border-color;
  border-radius: 8px;
  border-left: 3px solid var(--stat-color);
  transition: all 0.3s;

  &:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 20px rgba(0, 242, 254, 0.1);
  }

  .stat-icon {
    width: 42px;
    height: 42px;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 8px;
    background: rgba(0, 242, 254, 0.08);
    color: var(--stat-color);
    flex-shrink: 0;
  }

  .stat-info {
    min-width: 0;
    .stat-value {
      font-size: 22px;
      font-weight: 700;
      color: var(--stat-color);
      font-family: 'Courier New', monospace;
      line-height: 1.2;
    }
    .stat-label {
      font-size: 12px;
      color: $text-secondary;
      margin-top: 2px;
    }
  }
}

// ========== 实时动态 ==========
.live-feed {
  flex: 1;
  min-height: 0;
  background: linear-gradient(135deg, rgba(15, 21, 53, 0.9) 0%, rgba(10, 14, 39, 0.95) 100%);
  border: 1px solid $border-color;
  border-radius: 8px;
  padding: 12px 16px;
  display: flex;
  flex-direction: column;
  overflow: hidden;

  .panel-header {
    display: flex;
    align-items: center;
    gap: 8px;
    margin-bottom: 10px;
    .live-dot {
      display: inline-block;
      width: 6px;
      height: 6px;
      border-radius: 50%;
      background: #F56C6C;
      animation: pulse 1.5s infinite;
    }
  }

  .feed-list {
    flex: 1;
    overflow: hidden;
    display: flex;
    flex-direction: column;
    gap: 6px;
  }

  .feed-item {
    display: flex;
    align-items: center;
    gap: 10px;
    padding: 8px 10px;
    border-radius: 4px;
    background: rgba(255, 255, 255, 0.02);
    font-size: 12px;
    transition: all 0.3s;
    animation: slideIn 0.4s ease-out;

    .feed-time {
      color: $accent;
      font-family: 'Courier New', monospace;
      flex-shrink: 0;
      font-size: 11px;
    }
    .feed-content {
      color: $text-secondary;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    &.feed-success .feed-content { color: #67C23A; }
    &.feed-danger .feed-content { color: #F56C6C; }
    &.feed-primary .feed-content { color: #409EFF; }
    &.feed-warning .feed-content { color: #E6A23C; }
  }
}

// ========== 底部 ==========
.screen-footer {
  position: relative;
  z-index: 10;
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 8px 32px;
  background: linear-gradient(0deg, rgba(0, 20, 60, 0.9) 0%, rgba(0, 10, 30, 0.5) 100%);
  border-top: 1px solid $border-color;

  .footer-line {
    flex: 1;
    height: 1px;
    background: linear-gradient(90deg, transparent, $border-color, transparent);
  }

  .footer-text {
    font-size: 11px;
    color: $text-secondary;
    white-space: nowrap;
    letter-spacing: 1px;
  }
}

// ========== 动画 ==========
@keyframes pulse {
  0%, 100% { opacity: 1; transform: scale(1); }
  50% { opacity: 0.4; transform: scale(1.5); }
}

@keyframes slideIn {
  from { opacity: 0; transform: translateX(-10px); }
  to { opacity: 1; transform: translateX(0); }
}

// ========== 响应式 ==========
@media (max-width: 1400px) {
  .screen-body { padding: 12px 16px; gap: 12px; }
  .stat-grid { grid-template-columns: repeat(3, 1fr); gap: 8px; }
  .stat-card { padding: 10px 12px; }
  .stat-value { font-size: 18px !important; }
}

@media (max-width: 1024px) {
  .screen-body {
    flex-direction: column;
    height: auto;
  }
  .screen-left, .screen-center, .screen-right {
    flex: none;
    width: 100%;
  }
  .stat-grid { grid-template-columns: repeat(2, 1fr); }
  .screen-panel { min-height: 200px; }
}
</style>
