<template>
  <div class="app-container">
    <!-- 职责说明 -->
    <el-alert
      title="设备管理：管理养老院的智能监测设备"
      type="info"
      description="管理智能床垫、智能手环、智能摄像头等设备。设备绑定后可实时监测老人健康数据和床位状态。"
      :closable="false"
      show-icon
      class="mb12"
    />

    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="100px">
      <el-form-item label="设备名称" prop="deviceName">
        <el-input v-model="queryParams.deviceName" placeholder="请输入设备名称" clearable style="width: 180px" @keyup.enter="handleQuery" />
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
      <el-form-item label="绑定状态" prop="bindStatus">
        <el-select v-model="queryParams.bindStatus" placeholder="请选择状态" clearable style="width: 130px">
          <el-option label="未绑定" value="0" />
          <el-option label="已绑定" value="1" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增设备</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" :disabled="multiple" @click="handleDelete">删除</el-button>
      </el-col>
    </el-row>

    <el-table v-loading="loading" :data="listData" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="序号" width="60" align="center" prop="id" />
      <el-table-column label="设备名称" prop="deviceName" />
      <el-table-column label="设备编号" prop="deviceNo" width="150" />
      <el-table-column label="设备类型" width="120" align="center">
        <template #default="scope">
          <el-tag :type="getDeviceTypeTag(scope.row.deviceType)">
            {{ getDeviceTypeLabel(scope.row.deviceType) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="绑定状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getDictTagType(device_bind_status, scope.row.bindStatus)">
            {{ getDictLabel(device_bind_status, scope.row.bindStatus) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="绑定对象" prop="bindName" width="150">
        <template #default="scope">
          {{ scope.row.bindName || '-' }}
        </template>
      </el-table-column>
      <el-table-column label="在线状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getDictTagType(device_online_status, scope.row.onlineStatus)" effect="plain">
            {{ getDictLabel(device_online_status, scope.row.onlineStatus) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="创建时间" prop="createTime" width="180" />
      <el-table-column label="操作" width="250" align="center">
        <template #default="scope">
          <el-button link type="primary" icon="View" @click="handleView(scope.row)">详情</el-button>
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
          <el-button
            v-if="scope.row.bindStatus === '0'"
            link
            type="success"
            icon="Link"
            @click="handleBindBed(scope.row)"
          >绑定床位</el-button>
          <el-button
            v-else
            link
            type="warning"
            icon="Link"
            @click="handleUnbind(scope.row)"
          >解绑</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <!-- 设备详情弹窗 -->
    <el-dialog v-model="viewVisible" title="设备详情" width="700px" append-to-body>
      <el-descriptions :column="2" border>
        <el-descriptions-item label="设备名称">{{ viewData.deviceName || '-' }}</el-descriptions-item>
        <el-descriptions-item label="设备编号">{{ viewData.deviceNo || '-' }}</el-descriptions-item>
        <el-descriptions-item label="设备类型">{{ getDeviceTypeLabel(viewData.deviceType) }}</el-descriptions-item>
        <el-descriptions-item label="绑定状态">
          <el-tag :type="getDictTagType(device_bind_status, viewData.bindStatus)">
            {{ getDictLabel(device_bind_status, viewData.bindStatus) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="绑定对象">{{ viewData.bindName || '-' }}</el-descriptions-item>
        <el-descriptions-item label="在线状态">
          <el-tag :type="getDictTagType(device_online_status, viewData.onlineStatus)">
            {{ getDictLabel(device_online_status, viewData.onlineStatus) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="设备描述" :span="2">{{ viewData.description || '-' }}</el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ viewData.createTime || '-' }}</el-descriptions-item>
      </el-descriptions>

      <!-- 实时数据图表 -->
      <div v-if="viewData.bindStatus === '1'" class="device-data-chart">
        <h4>实时监测数据</h4>
        <el-row :gutter="20">
          <el-col :span="12">
            <div ref="heartRateChartRef" style="width: 100%; height: 200px;"></div>
          </el-col>
          <el-col :span="12">
            <div ref="sleepChartRef" style="width: 100%; height: 200px;"></div>
          </el-col>
        </el-row>
      </div>
    </el-dialog>

    <!-- 新增/修改弹窗 -->
    <el-dialog v-model="open" :title="title" width="500px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="设备名称" prop="deviceName">
          <el-input v-model="form.deviceName" placeholder="请输入设备名称" />
        </el-form-item>
        <el-form-item label="设备编号" prop="deviceNo">
          <el-input v-model="form.deviceNo" placeholder="请输入设备编号" />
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
        <el-form-item label="设备描述" prop="description">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入设备描述" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="open = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>

    <!-- 绑定床位弹窗 -->
    <el-dialog title="绑定床位" v-model="bindVisible" width="500px" append-to-body>
      <el-form ref="bindRef" :model="bindForm" label-width="100px">
        <el-form-item label="设备名称" disabled>
          <el-input :value="bindForm.deviceName" disabled />
        </el-form-item>
        <el-form-item label="选择床位" prop="bedId">
          <el-select v-model="bindForm.bedId" placeholder="请选择床位" style="width: 100%" filterable>
            <el-option
              v-for="item in bedOptions"
              :key="item.id"
              :label="item.bedNumber + ' (' + item.roomName + ')'"
              :value="item.id"
            />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="bindVisible = false">取消</el-button>
        <el-button type="primary" @click="submitBind">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Device">
import { ref, reactive, toRefs, onMounted, onUnmounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { listDevice, getDevice, delDevice, addDevice, updateDevice, bindDeviceBed, unbindDevice } from '@/api/nursing/device'
import { listBed } from '@/api/nursing/bed'
import { getDictLabel, getDictTagType, useNursingDict } from '@/utils/nursingDict'

// 使用字典获取设备绑定状态和在线状态
const { device_bind_status, device_online_status } = useNursingDict('device_bind_status', 'device_online_status')

const loading = ref(false)
const open = ref(false)
const viewVisible = ref(false)
const bindVisible = ref(false)
const title = ref('')
const ids = ref([])
const listData = ref([])
const bedOptions = ref([])
const total = ref(0)
const queryRef = ref(null)
const formRef = ref(null)
const bindRef = ref(null)
const viewData = ref({})
let onlineTimer = null

const deviceTypeLabels = {
  '0': '智能床垫',
  '1': '智能手环',
  '2': '智能摄像头',
  '3': '智能呼叫器',
  '4': '其他设备'
}

const deviceTypeTags = {
  '0': 'primary',
  '1': 'success',
  '2': 'warning',
  '3': 'info',
  '4': 'danger'
}

function getDeviceTypeLabel(type) {
  return deviceTypeLabels[type] || '未知'
}

function getDeviceTypeTag(type) {
  return deviceTypeTags[type] || 'info'
}

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    deviceName: null,
    deviceType: null,
    bindStatus: null
  },
  form: {
    id: null,
    deviceName: null,
    deviceNo: null,
    deviceType: null,
    description: null
  },
  bindForm: {
    deviceId: null,
    deviceName: null,
    bedId: null
  },
  rules: {
    deviceName: [
      { required: true, message: '设备名称不能为空', trigger: 'blur' }
    ],
    deviceNo: [
      { required: true, message: '设备编号不能为空', trigger: 'blur' }
    ],
    deviceType: [
      { required: true, message: '设备类型不能为空', trigger: 'change' }
    ]
  }
})

const { queryParams, form, rules, bindForm } = toRefs(data)

function getList() {
  loading.value = true
  listDevice(queryParams.value).then(response => {
    listData.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function reset() {
  form.value = {
    id: null,
    deviceName: null,
    deviceNo: null,
    deviceType: null,
    description: null
  }
  if (formRef.value) formRef.value.resetFields()
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    deviceName: null,
    deviceType: null,
    bindStatus: null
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
  title.value = '新增设备'
}

function handleUpdate(row) {
  reset()
  const _id = row.id || ids.value[0]
  getDevice(_id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改设备'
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
    delDevice(_ids.join(',')).then(() => {
      ElMessage.success('删除成功')
      getList()
    })
  })
}

function submitForm() {
  if (!formRef.value) return
  formRef.value.validate((valid) => {
    if (!valid) return
    if (form.value.id) {
      updateDevice(form.value).then(() => {
        ElMessage.success('修改成功')
        open.value = false
        getList()
      })
    } else {
      addDevice(form.value).then(() => {
        ElMessage.success('新增成功')
        open.value = false
        getList()
      })
    }
  })
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
}

function handleBindBed(row) {
  listBed({ pageSize: 500 }).then(response => {
    bedOptions.value = (response.rows || []).map(bed => ({
      id: bed.id,
      bedNumber: bed.bedNumber,
      roomName: bed.roomName || ''
    }))
  })
  bindForm.value = {
    deviceId: row.id,
    deviceName: row.deviceName,
    bedId: null
  }
  bindVisible.value = true
}

function submitBind() {
  if (!bindForm.value.bedId) {
    ElMessage.warning('请选择要绑定的床位')
    return
  }
  bindDeviceBed({
    deviceId: bindForm.value.deviceId,
    bedId: bindForm.value.bedId
  }).then(() => {
    ElMessage.success('绑定成功')
    bindVisible.value = false
    getList()
  }).catch(() => {
    ElMessage.error('绑定失败')
  })
}

function handleUnbind(row) {
  ElMessageBox.confirm('确定要解绑设备 "' + row.deviceName + '" 吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    unbindDevice(row.id).then(() => {
      ElMessage.success('解绑成功')
      getList()
    })
  })
}

onMounted(() => {
  getList()
  
  onlineTimer = setInterval(() => {
    listDevice(queryParams.value).then(response => {
      const newData = response.rows || []
      listData.value = listData.value.map(item => {
        const newItem = newData.find(d => d.id === item.id)
        return newItem ? { ...item, onlineStatus: newItem.onlineStatus } : item
      })
    }).catch(() => {})
  }, 10000)
})

onUnmounted(() => {
  if (onlineTimer) {
    clearInterval(onlineTimer)
    onlineTimer = null
  }
})
</script>

<style lang="scss" scoped>
.mb12 {
  margin-bottom: 12px;
}

.device-data-chart {
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid #ebeef5;

  h4 {
    margin: 0 0 15px 0;
    font-size: 14px;
    color: #303133;
  }
}
</style>
