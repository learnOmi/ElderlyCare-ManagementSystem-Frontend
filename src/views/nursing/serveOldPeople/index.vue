<template>
  <div class="app-container">
    <el-alert
      title="服务老人管理：为老人配置护理等级和护理计划"
      type="info"
      description="管理老人的护理服务配置，包括护理等级和护理计划的分配。"
      :closable="false"
      show-icon
      class="mb12"
    />

    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="100px">
      <el-form-item label="老人姓名" prop="name">
        <el-input v-model="queryParams.name" placeholder="请输入老人姓名" clearable style="width: 200px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="护理等级" prop="levelId">
        <el-select v-model="queryParams.levelId" placeholder="请选择护理等级" clearable style="width: 150px">
          <el-option v-for="item in levelOptions" :key="item.value" :label="item.label" :value="item.value" />
        </el-select>
      </el-form-item>
      <el-form-item label="护理计划" prop="planId">
        <el-select v-model="queryParams.planId" placeholder="请选择护理计划" clearable style="width: 150px">
          <el-option v-for="item in planOptions" :key="item.value" :label="item.label" :value="item.value" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增服务</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" @click="handleDelete">删除</el-button>
      </el-col>
    </el-row>

    <el-table v-loading="loading" :data="listData" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="序号" width="60" align="center" prop="id" />
      <el-table-column label="老人姓名" prop="name" />
      <el-table-column label="护理等级" prop="levelName" />
      <el-table-column label="护理计划" prop="planName" />
      <el-table-column label="入住状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="scope.row.checkInStatus === 1 ? 'success' : 'info'">
            {{ scope.row.checkInStatus === 1 ? '已入住' : scope.row.checkInStatus === 2 ? '已退住' : '未入住' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="备注" prop="remark" />
      <el-table-column label="创建时间" prop="createTime" width="180" />
      <el-table-column label="操作" width="150" align="center">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog v-model="open" title="服务老人管理" width="600px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="老人姓名" prop="name">
          <el-input v-model="form.name" placeholder="请输入老人姓名" />
        </el-form-item>
        <el-form-item label="护理等级" prop="levelId">
          <el-select v-model="form.levelId" placeholder="请选择护理等级" style="width: 100%">
            <el-option v-for="item in levelOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="护理计划" prop="planId">
          <el-select v-model="form.planId" placeholder="请选择护理计划" style="width: 100%">
            <el-option v-for="item in planOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="form.remark" type="textarea" :rows="2" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="open = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="ServeOldPeople">
import { ref, reactive, toRefs, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { listServeOldPeople, getServeOldPeople, delServeOldPeople, addServeOldPeople, updateServeOldPeople } from '@/api/nursing/serveOldPeople'
import { listLevel } from '@/api/nursing/level'
import { listPlan } from '@/api/nursing/plan'
import Pagination from '@/components/Pagination'

const loading = ref(false)
const open = ref(false)
const title = ref('')
const ids = ref([])
const listData = ref([])
const total = ref(0)
const queryRef = ref(null)
const formRef = ref(null)
const levelOptions = ref([])
const planOptions = ref([])

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    name: null,
    levelId: null,
    planId: null
  },
  form: {
    id: null,
    name: null,
    levelId: null,
    planId: null,
    remark: null
  },
  rules: {
    name: [
      { required: true, message: '老人姓名不能为空', trigger: 'blur' }
    ],
    levelId: [
      { required: true, message: '护理等级不能为空', trigger: 'change' }
    ],
    planId: [
      { required: true, message: '护理计划不能为空', trigger: 'change' }
    ]
  }
})

const { queryParams, form, rules } = toRefs(data)

function getList() {
  loading.value = true
  listServeOldPeople(queryParams.value).then(response => {
    listData.value = response.rows
    total.value = response.total
    loading.value = false
  })
}

function loadOptions() {
  listLevel({ pageSize: 100 }).then(response => {
    levelOptions.value = response.rows.map(item => ({
      label: item.name,
      value: item.id
    }))
  })
  listPlan({ pageSize: 100 }).then(response => {
    planOptions.value = response.rows.map(item => ({
      label: item.planName,
      value: item.id
    }))
  })
}

function reset() {
  form.value = {
    id: null,
    name: null,
    levelId: null,
    planId: null,
    remark: null
  }
  if (formRef.value) formRef.value.resetFields()
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    name: null,
    levelId: null,
    planId: null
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
  title.value = '新增服务配置'
}

function handleUpdate(row) {
  reset()
  loadOptions()
  const _id = row.id || ids.value[0]
  getServeOldPeople(_id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改服务配置'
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
    delServeOldPeople(_ids.join(',')).then(() => {
      ElMessage.success('删除成功')
      getList()
    }).catch(() => {
      ElMessage.error('删除失败')
    })
  })
}

function submitForm() {
  if (!formRef.value) return
  formRef.value.validate((valid) => {
    if (!valid) return
    if (form.value.id) {
      updateServeOldPeople(form.value).then(() => {
        ElMessage.success('修改成功')
        open.value = false
        getList()
      }).catch(() => {
        ElMessage.error('修改失败')
      })
    } else {
      addServeOldPeople(form.value).then(() => {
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
