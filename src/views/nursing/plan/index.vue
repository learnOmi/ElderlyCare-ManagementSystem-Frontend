<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="100px">
      <el-form-item label="计划名称" prop="planName">
        <el-input v-model="queryParams.planName" placeholder="请输入计划名称" clearable style="width: 200px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable style="width: 120px">
          <el-option label="启用" value="0" />
          <el-option label="禁用" value="1" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增计划</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" @click="handleDelete">删除</el-button>
      </el-col>
    </el-row>

    <el-table v-loading="loading" :data="listData" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="序号" width="60" align="center" prop="id" />
      <el-table-column label="计划名称" prop="planName" />
      <el-table-column label="计划描述" prop="description" />
      <el-table-column label="服务等级" prop="levelName" />
      <el-table-column label="排序" prop="sortOrder" width="80" />
      <el-table-column label="状态" width="80" align="center">
        <template #default="scope">
          <el-switch v-model="scope.row.status" @change="handleStatusChange(scope.row)" active-value="0" inactive-value="1" />
        </template>
      </el-table-column>
      <el-table-column label="创建时间" prop="createTime" width="180" />
      <el-table-column label="操作" width="150" align="center">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog v-model="open" title="服务计划管理" width="500px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="计划名称" prop="planName">
          <el-input v-model="form.planName" placeholder="请输入计划名称" />
        </el-form-item>
        <el-form-item label="计划描述" prop="description">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入计划描述" />
        </el-form-item>
        <el-form-item label="服务等级" prop="levelId">
          <el-select v-model="form.levelId" placeholder="请选择服务等级" style="width: 100%">
            <el-option v-for="item in levelOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="排序" prop="sortOrder">
          <el-input-number v-model="form.sortOrder" :min="0" :max="999" placeholder="请输入排序" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="open = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Plan">
import { ref, reactive, toRefs, onMounted, getCurrentInstance } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { listPlan, getPlan, delPlan, addPlan, updatePlan } from '@/api/nursing/plan'
import { listLevel } from '@/api/nursing/level'
import Pagination from '@/components/Pagination'

const { proxy } = getCurrentInstance()

const loading = ref(false)
const open = ref(false)
const title = ref('')
const ids = ref([])
const listData = ref([])
const total = ref(0)
const queryRef = ref(null)
const formRef = ref(null)
const levelOptions = ref([])

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    planName: null,
    status: null
  },
  form: {
    id: null,
    planName: null,
    description: null,
    levelId: null,
    sortOrder: 0,
    status: '0'
  },
  rules: {
    planName: [
      { required: true, message: '计划名称不能为空', trigger: 'blur' }
    ]
  }
})

const { queryParams, form, rules } = toRefs(data)

function getList() {
  loading.value = true
  listPlan(queryParams.value).then(response => {
    listData.value = response.rows.map(item => ({
      ...item,
      status: item.status != null ? String(item.status) : '0'
    }))
    total.value = response.total
    loading.value = false
  })
}

function loadOptions() {
  listLevel({ pageSize: 100 }).then(response => {
    levelOptions.value = response.rows.map(item => ({
      label: item.levelName,
      value: item.id
    }))
  })
}

function reset() {
  form.value = {
    id: null,
    planName: null,
    description: null,
    levelId: null,
    sortOrder: 0,
    status: '0'
  }
  if (formRef.value) formRef.value.resetFields()
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    planName: null,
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
  title.value = '新增服务计划'
}

function handleUpdate(row) {
  reset()
  loadOptions()
  const _id = row.id || ids.value[0]
  getPlan(_id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改服务计划'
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
    delPlan(_ids.join(',')).then(() => {
      ElMessage.success('删除成功')
      getList()
    }).catch(() => {
      ElMessage.error('删除失败')
    })
  })
}

function handleStatusChange(row) {
  let text = row.status === '0' ? '启用' : '停用'
  proxy.$modal.confirm('确认要' + text + '计划"' + row.planName + '"吗?').then(() => {
    return updatePlan({ id: row.id, status: row.status })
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
      updatePlan(form.value).then(() => {
        ElMessage.success('修改成功')
        open.value = false
        getList()
      }).catch(() => {
        ElMessage.error('修改失败')
      })
    } else {
      addPlan(form.value).then(() => {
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
})
</script>