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
import { ref, onMounted, onUnmounted, nextTick, watch } from 'vue'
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
  INCOME_DATA, CHECK_IN_OUT_DATA, SERVE_DATA,
  TODAY_TIME, WEEK_DATA, TAB_LIST, DATE_OPTIONS, QUICK_ENTRIES
} from '../constants'
import {
  getLineChartOption, getBarChartOption, getSingleLineChartOption
} from '../chartUtils'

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

// 获取当前时间轴数据
function getTimeAxis() {
  if (dateActive.value === 0) {
    return TODAY_TIME
  }
  return WEEK_DATA
}

// 获取当前图表数据
function getChartData() {
  if (tabActive.value === 0) {
    // 收益情况
    return dateActive.value === 0 ? INCOME_DATA.today : INCOME_DATA.week
  } else if (tabActive.value === 1) {
    // 入退情况
    return dateActive.value === 0 ? CHECK_IN_OUT_DATA.today : CHECK_IN_OUT_DATA.week
  } else {
    // 服务情况
    return dateActive.value === 0 ? SERVE_DATA.today : SERVE_DATA.week
  }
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
    renderChart()
  })
}

// 时间维度切换
function handleDateChange(index) {
  dateActive.value = index
  nextTick(() => {
    renderChart()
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

onMounted(() => {
  nextTick(() => {
    chartInstance = echarts.init(chartContainer.value)
    renderChart()
  })
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  chartInstance && chartInstance.dispose()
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
