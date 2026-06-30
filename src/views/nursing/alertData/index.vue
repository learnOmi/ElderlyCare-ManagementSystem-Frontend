<template>
  <div class="app-container">
    <!-- 职责说明 -->
    <el-alert
      title="预警数据：查看和处理设备监测预警信息"
      type="warning"
      description="当设备监测数据超出预警规则阈值时，系统自动生成预警记录。及时处理预警可以有效预防老人健康风险。"
      :closable="false"
      show-icon
      class="mb12"
    />

    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="100px">
      <el-form-item label="预警类型" prop="alertType">
        <el-select v-model="queryParams.alertType" placeholder="请选择预警类型" clearable style="width: 150px">
          <el-option label="心率异常" value="0" />
          <el-option label="血压异常" value="1" />
          <el-option label="体温异常" value="2" />
          <el-option label="离床过久" value="3" />
          <el-option label="活动异常" value="4" />
          <el-option label="SOS求助" value="5" />
          <el-option label="其他" value="6" />
        </el-select>
      </el-form-item>
      <el-form-item label="预警级别" prop="alertLevel">
        <el-select v-model="queryParams.alertLevel" placeholder="请选择预警级别" clearable style="width: 130px">
          <el-option label="低" value="0" />
          <el-option label="中" value="1" />
          <el-option label="高" value="2" />
        </el-select>
      </el-form-item>
      <el-form-item label="处理状态" prop="handleStatus">
        <el-select v-model="queryParams.handleStatus" placeholder="请选择处理状态" clearable style="width: 130px">
          <el-option label="未处理" value="0" />
          <el-option label="已处理" value="1" />
          <el-option label="已忽略" value="2" />
        </el-select>
      </el-form-item>
      <el-form-item label="预警时间" prop="timeData">
        <el-date-picker
          v-model="queryParams.timeData"
          type="daterange"
          start-placeholder="开始日期"
          end-placeholder="结束日期"
          format="YYYY-MM-DD"
          value-format="YYYY-MM-DD"
          @change="handleTimeChange"
          clearable
        />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <!-- 统计卡片 -->
    <el-row :gutter="20" class="mb12">
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">未处理预警</span>
            <span class="stat-value danger">{{ stats.unhandle }}</span>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">高危预警</span>
            <span class="stat-value warning">{{ stats.highRisk }}</span>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">今日预警</span>
            <span class="stat-value primary">{{ stats.today }}</span>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-item">
            <span class="stat-label">本周预警</span>
            <span class="stat-value info">{{ stats.week }}</span>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="success" plain icon="Check" :disabled="multiple" @click="handleBatchHandle">批量处理</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="warning" plain icon="Close" :disabled="multiple" @click="handleBatchIgnore">批量忽略</el-button>
      </el-col>
    </el-row>

    <el-table v-loading="loading" :data="listData" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="序号" width="60" align="center" prop="id" />
      <el-table-column label="老人姓名" prop="elderName" width="100" />
      <el-table-column label="预警类型" width="120" align="center">
        <template #default="scope">
          <el-tag :type="getAlertTypeTag(scope.row.alertType)">
            {{ getAlertTypeLabel(scope.row.alertType) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="预警级别" width="80" align="center">
        <template #default="scope">
          <el-tag :type="getAlertLevelType(scope.row.alertLevel)">
            {{ getAlertLevelLabel(scope.row.alertLevel) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="预警内容" prop="alertContent" show-overflow-tooltip />
      <el-table-column label="监测设备" prop="deviceName" width="120" />
      <el-table-column label="预警时间" prop="alertTime" width="160" />
      <el-table-column label="处理状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getHandleStatusTag(scope.row.handleStatus)">
            {{ getHandleStatusLabel(scope.row.handleStatus) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="处理人" prop="handlerName" width="100" />
      <el-table-column label="操作" width="150" align="center">
        <template #default="scope">
          <el-button link type="primary" icon="View" @click="handleView(scope.row)">详情</el-button>
          <el-button v-if="scope.row.handleStatus === '0'" link type="success" icon="Check" @click="handleDeal(scope.row)">处理</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <!-- 预警详情弹窗 -->
    <el-dialog v-model="viewVisible" title="预警详情" width="600px" append-to-body>
      <el-descriptions :column="2" border>
        <el-descriptions-item label="老人姓名">{{ viewData.elderName || '-' }}</el-descriptions-item>
        <el-descriptions-item label="床位号">{{ viewData.bedNumber || '-' }}</el-descriptions-item>
        <el-descriptions-item label="预警类型">
          <el-tag :type="getAlertTypeTag(viewData.alertType)">
            {{ getAlertTypeLabel(viewData.alertType) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="预警级别">
          <el-tag :type="getAlertLevelType(viewData.alertLevel)">
            {{ getAlertLevelLabel(viewData.alertLevel) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="监测设备">{{ viewData.deviceName || '-' }}</el-descriptions-item>
        <el-descriptions-item label="监测数值">{{ viewData.monitorValue || '-' }} {{ viewData.unit || '' }}</el-descriptions-item>
        <el-descriptions-item label="预警时间" :span="2">{{ viewData.alertTime || '-' }}</el-descriptions-item>
        <el-descriptions-item label="预警内容" :span="2">{{ viewData.alertContent || '-' }}</el-descriptions-item>
        <el-descriptions-item label="处理状态">
          <el-tag :type="getHandleStatusTag(viewData.handleStatus)">
            {{ getHandleStatusLabel(viewData.handleStatus) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="处理时间">{{ viewData.handleTime || '-' }}</el-descriptions-item>
        <el-descriptions-item label="处理结果" :span="2">{{ viewData.handleResult || '-' }}</el-descriptions-item>
      </el-descriptions>
    </el-dialog>

    <!-- 处理预警弹窗 -->
    <el-dialog v-model="handleVisible" title="处理预警" width="500px" append-to-body>
      <el-form ref="handleRef" :model="handleForm" :rules="handleRules" label-width="100px">
        <el-form-item label="处理方式" prop="handleType">
          <el-radio-group v-model="handleForm.handleType">
            <el-radio label="1">已处理</el-radio>
            <el-radio label="2">忽略</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="处理结果" prop="handleResult">
          <el-input v-model="handleForm.handleResult" type="textarea" :rows="4" placeholder="请输入处理结果" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="handleVisible = false">取消</el-button>
        <el-button type="primary" @click="submitHandle">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="AlertData">
import { ref, reactive, toRefs, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { listAlertData, getAlertData, handleAlert, batchHandleAlert } from '@/api/nursing/alertData'
import { useNursingDict } from '@/utils/nursingDict'

// 使用字典获取告警级别和处理状态
const { alert_level, alert_handle_status } = useNursingDict('alert_level', 'alert_handle_status')

const loading = ref(false)
const open = ref(false)
const viewVisible = ref(false)
const handleVisible = ref(false)
const title = ref('')
const ids = ref([])
const listData = ref([])
const total = ref(0)
const queryRef = ref(null)
const handleRef = ref(null)
const viewData = ref({})
const currentAlert = ref(null)

const stats = ref({
  unhandle: 0,
  highRisk: 0,
  today: 0,
  week: 0
})

// 预警类型（无对应字典，保持硬编码）
const alertTypeLabels = {
  '0': '心率异常',
  '1': '血压异常',
  '2': '体温异常',
  '3': '离床过久',
  '4': '活动异常',
  '5': 'SOS求助',
  '6': '其他'
}

const alertTypeTags = {
  '0': 'danger',
  '1': 'warning',
  '2': 'danger',
  '3': 'info',
  '4': 'info',
  '5': 'danger',
  '6': 'warning'
}

function getAlertTypeLabel(type) {
  return alertTypeLabels[type] || '未知'
}

function getAlertTypeTag(type) {
  return alertTypeTags[type] || 'info'
}

function getAlertLevelLabel(level) {
  // 优先使用字典
  if (alert_level.value && alert_level.value.length > 0) {
    const item = alert_level.value.find(opt => String(opt.value) === String(level))
    return item ? item.label : '未知'
  }
  return level === '0' ? '一般' : level === '1' ? '重要' : level === '2' ? '紧急' : '未知'
}

function getAlertLevelType(level) {
  // 优先使用字典
  if (alert_level.value && alert_level.value.length > 0) {
    const item = alert_level.value.find(opt => String(opt.value) === String(level))
    return item ? (item.elTagType || 'info') : 'info'
  }
  return level === '0' ? 'info' : level === '1' ? 'warning' : level === '2' ? 'danger' : 'info'
}

function getHandleStatusLabel(status) {
  // 优先使用字典
  if (alert_handle_status.value && alert_handle_status.value.length > 0) {
    const item = alert_handle_status.value.find(opt => String(opt.value) === String(status))
    return item ? item.label : '未知'
  }
  return status === '0' ? '未处理' : status === '1' ? '已处理' : status === '2' ? '已忽略' : '未知'
}

function getHandleStatusTag(status) {
  // 优先使用字典
  if (alert_handle_status.value && alert_handle_status.value.length > 0) {
    const item = alert_handle_status.value.find(opt => String(opt.value) === String(status))
    return item ? (item.elTagType || 'info') : 'info'
  }
  return status === '0' ? 'danger' : status === '1' ? 'success' : status === '2' ? 'info' : 'info'
}

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    alertType: null,
    alertLevel: null,
    handleStatus: '0',
    startTime: null,
    endTime: null,
    timeData: null
  },
  handleForm: {
    handleType: '1',
    handleResult: null
  },
  handleRules: {
    handleResult: [
      { required: true, message: '处理结果不能为空', trigger: 'blur' }
    ]
  }
})

const { queryParams, handleForm, handleRules } = toRefs(data)

function handleTimeChange(val) {
  if (val) {
    queryParams.value.startTime = val[0]
    queryParams.value.endTime = val[1]
  } else {
    queryParams.value.startTime = null
    queryParams.value.endTime = null
  }
}

function getList() {
  loading.value = true
  listAlertData(queryParams.value).then(response => {
    listData.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function getStats() {
  // 模拟统计数据
  stats.value = {
    unhandle: 5,
    highRisk: 2,
    today: 12,
    week: 45
  }
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    alertType: null,
    alertLevel: null,
    handleStatus: '0',
    startTime: null,
    endTime: null,
    timeData: null
  }
  getList()
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function handleView(row) {
  viewData.value = { ...row }
  viewVisible.value = true
}

function handleDeal(row) {
  currentAlert.value = row
  handleForm.value.handleType = '1'
  handleForm.value.handleResult = null
  handleVisible.value = true
}

function submitHandle() {
  if (!handleRef.value) return
  handleRef.value.validate((valid) => {
    if (!valid) return
    const params = {
      id: currentAlert.value.id,
      handleStatus: handleForm.value.handleType,
      handleResult: handleForm.value.handleResult
    }
    handleAlert(params).then(() => {
      ElMessage.success('处理成功')
      handleVisible.value = false
      getList()
      getStats()
    })
  })
}

function handleBatchHandle() {
  const selected = listData.value.filter(item => ids.value.includes(item.id) && item.handleStatus === '0')
  if (selected.length === 0) {
    ElMessage.warning('请选择未处理的预警')
    return
  }
  ElMessageBox.prompt('请输入处理结果', '批量处理', {
    confirmButtonText: '确定',
    cancelButtonText: '取消'
  }).then(({ value }) => {
    if (!value) {
      ElMessage.warning('请输入处理结果')
      return
    }
    batchHandleAlert(ids.value, value).then(() => {
      ElMessage.success('批量处理成功')
      getList()
      getStats()
    })
  })
}

function handleBatchIgnore() {
  const selected = listData.value.filter(item => ids.value.includes(item.id) && item.handleStatus === '0')
  if (selected.length === 0) {
    ElMessage.warning('请选择未处理的预警')
    return
  }
  ElMessageBox.confirm('确定要忽略选中的预警吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    batchHandleAlert(ids.value, '批量忽略').then(() => {
      ElMessage.success('批量忽略成功')
      getList()
      getStats()
    })
  })
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
}

onMounted(() => {
  getList()
  getStats()
})
</script>

<style lang="scss" scoped>
.mb12 {
  margin-bottom: 12px;
}

.mb8 {
  margin-bottom: 8px;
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

      &.danger {
        color: #f56c6c;
      }

      &.warning {
        color: #e6a23c;
      }

      &.primary {
        color: #409eff;
      }

      &.info {
        color: #909399;
      }
    }
  }
}
</style>
