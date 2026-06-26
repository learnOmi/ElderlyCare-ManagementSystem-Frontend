<template>
  <el-row :gutter="16" class="rank-list">
    <!-- 老人等级分布 -->
    <el-col :xs="24" :sm="12" :md="8" :lg="7" :xl="7">
      <el-card class="rank-card" shadow="hover">
        <template #header>
          <div class="card-header">
            <span class="card-title">老人等级分布</span>
            <span class="card-date">数据更新: {{ currentDate }}</span>
          </div>
        </template>
        <div ref="rankChartRef" class="rank-chart"></div>
      </el-card>
    </el-col>

    <!-- 老人年龄分布 -->
    <el-col :xs="24" :sm="12" :md="8" :lg="7" :xl="7">
      <el-card class="rank-card" shadow="hover">
        <template #header>
          <div class="card-header">
            <span class="card-title">老人年龄分布</span>
            <span class="card-date">数据更新: {{ currentDate }}</span>
          </div>
        </template>
        <div ref="ageChartRef" class="rank-chart"></div>
      </el-card>
    </el-col>

    <!-- 待办事项 -->
    <el-col :xs="24" :sm="24" :md="8" :lg="10" :xl="10">
      <el-card class="backlog-card" shadow="hover">
        <template #header>
          <div class="card-header">
            <span class="card-title">待办事项</span>
            <span class="card-count">共 {{ backlogData.length }} 条</span>
          </div>
        </template>
        <div class="backlog-list">
          <div
            v-for="(item, index) in backlogData"
            :key="index"
            class="backlog-item"
            @click="handleBacklogClick(item)"
          >
            <el-tag :type="getBacklogType(item.type).type" size="small" class="backlog-tag">
              {{ getBacklogType(item.type).text }}
            </el-tag>
            <div class="backlog-content">
              <div class="backlog-title">{{ item.title }}</div>
              <div class="backlog-meta">
                <span>申请人：{{ item.name }}</span>
                <span class="backlog-date">{{ item.date }}</span>
              </div>
            </div>
            <el-icon class="backlog-arrow"><ArrowRight /></el-icon>
          </div>
          <el-empty v-if="backlogData.length === 0" description="暂无待办事项" :image-size="80" />
        </div>
      </el-card>
    </el-col>
  </el-row>
</template>

<script setup>
import { ref, onMounted, onUnmounted, computed, nextTick } from 'vue'
import * as echarts from 'echarts/core'
import {
  TooltipComponent,
  LegendComponent,
  GridComponent
} from 'echarts/components'
import { PieChart, BarChart } from 'echarts/charts'
import { CanvasRenderer } from 'echarts/renderers'
import { ArrowRight } from '@element-plus/icons-vue'
import { ELDER_RANK_DATA, ELDER_AGE_DATA, BACKLOG_DATA, BACKLOG_TYPE_MAP } from '../constants'
import { getElderRankChartOption, getElderAgeChartOption } from '../chartUtils'

// 注册 ECharts 组件
echarts.use([
  TooltipComponent, LegendComponent, GridComponent,
  PieChart, BarChart, CanvasRenderer
])

// 图表 ref
const rankChartRef = ref(null)
const ageChartRef = ref(null)
let rankChart = null
let ageChart = null

// 数据
const backlogData = ref(BACKLOG_DATA)

// 当前日期
const currentDate = computed(() => {
  const now = new Date()
  return `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`
})

// 获取待办类型
function getBacklogType(type) {
  return BACKLOG_TYPE_MAP[type] || { text: '未知', type: 'info' }
}

// 待办点击
function handleBacklogClick(item) {
  console.log('点击待办:', item)
}

// 窗口 resize
function handleResize() {
  rankChart && rankChart.resize()
  ageChart && ageChart.resize()
}

onMounted(() => {
  nextTick(() => {
    // 初始化等级分布饼图
    if (rankChartRef.value) {
      rankChart = echarts.init(rankChartRef.value)
      rankChart.setOption(getElderRankChartOption(ELDER_RANK_DATA))
    }
    // 初始化年龄分布柱状图
    if (ageChartRef.value) {
      ageChart = echarts.init(ageChartRef.value)
      ageChart.setOption(getElderAgeChartOption(ELDER_AGE_DATA))
    }
  })
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  rankChart && rankChart.dispose()
  ageChart && ageChart.dispose()
})
</script>

<style lang="scss" scoped>
.rank-list {
  .rank-card,
  .backlog-card {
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

    .card-title {
      font-weight: 500;
      color: #303133;
    }

    .card-date {
      font-size: 12px;
      color: #909399;
    }

    .card-count {
      font-size: 12px;
      color: #4D8DFF;
    }

    .rank-chart {
      height: 220px;
      width: 100%;
    }
  }

  .backlog-card {
    .backlog-list {
      max-height: 260px;
      overflow-y: auto;
    }

    .backlog-item {
      display: flex;
      align-items: center;
      padding: 12px 0;
      border-bottom: 1px solid #f5f7fa;
      cursor: pointer;
      transition: all 0.3s;

      &:last-child {
        border-bottom: none;
      }

      &:hover {
        background: #fafafa;
        margin: 0 -16px;
        padding: 12px 16px;
      }
    }

    .backlog-tag {
      flex-shrink: 0;
      margin-right: 12px;
    }

    .backlog-content {
      flex: 1;
      min-width: 0;
    }

    .backlog-title {
      font-size: 14px;
      color: #303133;
      margin-bottom: 4px;
      overflow: hidden;
      text-overflow: ellipsis;
      white-space: nowrap;
    }

    .backlog-meta {
      display: flex;
      justify-content: space-between;
      font-size: 12px;
      color: #909399;
    }

    .backlog-arrow {
      color: #c0c4cc;
      margin-left: 8px;
      flex-shrink: 0;
    }
  }
}
</style>
