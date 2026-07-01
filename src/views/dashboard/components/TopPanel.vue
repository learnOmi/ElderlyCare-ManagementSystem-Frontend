<template>
  <el-row :gutter="16" class="top-panel">
    <!-- 数据概览卡片 -->
    <el-col :xs="12" :sm="12" :md="8" :lg="5" :xl="5" v-for="(item, index) in statCards" :key="index">
      <el-card class="stat-card" shadow="hover">
        <div class="stat-content">
          <div :ref="el => setChartRef(el, index)" class="stat-chart"></div>
          <div class="stat-detail">
            <span v-for="(d, i) in item.data" :key="i" class="stat-item">
              <span class="stat-dot" :style="{ backgroundColor: item.colors[i] }"></span>
              <span class="stat-name">{{ d.name }}</span>
              <span class="stat-value">{{ d.value }}</span>
            </span>
          </div>
        </div>
      </el-card>
    </el-col>

    <!-- 用户信息卡片 -->
    <el-col :xs="24" :sm="24" :md="24" :lg="4" :xl="4">
      <el-card class="user-card" shadow="hover">
        <div class="user-avatar">
          <el-avatar :size="60" :src="userAvatar">
            <el-icon><UserFilled /></el-icon>
          </el-avatar>
        </div>
        <div class="user-name">{{ userName }}</div>
        <div class="user-role">{{ userRole }}</div>
        <div class="user-info">
          <div class="info-item">
            <span class="info-label">所属岗位</span>
            <span class="info-value">{{ userPost }}</span>
          </div>
          <div class="info-item">
            <span class="info-label">所属部门</span>
            <span class="info-value">{{ userDept }}</span>
          </div>
        </div>
      </el-card>
    </el-col>
  </el-row>
</template>

<script setup>
import { ref, onMounted, onUnmounted, onActivated, onDeactivated, nextTick, computed } from 'vue'
import * as echarts from 'echarts/core'
import { TooltipComponent } from 'echarts/components'
import { PieChart } from 'echarts/charts'
import { CanvasRenderer } from 'echarts/renderers'
import { UserFilled } from '@element-plus/icons-vue'
import { getPieChartOption } from '../chartUtils'
import useUserStore from '@/store/modules/user'
import { getDashboardStat } from '@/api/nursing/dashboard'

// 注册 ECharts 组件
echarts.use([TooltipComponent, PieChart, CanvasRenderer])

// 用户信息
const userStore = useUserStore()
const userName = computed(() => userStore.name || '管理员')
const userRole = computed(() => userStore.roles?.[0]?.roleName || '超级管理员')
const userPost = computed(() => '院长')
const userDept = computed(() => '中州养老院')
const userAvatar = computed(() => userStore.avatar || '')

// 图表实例数组
const chartInstances = ref([])

// 统计卡片数据（动态）
const statCards = ref([
  { data: { total: '0', data: [{ value: 0, name: '外出中' }, { value: 0, name: '在院中' }] }, unit: '人', title: '老人数量', colors: ['#FFB056', '#4D8DFF'] },
  { data: { total: '0', data: [{ value: 0, name: '空闲中' }, { value: 0, name: '入住中' }] }, unit: '个', title: '床位数量', colors: ['#d7f1ed', '#689FFF'] },
  { data: { total: 0, data: [{ value: 0, name: '护理计划外' }, { value: 0, name: '护理计划内' }] }, unit: 'w笔', title: '服务单数量', colors: ['#d7f1ed', '#ADA5EE'] },
  { data: { total: 0, data: [{ value: 0, name: '管理层' }, { value: 0, name: '普通员工' }] }, unit: '人', title: '员工数量', colors: ['#d7f1ed', '#FFB056'] },
  { data: { total: 0, data: [{ value: 0, name: '服务费用' }, { value: 0, name: '月度费用' }] }, unit: 'w元', title: '收入金额', colors: ['#d7f1ed', '#FE8585'] }
])

// 获取统计数据
function loadStats() {
  getDashboardStat().then(response => {
    const data = response.data || {}
    statCards.value = [
      {
        data: { total: String(data.elderCount || 0), data: [{ value: data.elderOutCount || 0, name: '外出中' }, { value: data.elderInCount || 0, name: '在院中' }] },
        unit: '人', title: '老人数量', colors: ['#FFB056', '#4D8DFF']
      },
      {
        data: { total: String(data.bedCount || 0), data: [{ value: data.bedEmptyCount || 0, name: '空闲中' }, { value: data.bedOccupiedCount || 0, name: '入住中' }] },
        unit: '个', title: '床位数量', colors: ['#d7f1ed', '#689FFF']
      },
      {
        data: { total: (data.serviceCount || 0) / 10000, data: [{ value: (data.serviceExtraCount || 0) / 10000, name: '护理计划外' }, { value: (data.servicePlanCount || 0) / 10000, name: '护理计划内' }] },
        unit: 'w笔', title: '服务单数量', colors: ['#d7f1ed', '#ADA5EE']
      },
      {
        data: { total: String(data.staffCount || 0), data: [{ value: data.staffManagerCount || 0, name: '管理层' }, { value: data.staffNormalCount || 0, name: '普通员工' }] },
        unit: '人', title: '员工数量', colors: ['#d7f1ed', '#FFB056']
      },
      {
        data: { total: data.incomeAmount || 0, data: [{ value: data.serviceIncome || 0, name: '服务费用' }, { value: data.monthlyIncome || 0, name: '月度费用' }] },
        unit: 'w元', title: '收入金额', colors: ['#d7f1ed', '#FE8585']
      }
    ]
    nextTick(() => {
      updateCharts()
    })
  }).catch(() => {})
}

function initCharts() {
  chartInstances.value.forEach((chart, index) => {
    if (chart) {
      chart.dispose()
      chartInstances.value[index] = null
    }
  })
}

function updateCharts() {
  chartInstances.value.forEach((chart, index) => {
    if (chart) {
      const card = statCards.value[index]
      chart.setOption(getPieChartOption(card.data, card.unit, card.title, card.colors), true)
    }
  })
}

// 设置图表 ref
function setChartRef(el, index) {
  if (el) {
    nextTick(() => {
      if (!chartInstances.value[index]) {
        const card = statCards.value[index]
        const chart = echarts.init(el)
        chart.setOption(getPieChartOption(card.data, card.unit, card.title, card.colors))
        chartInstances.value[index] = chart
      }
    })
  }
}

// 窗口 resize 处理
function handleResize() {
  chartInstances.value.forEach(chart => {
    chart && chart.resize()
  })
}

onMounted(() => {
  window.addEventListener('resize', handleResize)
  loadStats()
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  chartInstances.value.forEach(chart => {
    chart && chart.dispose()
  })
})

onActivated(() => {
  loadStats()
})

onDeactivated(() => {
  initCharts()
})
</script>

<style lang="scss" scoped>
.top-panel {
  margin-bottom: 16px;

  .stat-card {
    border-radius: 8px;
    margin-bottom: 12px;

    :deep(.el-card__body) {
      padding: 16px;
    }

    .stat-content {
      display: flex;
      align-items: center;
    }

    .stat-chart {
      width: 100px;
      height: 100px;
      flex-shrink: 0;
    }

    .stat-detail {
      flex: 1;
      margin-left: 12px;
    }

    .stat-item {
      display: flex;
      align-items: center;
      margin-bottom: 8px;
      font-size: 12px;

      &:last-child {
        margin-bottom: 0;
      }
    }

    .stat-dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      margin-right: 6px;
    }

    .stat-name {
      color: #909399;
      flex: 1;
    }

    .stat-value {
      color: #303133;
      font-weight: 500;
    }
  }

  .user-card {
    border-radius: 8px;
    height: calc(100% - 12px);
    background: linear-gradient(135deg, #4D8DFF 0%, #689FFF 100%);
    color: #fff;

    :deep(.el-card__body) {
      padding: 20px 16px;
    }

    :deep(.el-card),
    :deep(.el-card.is-hover-shadow) {
      border: none;
    }

    .user-avatar {
      text-align: center;
      margin-bottom: 12px;

      :deep(.el-avatar) {
        border: 3px solid rgba(255, 255, 255, 0.3);
      }
    }

    .user-name {
      text-align: center;
      font-size: 18px;
      font-weight: 500;
      margin-bottom: 4px;
    }

    .user-role {
      text-align: center;
      font-size: 12px;
      opacity: 0.8;
      margin-bottom: 16px;
    }

    .user-info {
      .info-item {
        display: flex;
        justify-content: space-between;
        font-size: 12px;
        margin-bottom: 8px;
        opacity: 0.9;

        &:last-child {
          margin-bottom: 0;
        }
      }

      .info-label {
        opacity: 0.7;
      }

      .info-value {
        font-weight: 500;
      }
    }
  }
}
</style>
