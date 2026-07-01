<template>
  <div class="app-container">
    <!-- 职责说明 -->
    <el-alert
      title="临时服务排班：手动安排临时性、计划外的服务任务"
      type="warning"
      description="用于安排护理计划之外的临时服务，如临时加护、特殊服务等。护理计划自动生成的任务请前往「护理排班」模块查看和执行。"
      :closable="false"
      show-icon
      class="mb12"
    />

    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="100px">
      <el-form-item label="老人姓名" prop="elderName">
        <el-input v-model="queryParams.elderName" placeholder="请输入老人姓名" clearable style="width: 200px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="服务项目" prop="projectId">
        <el-select v-model="queryParams.projectId" placeholder="请选择服务项目" clearable style="width: 150px">
          <el-option v-for="item in projectOptions" :key="item.value" :label="item.label" :value="item.value" />
        </el-select>
      </el-form-item>
      <el-form-item label="服务状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择服务状态" clearable style="width: 130px">
          <el-option label="待执行" :value="0" />
          <el-option label="已执行" :value="1" />
          <el-option label="已取消" :value="2" />
          <el-option label="执行中" :value="3" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增排班</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" @click="handleDelete">删除</el-button>
      </el-col>
    </el-row>

    <el-table v-loading="loading" :data="listData" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="序号" width="60" align="center" prop="id" />
      <el-table-column label="老人姓名" prop="elderName" />
      <el-table-column label="服务项目" prop="projectName" />
      <el-table-column label="计划日期" prop="planDate" width="120" />
      <el-table-column label="计划时间" prop="planTime" width="100" />
      <el-table-column label="服务状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getStatusType(scope.row.status)">
            {{ getStatusLabel(scope.row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="护理员" prop="nurseName" />
      <el-table-column label="执行人" prop="executeBy" />
      <el-table-column label="备注" prop="remark" />
      <el-table-column label="创建时间" prop="createTime" width="180" />
      <el-table-column label="操作" width="250" align="center">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
          <el-button v-if="scope.row.status === 0" link type="success" @click="handleStart(scope.row)">开始</el-button>
          <el-button v-if="scope.row.status === 3" link type="primary" @click="handleComplete(scope.row)">完成</el-button>
          <el-button v-if="scope.row.status === 0 || scope.row.status === 3" link type="warning" @click="handleCancel(scope.row)">取消</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog v-model="open" title="临时服务排班" width="600px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="老人姓名" prop="elderId">
          <el-select v-model="form.elderId" placeholder="请选择老人" style="width: 100%">
            <el-option v-for="item in oldPeopleOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="服务项目" prop="projectId">
          <el-select v-model="form.projectId" placeholder="请选择服务项目" style="width: 100%">
            <el-option v-for="item in projectOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="计划日期" prop="planDate">
          <el-date-picker v-model="form.planDate" type="date" placeholder="请选择计划日期" style="width: 100%" />
        </el-form-item>
        <el-form-item label="计划时间" prop="planTime">
          <el-input v-model="form.planTime" placeholder="如：08:00-09:00" />
        </el-form-item>
        <el-form-item label="护理员" prop="nurseId">
          <el-input v-model="form.nurseId" placeholder="请输入护理员ID" />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" :rows="3" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="open = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="ServeArrange">
import { ref, reactive, toRefs, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { listServeArrange, getServeArrange, delServeArrange, addServeArrange, updateServeArrange } from '@/api/nursing/serveArrange'
import { listElderPageQuery } from '@/api/nursing/elder'
import { listProject } from '@/api/nursing/project'
import Pagination from '@/components/Pagination'

const loading = ref(false)
const open = ref(false)
const title = ref('')
const ids = ref([])
const listData = ref([])
const total = ref(0)
const queryRef = ref(null)
const formRef = ref(null)
const oldPeopleOptions = ref([])
const projectOptions = ref([])

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    elderName: null,
    projectId: null,
    status: null
  },
  form: {
    id: null,
    elderId: null,
    projectId: null,
    planDate: null,
    planTime: null,
    nurseId: null,
    status: 0,
    remark: null
  },
  rules: {
    elderId: [
      { required: true, message: '老人不能为空', trigger: 'change' }
    ],
    projectId: [
      { required: true, message: '服务项目不能为空', trigger: 'change' }
    ],
    planDate: [
      { required: true, message: '计划日期不能为空', trigger: 'change' }
    ],
    planTime: [
      { required: true, message: '计划时间不能为空', trigger: 'blur' }
    ]
  }
})

const { queryParams, form, rules } = toRefs(data)

// 状态映射：0:待执行, 1:已执行, 2:已取消, 3:执行中
function getStatusType(status) {
  const map = { 0: 'info', 1: 'success', 2: 'danger', 3: 'warning' }
  return map[status] || 'info'
}

function getStatusLabel(status) {
  const map = { 0: '待执行', 1: '已执行', 2: '已取消', 3: '执行中' }
  return map[status] || '未知'
}

function getList() {
  loading.value = true
  listServeArrange(queryParams.value).then(response => {
    listData.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function loadOptions() {
  listElderPageQuery({ pageSize: 200 }).then(response => {
    oldPeopleOptions.value = response.rows.map(item => ({
      label: item.name,
      value: item.id
    }))
  })
  listProject({ pageSize: 100 }).then(response => {
    projectOptions.value = response.rows.map(item => ({
      label: item.name,
      value: item.id
    }))
  })
}

function reset() {
  form.value = {
    id: null,
    elderId: null,
    projectId: null,
    planDate: null,
    planTime: null,
    nurseId: null,
    status: 0,
    remark: null
  }
  if (formRef.value) formRef.value.resetFields()
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    elderName: null,
    projectId: null,
    status: null
  }
  getList()
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function handleAdd() {
  reset()
  loadOptions()
  open.value = true
  title.value = '新增服务排班'
}

function handleUpdate(row) {
  reset()
  loadOptions()
  const _id = row.id || ids.value[0]
  getServeArrange(_id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改服务排班'
  })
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
    delServeArrange(_ids.join(',')).then(() => {
      ElMessage.success('删除成功')
      getList()
    }).catch(() => {
      ElMessage.error('删除失败')
    })
  })
}

function handleStart(row) {
  ElMessageBox.confirm('确定要开始该服务吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    updateServeArrange({ ...row, status: 3 }).then(() => {
      ElMessage.success('服务已开始')
      getList()
    }).catch(() => {
      ElMessage.error('操作失败')
    })
  })
}

function handleComplete(row) {
  ElMessageBox.confirm('确定要完成该服务吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    updateServeArrange({ ...row, status: 1 }).then(() => {
      ElMessage.success('服务已完成')
      getList()
    }).catch(() => {
      ElMessage.error('操作失败')
    })
  })
}

function handleCancel(row) {
  ElMessageBox.confirm('确定要取消该服务吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    updateServeArrange({ ...row, status: 2 }).then(() => {
      ElMessage.success('服务已取消')
      getList()
    }).catch(() => {
      ElMessage.error('操作失败')
    })
  })
}

function submitForm() {
  if (!formRef.value) return
  formRef.value.validate((valid) => {
    if (!valid) return
    if (form.value.id) {
      updateServeArrange(form.value).then(() => {
        ElMessage.success('修改成功')
        open.value = false
        getList()
      }).catch(() => {
        ElMessage.error('修改失败')
      })
    } else {
      addServeArrange(form.value).then(() => {
        ElMessage.success('新增成功')
        open.value = false
        getList()
      }).catch(() => {
        ElMessage.error('新增失败')
      })
    }
  })
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
}

onMounted(() => {
  getList()
  loadOptions()
})
</script>
