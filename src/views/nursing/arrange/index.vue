<template>
  <div class="app-container">
    <!-- 职责说明 -->
    <el-alert
      title="护理排班：管理护理计划自动生成的任务执行跟踪"
      type="info"
      description="任务来源于护理计划配置，按周期自动生成。护理员执行任务后记录执行结果。如需手动安排临时服务，请前往「临时服务排班」模块。"
      :closable="false"
      show-icon
      class="mb12"
    />

    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="100px">
      <el-form-item label="老人姓名" prop="elderName">
        <el-input
          v-model="queryParams.elderName"
          placeholder="请输入老人姓名"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="护理员" prop="nurseId">
        <el-select v-model="queryParams.nurseId" placeholder="请选择护理员" clearable filterable>
          <el-option
            v-for="item in nurseList"
            :key="item.userId"
            :label="item.nickName"
            :value="item.userId"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="护理项目" prop="projectId">
        <el-select v-model="queryParams.projectId" placeholder="请选择护理项目" clearable filterable>
          <el-option
            v-for="item in projectOptions"
            :key="item.value"
            :label="item.label"
            :value="item.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="期望服务时间" prop="timeData">
        <el-date-picker
          v-model="queryParams.timeData"
          type="datetimerange"
          start-placeholder="开始时间"
          end-placeholder="结束时间"
          format="YYYY-MM-DD HH:mm:ss"
          value-format="YYYY-MM-DD HH:mm:ss"
          @change="handleTimeChange"
          clearable
        />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <!-- Tab 状态筛选 -->
    <div class="arrange-tabs">
      <el-radio-group v-model="queryParams.status" @change="changeStatus">
        <el-radio-button :value="1">待执行</el-radio-button>
        <el-radio-button :value="2">已执行</el-radio-button>
        <el-radio-button :value="3">已取消</el-radio-button>
      </el-radio-group>
    </div>

    <!-- 数据表格 -->
    <el-table v-loading="loading" :data="taskList">
      <el-table-column label="序号" type="index" align="center" width="55" />
      <el-table-column label="老人姓名" align="center" prop="elderName" width="150" />
      <el-table-column label="床位号" align="center" prop="bedNumber" width="120" />
      <el-table-column label="护理项目" align="center" prop="projectName" width="200" show-overflow-tooltip />
      <el-table-column label="项目类型" align="center" prop="taskType" width="140">
        <template #default="scope">
          <el-tag :type="scope.row.taskType === 2 ? 'success' : 'info'" size="small">
            {{ scope.row.taskType === 2 ? '护理计划内' : '护理计划外' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="护理员" align="center" prop="nursingName" width="180" show-overflow-tooltip />
      <el-table-column label="期望服务时间" align="center" prop="estimatedServerTime" width="180" />
      <el-table-column label="创建时间" align="center" prop="createTime" width="180" />
      <el-table-column label="操作" align="center" fixed="right" width="300">
        <template #default="scope">
          <el-button link type="primary" icon="View" @click="handleCheck(scope.row)">查看</el-button>
          <el-button
            v-if="scope.row.status === 1 && scope.row.count !== 1"
            link
            type="primary"
            icon="VideoPlay"
            @click="handleExecute(scope.row)"
          >执行</el-button>
          <el-button
            v-if="scope.row.status === 1 && scope.row.count !== 1"
            link
            type="primary"
            icon="Clock"
            @click="handleChangeDate(scope.row)"
          >改期</el-button>
          <el-button
            v-if="scope.row.status === 1 && scope.row.count !== 1"
            link
            type="primary"
            icon="CircleClose"
            @click="handleCancel(scope.row)"
          >取消</el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 分页 -->
    <pagination
      v-show="total > 0"
      :total="total"
      v-model:page="queryParams.pageNum"
      v-model:limit="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 取消弹窗 -->
    <CancelDialog
      ref="cancelRef"
      :visible="cancelVisible"
      @close="cancelVisible = false"
      @submit="handleCancelSubmit"
    />

    <!-- 执行弹窗 -->
    <ExecuteDialog
      ref="executeRef"
      :visible="executeVisible"
      @close="executeVisible = false"
      @submit="handleExecuteSubmit"
    />

    <!-- 改期弹窗 -->
    <TimeDialog
      ref="timeRef"
      :visible="timeVisible"
      :time-data="currentTaskTime"
      @close="timeVisible = false"
      @submit="handleTimeSubmit"
    />
  </div>
</template>

<script setup name="Arrange">
import { ref, reactive, toRefs, getCurrentInstance, onMounted } from 'vue'
import {
  listNursingTask,
  cancelPlan,
  executePlan,
  changePlanTime
} from '@/api/nursing/arrange'
import { listUser } from '@/api/system/user'
import dayjs from 'dayjs'
import CancelDialog from './components/CancelDialog.vue'
import ExecuteDialog from './components/ExecuteDialog.vue'
import TimeDialog from './components/TimeDialog.vue'

const { proxy } = getCurrentInstance()

// ---------- 数据 ----------
const taskList = ref([])
const loading = ref(true)
const showSearch = ref(true)
const total = ref(0)
const nurseList = ref([])
const projectOptions = ref([])

// 弹窗状态
const cancelVisible = ref(false)
const executeVisible = ref(false)
const timeVisible = ref(false)
const cancelRef = ref(null)
const executeRef = ref(null)
const timeRef = ref(null)

let taskId = ref(null)
let currentTaskTime = ref('')

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    elderName: null,
    nurseId: null,
    projectId: null,
    timeData: null,
    startTime: null,
    endTime: null,
    status: 1
  }
})

const { queryParams } = toRefs(data)

// ---------- 时间处理 ----------
function handleTimeChange(val) {
  if (val) {
    queryParams.value.startTime = val[0]
    queryParams.value.endTime = val[1]
  } else {
    queryParams.value.startTime = null
    queryParams.value.endTime = null
  }
}

// ---------- Tab 切换 ----------
function changeStatus() {
  queryParams.value.pageNum = 1
  getList()
}

// ---------- 查询 ----------
function getList() {
  loading.value = true
  listNursingTask(queryParams.value).then(response => {
    taskList.value = response.rows || []
    total.value = response.total || 0
    loading.value = false
  }).catch(() => {
    loading.value = false
  })
}

/** 搜索 */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** 重置 */
function resetQuery() {
  proxy.resetForm('queryRef')
  queryParams.value.timeData = null
  queryParams.value.startTime = null
  queryParams.value.endTime = null
  queryParams.value.status = 1
  handleQuery()
}

// ---------- 取消任务 ----------
function handleCancel(row) {
  taskId.value = row.id
  cancelVisible.value = true
}

function handleCancelSubmit(val) {
  cancelPlan({ taskId: taskId.value, reason: val.reason }).then(() => {
    proxy.$modal.msgSuccess('取消成功')
    cancelVisible.value = false
    cancelRef.value?.handleClear()
    getList()
  })
}

// ---------- 执行任务 ----------
function handleExecute(row) {
  taskId.value = row.id
  executeVisible.value = true
}

function handleExecuteSubmit(val) {
  const params = {
    taskId: taskId.value,
    estimatedServerTime: dayjs(val.estimatedServerTime).format('YYYY-MM-DD HH:mm:ss'),
    taskImage: val.taskImage,
    mark: val.mark
  }
  executePlan(params).then(res => {
    if (res.code === 200) {
      proxy.$modal.msgSuccess('执行成功')
      executeVisible.value = false
      executeRef.value?.handleClear()
      getList()
    } else {
      proxy.$modal.msgError(res.msg || '执行失败')
    }
  })
}

// ---------- 改期 ----------
function handleChangeDate(row) {
  taskId.value = row.id
  currentTaskTime.value = row.estimatedServerTime
  timeVisible.value = true
}

function handleTimeSubmit(val) {
  changePlanTime({ taskId: taskId.value, estimatedServerTime: val.estimatedServerTime }).then(() => {
    proxy.$modal.msgSuccess('修改成功')
    timeVisible.value = false
    timeRef.value?.handleClear()
    getList()
  })
}

// ---------- 查看详情 ----------
function handleCheck(row) {
  proxy.$router.push({
    path: '/nursing/arrange/details',
    query: { id: row.id }
  })
}

// ---------- 初始化 ----------
onMounted(() => {
  // 查询护理员列表
  listUser({ deptId: '201', pageNum: 1, pageSize: 9999 }).then(res => {
    nurseList.value = res.rows || []
  })
  getList()
})
</script>

<style lang="scss" scoped>
.arrange-tabs {
  padding: 12px 0;
}
</style>
