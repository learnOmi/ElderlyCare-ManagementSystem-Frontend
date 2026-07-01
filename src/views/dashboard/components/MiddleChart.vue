<template>
  <el-row :gutter="16" class="middle-chart">
    <!-- 左侧图表 -->
    <el-col :xs="24" :sm="24" :md="16" :lg="17" :xl="17">
      <el-card class="chart-card" shadow="hover">
        <template #header>
          <div class="card-header">
            <el-tabs v-model="tabActive" class="chart-tabs" @tab-change="handleTabChange">
              <el-tab-pane
                v-for="item in tabList"
                :key="item.id"
                :label="item.name"
                :name="item.id"
              />
            </el-tabs>
            <div class="date-tabs">
              <span
                v-for="(item, index) in dateOptions"
                :key="index"
                :class="['date-tab', { active: dateActive === index }]"
                @click="handleDateChange(index)"
              >
                {{ item }}
              </span>
            </div>
          </div>
        </template>
        <div ref="chartContainer" class="chart-container"></div>
      </el-card>
    </el-col>

    <!-- 右侧快捷入口 -->
    <el-col :xs="24" :sm="24" :md="8" :lg="7" :xl="7">
      <el-card class="quick-card" shadow="hover">
        <template #header>
          <span>常用功能</span>
        </template>
        <div class="quick-grid">
          <div
            v-for="(item, index) in quickEntries"
            :key="index"
            class="quick-item"
            @click="handleQuickClick(item)"
          >
            <div class="quick-icon" :class="`icon-${index}`">
              <el-icon :size="24">
                <component :is="item.icon" />
              </el-icon>
            </div>
            <span class="quick-name">{{ item.name }}</span>
          </div>
        </div>
      </el-card>
    </el-col>
  </el-row>
</template>

<script setup>
import { ref, onMounted, onUnmounted, onActivated, onDeactivated, nextTick, watch } from 'vue'
import * as echarts from 'echarts/core'
import {
  TooltipComponent,
  LegendComponent,
  GridComponent
} from 'echarts/components'
import { LineChart, BarChart } from 'echarts/charts'
import { CanvasRenderer } from 'echarts/renderers'
import { useRouter } from 'vue-router'
import {
  Calendar, Plus, Close, House, User, Star, Document, Bell
} from '@element-plus/icons-vue'
import {
  TODAY_TIME, WEEK_DATA, TAB_LIST, DATE_OPTIONS, QUICK_ENTRIES
} from '../constants'
import {
  getLineChartOption, getBarChartOption, getSingleLineChartOption
} from '../chartUtils'
import { getIncomeTrend, getTrend, getServiceTrend } from '@/api/nursing/dashboard'

// 注册 ECharts 组件
echarts.use([
  TooltipComponent, LegendComponent, GridComponent,
  LineChart, BarChart, CanvasRenderer
])

const router = useRouter()

// 状态
const tabActive = ref(0)
const dateActive = ref(1) // 默认本周
const tabList = ref(TAB_LIST)
const dateOptions = ref(DATE_OPTIONS)
const quickEntries = ref(QUICK_ENTRIES)

// 图表相关
const chartContainer = ref(null)
let chartInstance = null

// 图表数据缓存
const chartDataCache = ref({
  income: { today: null, week: null },
  checkIn: { today: null, week: null },
  service: { today: null, week: null }
})

// 获取当前时间轴数据
function getTimeAxis() {
  if (dateActive.value === 0) {
    return TODAY_TIME
  }
  return WEEK_DATA
}

// 获取当前图表数据
function getChartData() {
  const dataType = dateActive.value === 0 ? 'today' : 'week'
  if (tabActive.value === 0) {
    return chartDataCache.value.income[dataType] || getDefaultIncomeData(dataType)
  } else if (tabActive.value === 1) {
    return chartDataCache.value.checkIn[dataType] || getDefaultCheckInData(dataType)
  } else {
    return chartDataCache.value.service[dataType] || getDefaultServiceData(dataType)
  }
}

// 默认数据（降级）
function getDefaultIncomeData(type) {
  return type === 'today' ? {
    incomeData: [0.0, 0.0, 0.0, 0.0, 0.0, 629.22, 450, 480.45, 2032.22, 5900.12, 4569, 3476, 1020.22, 2409.39, 3647.13, 3838.2, 2232.29, 1753.45, 2777.93, 2459.27, 2495.92, 722.8, 489.22, 0.0],
    refundData: [0.0, 0.0, 0.0, 0.0, 0.0, 110, 200, 1300, 3799.22, 3567.23, 2200, 1387, 374.33, 2389.38, 4877.13, 2890.22, 1343.73, 1347.69, 1351.83, 350.27, 2342.86, 346.06, 350.88, 0.0]
  } : {
    incomeData: ['14248', '13593', '14297', '13929', '14919', '13932', '14066'],
    refundData: ['3393', '3024', '2970', '3254', '3170', '3223', '2964']
  }
}

function getDefaultCheckInData(type) {
  return type === 'today' ? {
    incomeData: [0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 0, 2, 4, 1, 4, 3, 0, 2, 3, 1, 1, 0, 0, 0],
    refundData: [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 1, 1, 1, 4, 4, 0, 0, 0, 0]
  } : {
    incomeData: [24, 0, 14, 13, 11, 10, 20],
    refundData: [21, 17, 12, 13, 19, 24, 12]
  }
}

function getDefaultServiceData(type) {
  return type === 'today' ? [54, 64, 34, 50, 63, 89, 102, 132, 124, 179, 147, 142, 160, 99, 112, 138, 102, 167, 144, 122, 94, 63, 59, 52] : [2492, 2656, 2789, 2578, 2656, 2767, 2521]
}

// 加载图表数据
function loadChartData() {
  const dateRange = dateActive.value === 0 ? 'today' : dateActive.value === 1 ? 'week' : 'month'
  const promises = []

  if (tabActive.value === 0) {
    promises.push(getIncomeTrend({ dateRange }).then(res => {
      chartDataCache.value.income[dateRange === 'today' ? 'today' : 'week'] = res.data || getDefaultIncomeData(dateRange === 'today' ? 'today' : 'week')
    }))
  } else if (tabActive.value === 1) {
    promises.push(getTrend({ dateRange }).then(res => {
      chartDataCache.value.checkIn[dateRange === 'today' ? 'today' : 'week'] = res.data || getDefaultCheckInData(dateRange === 'today' ? 'today' : 'week')
    }))
  } else {
    promises.push(getServiceTrend({ dateRange }).then(res => {
      chartDataCache.value.service[dateRange === 'today' ? 'today' : 'week'] = res.data || getDefaultServiceData(dateRange === 'today' ? 'today' : 'week')
    }))
  }

  Promise.all(promises).then(() => {
    renderChart()
  }).catch(() => {
    renderChart()
  })
}

// 渲染图表
function renderChart() {
  if (!chartInstance) return

  const timeAxis = getTimeAxis()
  const data = getChartData()
  let option

  if (tabActive.value === 0) {
    // 收益 - 折线图
    option = getLineChartOption(data, timeAxis, '元')
  } else if (tabActive.value === 1) {
    // 入退 - 柱状图
    option = getBarChartOption(data, timeAxis)
  } else {
    // 服务 - 单折线
    option = getSingleLineChartOption(data, timeAxis)
  }

  chartInstance.setOption(option, true)
}

// Tab 切换
function handleTabChange() {
  nextTick(() => {
    loadChartData()
  })
}

// 时间维度切换
function handleDateChange(index) {
  dateActive.value = index
  nextTick(() => {
    loadChartData()
  })
}

// 快捷入口点击
function handleQuickClick(item) {
  router.push(item.path)
}

// 窗口 resize
function handleResize() {
  chartInstance && chartInstance.resize()
}

function initChart() {
  if (chartContainer.value && !chartInstance) {
    chartInstance = echarts.init(chartContainer.value)
    renderChart()
  }
}

function disposeChart() {
  if (chartInstance) {
    chartInstance.dispose()
    chartInstance = null
  }
}

onMounted(() => {
  window.addEventListener('resize', handleResize)
  nextTick(() => {
    initChart()
  })
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  disposeChart()
})

onActivated(() => {
  nextTick(() => {
    initChart()
  })
})

onDeactivated(() => {
  disposeChart()
})
</script>

<style lang="scss" scoped>
.middle-chart {
  margin-bottom: 16px;

  .chart-card {
    border-radius: 8px;
    height: 100%;

    :deep(.el-card__header) {
      padding: 12px 16px;
    }

    .card-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
    }

    .chart-tabs {
      :deep(.el-tabs__item) {
        height: 32px;
        line-height: 32px;
        font-size: 14px;
      }

      :deep(.el-tabs__nav-wrap::after) {
        display: none;
      }
    }

    .date-tabs {
      display: flex;
      gap: 4px;

      .date-tab {
        padding: 4px 12px;
        font-size: 12px;
        cursor: pointer;
        color: #909399;
        border-radius: 4px;
        transition: all 0.3s;

        &:hover {
          color: #4D8DFF;
        }

        &.active {
          background: rgba(77, 141, 255, 0.1);
          color: #4D8DFF;
        }
      }
    }

    .chart-container {
      height: 300px;
      width: 100%;
    }
  }

  .quick-card {
    border-radius: 8px;
    height: 100%;

    :deep(.el-card__header) {
      padding: 12px 16px;
      font-weight: 500;
    }

    .quick-grid {
      display: grid;
      grid-template-columns: repeat(4, 1fr);
      gap: 12px;
    }

    .quick-item {
      display: flex;
      flex-direction: column;
      align-items: center;
      cursor: pointer;
      padding: 8px 0;
      border-radius: 8px;
      transition: all 0.3s;

      &:hover {
        background: #f5f7fa;
        transform: translateY(-2px);
      }
    }

    .quick-icon {
      width: 40px;
      height: 40px;
      border-radius: 10px;
      display: flex;
      align-items: center;
      justify-content: center;
      color: #fff;
      margin-bottom: 6px;

      &.icon-0 { background: linear-gradient(135deg, #4D8DFF, #689FFF); }
      &.icon-1 { background: linear-gradient(135deg, #00B8A0, #27C2AE); }
      &.icon-2 { background: linear-gradient(135deg, #FE8585, #FE6E6E); }
      &.icon-3 { background: linear-gradient(135deg, #FFB056, #FFC979); }
      &.icon-4 { background: linear-gradient(135deg, #ADA5EE, #9891df); }
      &.icon-5 { background: linear-gradient(135deg, #47CBBA, #5DDBCD); }
      &.icon-6 { background: linear-gradient(135deg, #8EBEF3, #A8CCF7); }
      &.icon-7 { background: linear-gradient(135deg, #F78989, #F9A7A7); }
    }

    .quick-name {
      font-size: 12px;
      color: #606266;
    }
  }
}
</style>
