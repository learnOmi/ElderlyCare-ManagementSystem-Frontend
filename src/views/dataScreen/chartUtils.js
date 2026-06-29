import * as echarts from 'echarts/core'
import {
  TooltipComponent,
  LegendComponent,
  GridComponent,
  TitleComponent
} from 'echarts/components'
import {
  BarChart,
  LineChart,
  PieChart,
  RadarChart
} from 'echarts/charts'
import { CanvasRenderer } from 'echarts/renderers'

echarts.use([
  TooltipComponent, LegendComponent, GridComponent, TitleComponent,
  BarChart, LineChart, PieChart, RadarChart, CanvasRenderer
])

// 大屏配色方案（深色主题）
const THEME_COLORS = ['#00F2FE', '#4FACFE', '#7B61FF', '#FF6B6B', '#FFD93D', '#6BCB77']
const GRADIENT_START = ['#00F2FE', '#4FACFE', '#7B61FF', '#FF6B6B', '#FFD93D', '#6BCB77']
const GRADIENT_END = ['#4FACFE', '#00F2FE', '#B088FF', '#FF8A8A', '#FFE599', '#A8E6CF']

/**
 * 统计数字动画配置
 */
export function getCounterAnimation(duration = 2000) {
  return {
    animation: true,
    animationDuration: duration,
    animationEasing: 'cubicOut'
  }
}

/**
 * 入住趋势折线图配置
 */
export function getEnterTrendOption(data) {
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
      top: 0,
      right: 10
    },
    grid: { left: 40, right: 20, top: 30, bottom: 25 },
    xAxis: {
      type: 'category',
      data: data.months,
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
        name: '入住',
        type: 'line',
        smooth: true,
        symbol: 'circle',
        symbolSize: 6,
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
        name: '退住',
        type: 'line',
        smooth: true,
        symbol: 'circle',
        symbolSize: 6,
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

/**
 * 护理等级分布饼图配置
 */
export function getLevelPieOption(data) {
  return {
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(0, 20, 40, 0.85)',
      borderColor: 'rgba(0, 242, 254, 0.3)',
      textStyle: { color: '#fff', fontSize: 12 }
    },
    legend: {
      orient: 'vertical',
      right: 10,
      top: 'center',
      textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 },
      itemWidth: 10,
      itemHeight: 10
    },
    series: [{
      type: 'pie',
      radius: ['45%', '70%'],
      center: ['35%', '50%'],
      avoidLabelOverlap: false,
      itemStyle: {
        borderRadius: 4,
        borderColor: 'rgba(0, 20, 40, 0.8)',
        borderWidth: 2
      },
      label: { show: false },
      emphasis: {
        label: {
          show: true,
          fontSize: 14,
          fontWeight: 'bold',
          color: '#fff'
        }
      },
      data: data,
      color: THEME_COLORS
    }]
  }
}

/**
 * 服务类型环形图配置
 */
export function getServicePieOption(data) {
  return {
    tooltip: {
      trigger: 'item',
      backgroundColor: 'rgba(0, 20, 40, 0.85)',
      borderColor: 'rgba(0, 242, 254, 0.3)',
      textStyle: { color: '#fff', fontSize: 12 }
    },
    legend: {
      orient: 'vertical',
      right: 5,
      top: 'center',
      textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 10 },
      itemWidth: 8,
      itemHeight: 8
    },
    series: [{
      type: 'pie',
      radius: ['55%', '75%'],
      center: ['35%', '50%'],
      itemStyle: {
        borderRadius: 3,
        borderColor: 'rgba(0, 20, 40, 0.9)',
        borderWidth: 2
      },
      label: { show: false },
      data: data,
      color: [GRADIENT_START[4], GRADIENT_START[1], GRADIENT_START[5], GRADIENT_START[2], GRADIENT_START[3]]
    }]
  }
}

/**
 * 楼层入住率柱状图配置
 */
export function getFloorBarOption(data) {
  return {
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(0, 20, 40, 0.85)',
      borderColor: 'rgba(0, 242, 254, 0.3)',
      textStyle: { color: '#fff', fontSize: 12 },
      axisPointer: { type: 'shadow' }
    },
    grid: { left: 50, right: 20, top: 10, bottom: 20 },
    xAxis: {
      type: 'value',
      max: 'dataMax',
      splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.06)' } },
      axisLabel: { color: 'rgba(255, 255, 255, 0.5)', fontSize: 10 }
    },
    yAxis: {
      type: 'category',
      data: data.map(d => d.floor).reverse(),
      axisLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.15)' } },
      axisLabel: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 11 }
    },
    series: [
      {
        name: '已入住',
        type: 'bar',
        data: data.map(d => d.occupied).reverse(),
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
        name: '空置',
        type: 'bar',
        data: data.map(d => d.total - d.occupied).reverse(),
        itemStyle: {
          color: 'rgba(255, 255, 255, 0.08)',
          borderRadius: [0, 4, 4, 0]
        },
        barWidth: 14
      }
    ]
  }
}

/**
 * 预警趋势面积图配置
 */
export function getAlertTrendOption(data) {
  return {
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(0, 20, 40, 0.85)',
      borderColor: 'rgba(0, 242, 254, 0.3)',
      textStyle: { color: '#fff', fontSize: 12 }
    },
    legend: {
      data: ['高危', '中级', '低危'],
      textStyle: { color: 'rgba(255, 255, 255, 0.6)', fontSize: 10 },
      top: 0,
      right: 10
    },
    grid: { left: 35, right: 15, top: 25, bottom: 20 },
    xAxis: {
      type: 'category',
      boundaryGap: false,
      data: data.days,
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
        name: '高危',
        type: 'line',
        stack: 'total',
        smooth: true,
        symbol: 'none',
        lineStyle: { width: 1 },
        data: data.highAlert,
        areaStyle: { color: GRADIENT_START[3] + '80' }
      },
      {
        name: '中级',
        type: 'line',
        stack: 'total',
        smooth: true,
        symbol: 'none',
        lineStyle: { width: 1 },
        data: data.mediumAlert,
        areaStyle: { color: GRADIENT_START[4] + '60' }
      },
      {
        name: '低危',
        type: 'line',
        stack: 'total',
        smooth: true,
        symbol: 'none',
        lineStyle: { width: 1 },
        data: data.lowAlert,
        areaStyle: { color: GRADIENT_START[0] + '40' }
      }
    ]
  }
}

/**
 * 初始化图表（带窗口自适应）
 */
export function initChart(dom, option, resizeCallback) {
  const chart = echarts.init(dom)
  chart.setOption(option)

  const resizeHandler = () => {
    chart.resize()
    if (typeof resizeCallback === 'function') resizeCallback()
  }
  window.addEventListener('resize', resizeHandler)

  return {
    chart,
    dispose() {
      window.removeEventListener('resize', resizeHandler)
      chart.dispose()
    }
  }
}
