<template>
  <div class="app-container">
    <!-- 职责说明 -->
    <el-alert
      title="预警规则：配置智能设备监测预警规则"
      type="info"
      description="当监测数据超出设定阈值时，系统将自动触发预警并通知相关人员。配置合理的预警规则可以及时发现老人健康异常。"
      :closable="false"
      show-icon
      class="mb12"
    />

    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="100px">
      <el-form-item label="规则名称" prop="ruleName">
        <el-input v-model="queryParams.ruleName" placeholder="请输入规则名称" clearable style="width: 180px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="设备类型" prop="deviceType">
        <el-select v-model="queryParams.deviceType" placeholder="请选择设备类型" clearable style="width: 150px">
          <el-option label="智能床垫" value="0" />
          <el-option label="智能手环" value="1" />
          <el-option label="智能摄像头" value="2" />
          <el-option label="智能呼叫器" value="3" />
          <el-option label="其他设备" value="4" />
        </el-select>
      </el-form-item>
      <el-form-item label="预警级别" prop="alertLevel">
        <el-select v-model="queryParams.alertLevel" placeholder="请选择预警级别" clearable style="width: 130px">
          <el-option label="低" value="0" />
          <el-option label="中" value="1" />
          <el-option label="高" value="2" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增规则</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete">删除</el-button>
      </el-col>
    </el-row>

    <el-table v-loading="loading" :data="listData" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="序号" width="60" align="center" prop="id" />
      <el-table-column label="规则名称" prop="ruleName" />
      <el-table-column label="规则编码" prop="ruleCode" width="150" />
      <el-table-column label="设备类型" width="120" align="center">
        <template #default="scope">
          {{ getDeviceTypeLabel(scope.row.deviceType) }}
        </template>
      </el-table-column>
      <el-table-column label="监测指标" prop="monitorIndex" width="120" />
      <el-table-column label="阈值条件" prop="threshold" width="150">
        <template #default="scope">
          {{ scope.row.minValue }} ~ {{ scope.row.maxValue }} {{ scope.row.unit || '' }}
        </template>
      </el-table-column>
      <el-table-column label="预警级别" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getAlertLevelType(scope.row.alertLevel)">
            {{ getAlertLevelLabel(scope.row.alertLevel) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="状态" width="80" align="center">
        <template #default="scope">
          <el-switch v-model="scope.row.status" @change="handleStatusChange(scope.row)" active-value="0" inactive-value="1" />
        </template>
      </el-table-column>
      <el-table-column label="创建时间" prop="createTime" width="180" />
      <el-table-column label="操作" width="180" align="center">
        <template #default="scope">
          <el-button link type="primary" icon="View" @click="handleView(scope.row)">详情</el-button>
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <!-- 规则详情弹窗 -->
    <el-dialog v-model="viewVisible" title="规则详情" width="600px" append-to-body>
      <el-descriptions :column="2" border>
        <el-descriptions-item label="规则名称">{{ viewData.ruleName || '-' }}</el-descriptions-item>
        <el-descriptions-item label="规则编码">{{ viewData.ruleCode || '-' }}</el-descriptions-item>
        <el-descriptions-item label="设备类型">{{ getDeviceTypeLabel(viewData.deviceType) }}</el-descriptions-item>
        <el-descriptions-item label="监测指标">{{ viewData.monitorIndex || '-' }}</el-descriptions-item>
        <el-descriptions-item label="最小阈值">{{ viewData.minValue || '-' }} {{ viewData.unit || '' }}</el-descriptions-item>
        <el-descriptions-item label="最大阈值">{{ viewData.maxValue || '-' }} {{ viewData.unit || '' }}</el-descriptions-item>
        <el-descriptions-item label="预警级别">
          <el-tag :type="getAlertLevelType(viewData.alertLevel)">
            {{ getAlertLevelLabel(viewData.alertLevel) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="viewData.status === '0' ? 'success' : 'info'">
            {{ viewData.status === '0' ? '启用' : '禁用' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="规则描述" :span="2">{{ viewData.description || '-' }}</el-descriptions-item>
      </el-descriptions>
    </el-dialog>

    <!-- 新增/修改弹窗 -->
    <el-dialog v-model="open" :title="title" width="500px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="规则名称" prop="ruleName">
          <el-input v-model="form.ruleName" placeholder="请输入规则名称" />
        </el-form-item>
        <el-form-item label="规则编码" prop="ruleCode">
          <el-input v-model="form.ruleCode" placeholder="请输入规则编码" />
        </el-form-item>
        <el-form-item label="设备类型" prop="deviceType">
          <el-select v-model="form.deviceType" placeholder="请选择设备类型" style="width: 100%">
            <el-option label="智能床垫" value="0" />
            <el-option label="智能手环" value="1" />
            <el-option label="智能摄像头" value="2" />
            <el-option label="智能呼叫器" value="3" />
            <el-option label="其他设备" value="4" />
          </el-select>
        </el-form-item>
        <el-form-item label="监测指标" prop="monitorIndex">
          <el-input v-model="form.monitorIndex" placeholder="如：心率、血压、体温等" />
        </el-form-item>
        <el-form-item label="最小阈值" prop="minValue">
          <el-input-number v-model="form.minValue" :precision="1" placeholder="最小值" style="width: 100%" />
        </el-form-item>
        <el-form-item label="最大阈值" prop="maxValue">
          <el-input-number v-model="form.maxValue" :precision="1" placeholder="最大值" style="width: 100%" />
        </el-form-item>
        <el-form-item label="单位" prop="unit">
          <el-input v-model="form.unit" placeholder="如：次/分、mmHg、°C" />
        </el-form-item>
        <el-form-item label="预警级别" prop="alertLevel">
          <el-select v-model="form.alertLevel" placeholder="请选择预警级别" style="width: 100%">
            <el-option label="低" value="0" />
            <el-option label="中" value="1" />
            <el-option label="高" value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="规则描述" prop="description">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入规则描述" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="open = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="AlertRule">
import { ref, reactive, toRefs, onMounted, getCurrentInstance } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { listAlertRule, getAlertRule, delAlertRule, addAlertRule, updateAlertRule, changeAlertRuleStatus } from '@/api/nursing/alertRule'

const { proxy } = getCurrentInstance()

const loading = ref(false)
const open = ref(false)
const viewVisible = ref(false)
const title = ref('')
const ids = ref([])
const multiple = ref(true)
const listData = ref([])
const total = ref(0)
const queryRef = ref(null)
const formRef = ref(null)
const viewData = ref({})

const deviceTypeLabels = {
  '0': '智能床垫',
  '1': '智能手环',
  '2': '智能摄像头',
  '3': '智能呼叫器',
  '4': '其他设备'
}

const alertLevelLabels = {
  '0': '低',
  '1': '中',
  '2': '高'
}

const alertLevelTypes = {
  '0': 'info',
  '1': 'warning',
  '2': 'danger'
}

function getDeviceTypeLabel(type) {
  return deviceTypeLabels[type] || '未知'
}

function getAlertLevelLabel(level) {
  return alertLevelLabels[level] || '未知'
}

function getAlertLevelType(level) {
  return alertLevelTypes[level] || 'info'
}

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    ruleName: null,
    deviceType: null,
    alertLevel: null
  },
  form: {
    id: null,
    ruleName: null,
    ruleCode: null,
    deviceType: null,
    monitorIndex: null,
    minValue: null,
    maxValue: null,
    unit: null,
    alertLevel: '0',
    description: null
  },
  rules: {
    ruleName: [
      { required: true, message: '规则名称不能为空', trigger: 'blur' }
    ],
    ruleCode: [
      { required: true, message: '规则编码不能为空', trigger: 'blur' }
    ],
    deviceType: [
      { required: true, message: '设备类型不能为空', trigger: 'change' }
    ],
    monitorIndex: [
      { required: true, message: '监测指标不能为空', trigger: 'blur' }
    ]
  }
})

const { queryParams, form, rules } = toRefs(data)

function getList() {
  loading.value = true
  listAlertRule(queryParams.value).then(response => {
    listData.value = response.rows.map(item => ({
      ...item,
      status: item.status != null ? String(item.status) : '0'
    }))
    total.value = response.total
    loading.value = false
  })
}

function reset() {
  form.value = {
    id: null,
    ruleName: null,
    ruleCode: null,
    deviceType: null,
    monitorIndex: null,
    minValue: null,
    maxValue: null,
    unit: null,
    alertLevel: '0',
    description: null
  }
  if (formRef.value) formRef.value.resetFields()
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    ruleName: null,
    deviceType: null,
    alertLevel: null
  }
  getList()
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function handleAdd() {
  reset()
  open.value = true
  title.value = '新增预警规则'
}

function handleUpdate(row) {
  reset()
  const _id = row.id || ids.value[0]
  getAlertRule(_id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改预警规则'
  })
}

function handleView(row) {
  viewData.value = { ...row }
  viewVisible.value = true
}

function handleDelete(row) {
  const _ids = row ? [row.id] : ids.value
  if (!_ids || _ids.length === 0) {
    ElMessage.warning('请选择要删除的数据')
    return
  }
  ElMessageBox.confirm('确定要删除选中的数据吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    delAlertRule(_ids.join(',')).then(() => {
      ElMessage.success('删除成功')
      getList()
    })
  })
}

function handleStatusChange(row) {
  let text = row.status === '0' ? '启用' : '停用'
  proxy.$modal.confirm('确认要' + text + '规则"' + row.ruleName + '"吗?').then(() => {
    return updateAlertRule({ id: row.id, status: row.status })
  }).then(() => {
    proxy.$modal.msgSuccess(text + '成功')
  }).catch(() => {
    row.status = row.status === '0' ? '1' : '0'
  })
}

function submitForm() {
  if (!formRef.value) return
  formRef.value.validate((valid) => {
    if (!valid) return
    if (form.value.id) {
      updateAlertRule(form.value).then(() => {
        ElMessage.success('修改成功')
        open.value = false
        getList()
      })
    } else {
      addAlertRule(form.value).then(() => {
        ElMessage.success('新增成功')
        open.value = false
        getList()
      })
    }
  })
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  multiple.value = !selection.length
}

onMounted(() => {
  getList()
})
</script>

<style lang="scss" scoped>
.mb12 {
  margin-bottom: 12px;
}
</style>
