
// ==========================================
// Dashboard 图表配置工具函数
// 包含：饼图、折线图、柱状图等配置生成器
// ==========================================

// 图表主色调
const CHART_COLORS = ['#4D8DFF', '#00B8A0', '#FFB056', '#FE8585', '#ADA5EE']

// 边框颜色（浅色主题）
const BORDER_COLOR = '#ebeef5'

// 占位文字颜色
const PLACEHOLDER_COLOR = '#909399'

// 文字颜色
const TEXT_COLOR = '#303133'

/**
 * 获取通用饼图配置
 * @param {Object} data - 数据对象 { total, data: [] }
 * @param {String} unit - 单位（人/个/笔/元）
 * @param {String} title - 中心标题
 * @param {Array} colors - 颜色数组
 * @returns {Object} ECharts 配置
 */
export function getPieChartOption(data, unit, title, colors = CHART_COLORS) {
  return {
    color: colors,
    tooltip: {
      trigger: 'item',
      formatter: `{b}: {c} ${unit}`
    },
    series: [
      {
        name: title,
        type: 'pie',
        radius: ['65%', '80%'],
        avoidLabelOverlap: true,
        itemStyle: {
          borderColor: '#fff',
          borderWidth: 2
        },
        label: {
          show: true,
          position: 'center',
          formatter: [
            `{value|${data.total}${unit}}`,
            `{name|${title}}`
          ].join('\n'),
          rich: {
            value: {
              color: TEXT_COLOR,
              fontSize: 18,
              fontWeight: 500,
              lineHeight: 36
            },
            name: {
              color: PLACEHOLDER_COLOR,
              fontSize: 14,
              lineHeight: 20
            }
          }
        },
        labelLine: {
          show: false
        },
        data: data.data
      }
    ]
  }
}

/**
 * 获取折线图配置（双折线，收入/退款）
 * @param {Object} data - 数据 { incomeData: [], refundData: [] }
 * @param {Array} timeAxis - 时间轴
 * @param {String} unit - 单位
 * @returns {Object} ECharts 配置
 */
export function getLineChartOption(data, timeAxis, unit = '元') {
  return {
    color: ['#4D8DFF', '#00B8A0'],
    tooltip: {
      trigger: 'axis',
      formatter(params) {
        let relVal = params[0].name
        for (let i = 0, l = params.length; i < l; i++) {
          relVal += `<br/>${params[i].marker}${params[i].seriesName} ${params[i].value}${unit}`
        }
        return relVal
      }
    },
    legend: {
      data: ['收入金额', '退款金额'],
      top: 0
    },
    grid: {
      left: '0',
      right: '20px',
      top: '40px',
      bottom: '0',
      containLabel: true
    },
    xAxis: {
      type: 'category',
      data: timeAxis,
      boundaryGap: false,
      axisLabel: {
        color: PLACEHOLDER_COLOR
      },
      axisLine: {
        lineStyle: {
          width: 1,
          color: BORDER_COLOR
        }
      }
    },
    yAxis: {
      type: 'value',
      axisLabel: {
        color: PLACEHOLDER_COLOR
      },
      splitLine: {
        lineStyle: {
          type: 'dashed',
          color: BORDER_COLOR
        }
      }
    },
    series: [
      {
        name: '收入金额',
        data: data.incomeData,
        type: 'line',
        smooth: true,
        areaStyle: {
          opacity: 0.1
        }
      },
      {
        name: '退款金额',
        data: data.refundData,
        type: 'line',
        smooth: true,
        areaStyle: {
          opacity: 0.1
        }
      }
    ]
  }
}

/**
 * 获取柱状图配置（双柱状，入住/退住）
 * @param {Object} data - 数据 { incomeData: [], refundData: [] }
 * @param {Array} timeAxis - 时间轴
 * @returns {Object} ECharts 配置
 */
export function getBarChartOption(data, timeAxis) {
  return {
    color: ['#4D8DFF', '#00B8A0'],
    tooltip: {
      trigger: 'axis',
      formatter(params) {
        let relVal = params[0].name
        for (let i = 0, l = params.length; i < l; i++) {
          relVal += `<br/>${params[i].marker}${params[i].seriesName} ${params[i].value}人`
        }
        return relVal
      }
    },
    legend: {
      data: ['入住人数', '退住人数'],
      top: 0
    },
    grid: {
      left: '0',
      right: '20px',
      top: '40px',
      bottom: '0',
      containLabel: true
    },
    xAxis: {
      type: 'category',
      data: timeAxis,
      axisLabel: {
        color: PLACEHOLDER_COLOR
      },
      axisLine: {
        lineStyle: {
          width: 1,
          color: BORDER_COLOR
        }
      }
    },
    yAxis: {
      type: 'value',
      axisLabel: {
        color: PLACEHOLDER_COLOR
      },
      splitLine: {
        lineStyle: {
          type: 'dashed',
          color: BORDER_COLOR
        }
      }
    },
    series: [
      {
        name: '入住人数',
        data: data.incomeData,
        type: 'bar',
        barWidth: '12px'
      },
      {
        name: '退住人数',
        data: data.refundData,
        type: 'bar',
        barWidth: '12px'
      }
    ]
  }
}

/**
 * 获取单系列折线图（服务情况）
 * @param {Array} data - 数据数组
 * @param {Array} timeAxis - 时间轴
 * @returns {Object} ECharts 配置
 */
export function getSingleLineChartOption(data, timeAxis) {
  return {
    color: ['#00B8A0'],
    tooltip: {
      trigger: 'axis',
      formatter(params) {
        return `${params[0].name}<br/>${params[0].marker}服务次数 ${params[0].value}次`
      }
    },
    grid: {
      left: '0',
      right: '20px',
      top: '20px',
      bottom: '0',
      containLabel: true
    },
    xAxis: {
      type: 'category',
      data: timeAxis,
      boundaryGap: false,
      axisLabel: {
        color: PLACEHOLDER_COLOR
      },
      axisLine: {
        lineStyle: {
          width: 1,
          color: BORDER_COLOR
        }
      }
    },
    yAxis: {
      type: 'value',
      axisLabel: {
        color: PLACEHOLDER_COLOR
      },
      splitLine: {
        lineStyle: {
          type: 'dashed',
          color: BORDER_COLOR
        }
      }
    },
    series: [
      {
        name: '服务次数',
        data,
        type: 'line',
        smooth: true,
        areaStyle: {
          opacity: 0.2
        }
      }
    ]
  }
}

/**
 * 获取老人等级分布饼图配置
 * @param {Array} data - 等级数据
 * @returns {Object} ECharts 配置
 */
export function getElderRankChartOption(data) {
  return {
    color: ['#47CBBA', '#9891df', '#8EBEF3', '#FFB057', '#FE6E6E'],
    tooltip: {
      trigger: 'item',
      formatter(params) {
        return `
          <div>
            ${params.name}<br/>
            <div>${params.marker} <span style="font-weight:bold;">${params.value}人 &nbsp; ${params.percent}% </span></div>
          </div>
        `
      }
    },
    legend: {
      icon: 'circle',
      itemHeight: 6,
      orient: 'vertical',
      left: '65%',
      top: 'center',
      align: 'left',
      textStyle: {
        color: PLACEHOLDER_COLOR
      }
    },
    series: [
      {
        name: '老人等级',
        type: 'pie',
        radius: ['35%', '65%'],
        center: ['30%', '50%'],
        label: {
          show: false
        },
        labelLine: {
          show: false
        },
        startAngle: 225,
        data
      }
    ]
  }
}

/**
 * 获取老人年龄分布柱状图配置
 * @param {Object} data - { man: [], woman: [] }
 * @returns {Object} ECharts 配置
 */
export function getElderAgeChartOption(data) {
  const xAxisData = ['60岁以下', '60-70岁', '71-80岁', '81-90岁', '90岁以上']
  return {
    color: ['#27C2AE', '#FE6E6E'],
    legend: {
      data: ['男', '女'],
      icon: 'circle',
      itemHeight: 6,
      bottom: '0',
      textStyle: {
        color: PLACEHOLDER_COLOR
      }
    },
    tooltip: {
      trigger: 'item',
      formatter(params) {
        return `
          <div>
            ${params.name}<br/>
            <div>${params.marker}<span style="font-weight:bold;">${params.seriesName}&nbsp;${params.value}人</span></div>
          </div>
        `
      }
    },
    xAxis: {
      data: xAxisData,
      axisLine: { onZero: true, lineStyle: { color: BORDER_COLOR } },
      splitLine: { show: false },
      splitArea: { show: false },
      axisLabel: {
        show: true,
        interval: 0,
        color: PLACEHOLDER_COLOR,
        fontSize: 10
      }
    },
    yAxis: {
      axisLabel: { color: PLACEHOLDER_COLOR },
      splitLine: { lineStyle: { color: BORDER_COLOR } }
    },
    grid: {
      left: '12%',
      top: '10%',
      bottom: '22%'
    },
    series: [
      {
        name: '男',
        type: 'bar',
        barWidth: 18,
        stack: 'total',
        data: data.man
      },
      {
        name: '女',
        type: 'bar',
        barWidth: 18,
        stack: 'total',
        data: data.woman
      }
    ]
  }
}

// 导出颜色常量
export { CHART_COLORS, BORDER_COLOR, PLACEHOLDER_COLOR, TEXT_COLOR }
