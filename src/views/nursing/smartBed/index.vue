<template>
  <div class="app-container">
    <!-- 职责说明 -->
    <el-alert
      title="智能床位：实时监测床位状态和老人健康数据"
      type="info"
      description="通过智能床垫实时监测老人睡眠状态、心率、呼吸等健康数据，及时发现异常情况。"
      :closable="false"
      show-icon
      class="mb12"
    />

    <!-- 统计概览 -->
    <el-row :gutter="20" class="mb12">
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">在床人数</span>
            <span class="stat-value success">{{ stats.onBed }}</span>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">离床人数</span>
            <span class="stat-value warning">{{ stats.offBed }}</span>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">异常告警</span>
            <span class="stat-value danger">{{ stats.alerts }}</span>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">设备在线</span>
            <span class="stat-value primary">{{ stats.online }}/{{ stats.total }}</span>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="80px">
      <el-form-item label="楼层" prop="floorId">
        <el-select v-model="queryParams.floorId" placeholder="请选择楼层" clearable style="width: 120px" @change="handleFloorChange">
          <el-option v-for="floor in floorList" :key="floor.id" :label="floor.name" :value="floor.id" />
        </el-select>
      </el-form-item>
      <el-form-item label="床位状态" prop="bedStatus">
        <el-select v-model="queryParams.bedStatus" placeholder="请选择状态" clearable style="width: 120px">
          <el-option label="在床" value="0" />
          <el-option label="离床" value="1" />
          <el-option label="异常" value="2" />
          <el-option label="空闲" value="3" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
      <el-form-item style="margin-left: auto;">
        <el-radio-group v-model="viewMode" size="small">
          <el-radio-button label="card">卡片视图</el-radio-button>
          <el-radio-button label="list">列表视图</el-radio-button>
        </el-radio-group>
      </el-form-item>
    </el-form>

    <!-- 卡片视图 -->
    <div v-if="viewMode === 'card'" class="bed-grid">
      <div v-for="bed in listData" :key="bed.id" :class="['bed-card', getBedCardClass(bed)]">
        <div class="bed-header">
          <span class="bed-number">{{ bed.bedNumber }}</span>
          <el-tag :type="getBedStatusTagType(bed.bedStatus)" size="small">
            {{ getBedStatusLabel(bed.bedStatus) }}
          </el-tag>
        </div>
        <div class="bed-content">
          <div class="elder-name">{{ bed.elderName || '空闲' }}</div>
          <div class="device-info">
            <span class="device-status" :class="{ online: bed.deviceOnline }">
              <i class="el-icon-wifi"></i>
              {{ bed.deviceOnline ? '在线' : '离线' }}
            </span>
          </div>
        </div>
        <div v-if="bed.bedStatus !== '3'" class="bed-data">
          <div class="data-item">
            <span class="data-label">心率</span>
            <span class="data-value">{{ bed.heartRate || '--' }} <small>bpm</small></span>
          </div>
          <div class="data-item">
            <span class="data-label">呼吸</span>
            <span class="data-value">{{ bed.breathRate || '--' }} <small>/分</small></span>
          </div>
          <div class="data-item">
            <span class="data-label">睡眠</span>
            <span class="data-value">{{ bed.sleepStatus || '--' }}</span>
          </div>
        </div>
        <div class="bed-actions">
          <el-button link type="primary" size="small" @click="handleViewDetail(bed)">详情</el-button>
        </div>
      </div>
    </div>

    <!-- 列表视图 -->
    <el-table v-else v-loading="loading" :data="listData">
      <el-table-column label="床位号" prop="bedNumber" width="100" />
      <el-table-column label="老人姓名" prop="elderName" width="120">
        <template #default="scope">
          {{ scope.row.elderName || '-' }}
        </template>
      </el-table-column>
      <el-table-column label="床位状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getBedStatusTagType(scope.row.bedStatus)">
            {{ getBedStatusLabel(scope.row.bedStatus) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="设备状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="scope.row.deviceOnline ? 'success' : 'danger'" effect="plain">
            {{ scope.row.deviceOnline ? '在线' : '离线' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="心率(bpm)" prop="heartRate" width="100" align="center">
        <template #default="scope">
          <span :class="{ abnormal: isAbnormal(scope.row.heartRate, 'heart') }">
            {{ scope.row.heartRate || '--' }}
          </span>
        </template>
      </el-table-column>
      <el-table-column label="呼吸(/分)" prop="breathRate" width="100" align="center">
        <template #default="scope">
          <span :class="{ abnormal: isAbnormal(scope.row.breathRate, 'breath') }">
            {{ scope.row.breathRate || '--' }}
          </span>
        </template>
      </el-table-column>
      <el-table-column label="睡眠状态" prop="sleepStatus" width="100" />
      <el-table-column label="最后更新时间" prop="updateTime" width="160" />
      <el-table-column label="操作" width="100" align="center">
        <template #default="scope">
          <el-button link type="primary" @click="handleViewDetail(scope.row)">详情</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <!-- 床位详情弹窗 -->
    <el-dialog v-model="detailVisible" :title="'床位详情 - ' + detailData.bedNumber" width="800px" append-to-body>
      <el-row :gutter="20">
        <el-col :span="12">
          <el-descriptions :column="1" border>
            <el-descriptions-item label="床位号">{{ detailData.bedNumber }}</el-descriptions-item>
            <el-descriptions-item label="老人姓名">{{ detailData.elderName || '-' }}</el-descriptions-item>
            <el-descriptions-item label="床位状态">
              <el-tag :type="getBedStatusTagType(detailData.bedStatus)">
                {{ getBedStatusLabel(detailData.bedStatus) }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="设备在线状态">
              <el-tag :type="detailData.deviceOnline ? 'success' : 'danger'">
                {{ detailData.deviceOnline ? '在线' : '离线' }}
              </el-tag>
            </el-descriptions-item>
          </el-descriptions>
        </el-col>
        <el-col :span="12">
          <div class="realtime-data">
            <h4>实时数据</h4>
            <div class="data-grid">
              <div class="data-box">
                <div class="data-title">心率</div>
                <div class="data-num" :class="{ danger: isAbnormal(detailData.heartRate, 'heart') }">
                  {{ detailData.heartRate || '--' }}
                </div>
                <div class="data-unit">bpm</div>
              </div>
              <div class="data-box">
                <div class="data-title">呼吸</div>
                <div class="data-num" :class="{ danger: isAbnormal(detailData.breathRate, 'breath') }">
                  {{ detailData.breathRate || '--' }}
                </div>
                <div class="data-unit">/分</div>
              </div>
            </div>
          </div>
        </el-col>
      </el-row>
      <el-row :gutter="20" class="mt20">
        <el-col :span="24">
          <h4>历史趋势</h4>
          <div ref="historyChartRef" style="width: 100%; height: 250px;"></div>
        </el-col>
      </el-row>
    </el-dialog>
  </div>
</template>

<script setup name="SmartBed">
import { ref, reactive, toRefs, onMounted, onUnmounted } from 'vue'
import { ElMessage } from 'element-plus'
import * as echarts from 'echarts/core'
import { TooltipComponent, LegendComponent, GridComponent } from 'echarts/components'
import { LineChart } from 'echarts/charts'
import { CanvasRenderer } from 'echarts/renderers'
import { listSmartBed, getSmartBed, getBedRealtimeData, getBedHistoryData } from '@/api/nursing/smartBed'
import { listFloor } from '@/api/nursing/floor'
import { getDictLabel, getDictTagType, useNursingDict } from '@/utils/nursingDict'

echarts.use([TooltipComponent, LegendComponent, GridComponent, LineChart, CanvasRenderer])

// 使用字典获取床位监测状态标签和类型
const { bed_monitor_status } = useNursingDict('bed_monitor_status')

const loading = ref(false)
const viewMode = ref('card')
const ids = ref([])
const listData = ref([])
const total = ref(0)
const queryRef = ref(null)
const detailVisible = ref(false)
const detailData = ref({})
const floorList = ref([])
const historyChartRef = ref(null)
let realtimeTimer = null
let historyChart = null

const stats = ref({
  onBed: 0,
  offBed: 0,
  alerts: 0,
  online: 0,
  total: 0
})

// 卡片样式映射（根据字典值获取）
const cardClassMap = {
  '0': 'bed-on',    // 在床
  '1': 'bed-off',   // 离床
  '2': 'bed-alert', // 异常
  '3': 'bed-empty'  // 空闲
}

function getBedStatusLabel(status) {
  // 优先使用字典标签
  if (bed_monitor_status.value && bed_monitor_status.value.length > 0) {
    const item = bed_monitor_status.value.find(opt => String(opt.value) === String(status))
    return item ? item.label : '未知'
  }
  return status === '0' ? '在床' : status === '1' ? '离床' : status === '2' ? '异常' : status === '3' ? '空闲' : '未知'
}

function getBedStatusTagType(status) {
  // 优先使用字典标签类型
  if (bed_monitor_status.value && bed_monitor_status.value.length > 0) {
    const item = bed_monitor_status.value.find(opt => String(opt.value) === String(status))
    return item ? (item.elTagType || 'info') : 'info'
  }
  return status === '0' ? 'success' : status === '1' ? 'warning' : status === '2' ? 'danger' : 'info'
}

function getBedCardClass(bed) {
  return cardClassMap[bed.bedStatus] || 'bed-empty'
}

function isAbnormal(value, type) {
  if (!value) return false
  if (type === 'heart') {
    return value < 50 || value > 120
  }
  if (type === 'breath') {
    return value < 8 || value > 30
  }
  return false
}

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 50,
    floorId: null,
    bedStatus: null
  }
})

const { queryParams } = toRefs(data)

function getList() {
  loading.value = true
  listSmartBed(queryParams.value).then(response => {
    listData.value = response.rows
    total.value = response.total
    loading.value = false

    // 统计
    stats.value = {
      onBed: response.rows.filter(r => r.bedStatus === '0').length,
      offBed: response.rows.filter(r => r.bedStatus === '1').length,
      alerts: response.rows.filter(r => r.bedStatus === '2').length,
      online: response.rows.filter(r => r.deviceOnline).length,
      total: response.rows.length
    }
  })
}

function loadFloors() {
  listFloor({ pageSize: 100 }).then(response => {
    floorList.value = response.rows || []
  })
}

function handleFloorChange() {
  queryParams.value.pageNum = 1
  getList()
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 50,
    floorId: null,
    bedStatus: null
  }
  getList()
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function handleViewDetail(row) {
  detailData.value = { ...row }
  detailVisible.value = true

  if (row.id) {
    getBedRealtimeData(row.id).then(res => {
      const realtime = res.data || {}
      detailData.value = {
        ...detailData.value,
        heartRate: realtime.heartRate || detailData.value.heartRate,
        breathRate: realtime.breathRate || detailData.value.breathRate,
        bodyTemp: realtime.bodyTemp || detailData.value.bodyTemp,
        sleepStatus: realtime.sleepStatus || detailData.value.sleepStatus
      }
    }).catch(() => {})

    getBedHistoryData(row.id, { days: 7 }).then(res => {
      const historyData = res.data || []
      initHistoryChart(historyData)
    }).catch(() => {})
  }
}

function initHistoryChart(data) {
  if (!historyChartRef.value) return
  
  if (historyChart) {
    historyChart.dispose()
  }
  
  historyChart = echarts.init(historyChartRef.value)
  
  const heartRateData = data.map(d => d.heartRate || 0)
  const breathRateData = data.map(d => d.breathRate || 0)
  const timeLabels = data.map(d => d.time || '')
  
  historyChart.setOption({
    tooltip: {
      trigger: 'axis',
      backgroundColor: 'rgba(255, 255, 255, 0.95)',
      borderColor: '#e6e6e6',
      textStyle: { color: '#333' },
      axisPointer: { type: 'cross' }
    },
    legend: {
      data: ['心率', '呼吸'],
      top: 0
    },
    grid: { left: 40, right: 20, top: 30, bottom: 25 },
    xAxis: {
      type: 'category',
      data: timeLabels,
      axisLabel: { fontSize: 10, rotate: 45 }
    },
    yAxis: [
      { type: 'value', name: '心率(bpm)', position: 'left', min: 40, max: 150 },
      { type: 'value', name: '呼吸(/分)', position: 'right', min: 0, max: 50 }
    ],
    series: [
      {
        name: '心率', type: 'line', yAxisIndex: 0, smooth: true,
        data: heartRateData,
        itemStyle: { color: '#f56c6c' },
        lineStyle: { width: 2 }
      },
      {
        name: '呼吸', type: 'line', yAxisIndex: 1, smooth: true,
        data: breathRateData,
        itemStyle: { color: '#409eff' },
        lineStyle: { width: 2 }
      }
    ]
  })
}

onMounted(() => {
  loadFloors()
  getList()
  
  realtimeTimer = setInterval(() => {
    if (!detailVisible.value) {
      getList()
    } else if (detailData.value.id) {
      getBedRealtimeData(detailData.value.id).then(res => {
        const realtime = res.data || {}
        detailData.value = {
          ...detailData.value,
          heartRate: realtime.heartRate || detailData.value.heartRate,
          breathRate: realtime.breathRate || detailData.value.breathRate,
          bodyTemp: realtime.bodyTemp || detailData.value.bodyTemp,
          sleepStatus: realtime.sleepStatus || detailData.value.sleepStatus
        }
      }).catch(() => {})
    }
  }, 5000)
})

onUnmounted(() => {
  if (realtimeTimer) {
    clearInterval(realtimeTimer)
    realtimeTimer = null
  }
  if (historyChart) {
    historyChart.dispose()
    historyChart = null
  }
})
</script>

<style lang="scss" scoped>
.mb12 {
  margin-bottom: 12px;
}

.mt20 {
  margin-top: 20px;
}

.stat-card {
  .stat-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 10px 0;

    .stat-label {
      font-size: 14px;
      color: #909399;
      margin-bottom: 8px;
    }

    .stat-value {
      font-size: 28px;
      font-weight: bold;

      &.success {
        color: #67c23a;
      }

      &.warning {
        color: #e6a23c;
      }

      &.danger {
        color: #f56c6c;
      }

      &.primary {
        color: #409eff;
      }
    }
  }
}

.bed-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 16px;
  margin-bottom: 20px;
}

.bed-card {
  background: #fff;
  border-radius: 8px;
  padding: 16px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  transition: all 0.3s;

  &:hover {
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
  }

  &.bed-on {
    border-left: 4px solid #67c23a;
  }

  &.bed-off {
    border-left: 4px solid #e6a23c;
  }

  &.bed-alert {
    border-left: 4px solid #f56c6c;
    background: #fef0f0;
  }

  &.bed-empty {
    border-left: 4px solid #909399;
    opacity: 0.7;
  }

  .bed-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 12px;

    .bed-number {
      font-size: 16px;
      font-weight: bold;
      color: #303133;
    }
  }

  .bed-content {
    margin-bottom: 12px;

    .elder-name {
      font-size: 14px;
      color: #606266;
      margin-bottom: 4px;
    }

    .device-info {
      font-size: 12px;
      color: #909399;

      .device-status {
        &.online {
          color: #67c23a;
        }
      }
    }
  }

  .bed-data {
    display: flex;
    justify-content: space-between;
    padding: 8px 0;
    border-top: 1px solid #ebeef5;

    .data-item {
      text-align: center;

      .data-label {
        font-size: 12px;
        color: #909399;
        display: block;
      }

      .data-value {
        font-size: 14px;
        color: #303133;
        font-weight: bold;

        small {
          font-size: 10px;
          color: #909399;
        }
      }
    }
  }

  .bed-actions {
    text-align: center;
    padding-top: 8px;
    border-top: 1px solid #ebeef5;
  }
}

.realtime-data {
  h4 {
    margin: 0 0 15px 0;
    font-size: 14px;
    color: #303133;
  }

  .data-grid {
    display: flex;
    gap: 20px;

    .data-box {
      flex: 1;
      text-align: center;
      padding: 20px;
      background: #f5f7fa;
      border-radius: 8px;

      .data-title {
        font-size: 14px;
        color: #909399;
        margin-bottom: 10px;
      }

      .data-num {
        font-size: 36px;
        font-weight: bold;
        color: #303133;

        &.danger {
          color: #f56c6c;
        }
      }

      .data-unit {
        font-size: 12px;
        color: #909399;
        margin-top: 5px;
      }
    }
  }
}

.abnormal {
  color: #f56c6c;
  font-weight: bold;
}
</style>
