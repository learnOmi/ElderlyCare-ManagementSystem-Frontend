<template>
  <div class="app-container">
    <el-form :model="queryParams" ref="queryRef" :inline="true" label-width="100px">
      <el-form-item label="合同编号" prop="contractNo">
        <el-input v-model="queryParams.contractNo" placeholder="请输入合同编号" clearable style="width: 240px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="老人姓名" prop="elderName">
        <el-input v-model="queryParams.elderName" placeholder="请输入老人姓名" clearable style="width: 180px" @keyup.enter="handleQuery" />
      </el-form-item>
      <el-form-item label="合同状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择合同状态" clearable style="width: 150px">
          <el-option
            v-for="item in contract_status"
            :key="item.value"
            :label="item.label"
            :value="item.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增合同</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button type="danger" plain icon="Delete" @click="handleDelete">删除</el-button>
      </el-col>
    </el-row>

    <el-table v-loading="loading" :data="listData" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="序号" width="60" align="center" prop="id" />
      <el-table-column label="合同编号" prop="contractNo" />
      <el-table-column label="合同名称" prop="contractName" />
      <el-table-column label="老人姓名" prop="elderName" />
      <el-table-column label="服务等级" prop="levelName" />
      <el-table-column label="合同金额" prop="amount" />
      <el-table-column label="开始日期" prop="startDate" width="140" />
      <el-table-column label="结束日期" prop="endDate" width="140" />
      <el-table-column label="合同状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getStatusType(scope.row.status)">
            {{ getStatusLabel(scope.row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" width="280" align="center">
          <template #default="scope">
            <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)">修改</el-button>
            <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
            <el-button link type="primary" icon="View" @click="handleView(scope.row)">详情</el-button>
            <el-button v-if="scope.row.status === '0'" link type="success" icon="Check" @click="handleSign(scope.row)">签署</el-button>
            <el-button v-if="scope.row.status === '1'" link type="warning" icon="Close" @click="handleTerminate(scope.row)">终止</el-button>
            <el-button v-if="scope.row.status === '1'" link type="success" @click="handleRenew(scope.row)">续签</el-button>
          </template>
        </el-table-column>
    </el-table>

    <pagination v-show="total > 0" :total="total" :page.sync="queryParams.pageNum" :limit.sync="queryParams.pageSize" @pagination="getList" />

    <el-dialog v-model="open" title="合同管理" width="600px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="合同编号" prop="contractNo">
          <el-input v-model="form.contractNo" placeholder="请输入合同编号" />
        </el-form-item>
        <el-form-item label="合同名称" prop="contractName">
          <el-input v-model="form.contractName" placeholder="请输入合同名称" />
        </el-form-item>
        <el-form-item label="老人姓名" prop="elderId">
          <el-select v-model="form.elderId" placeholder="请选择老人" style="width: 100%">
            <el-option v-for="item in oldPeopleOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="服务等级" prop="levelId">
          <el-select v-model="form.levelId" placeholder="请选择服务等级" style="width: 100%">
            <el-option v-for="item in levelOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="合同金额" prop="amount">
          <el-input v-model="form.amount" placeholder="请输入合同金额" />
        </el-form-item>
        <el-form-item label="开始日期" prop="startDate">
          <el-date-picker v-model="form.startDate" type="date" placeholder="请选择开始日期" style="width: 100%" />
        </el-form-item>
        <el-form-item label="结束日期" prop="endDate">
          <el-date-picker v-model="form.endDate" type="date" placeholder="请选择结束日期" style="width: 100%" />
        </el-form-item>
        <el-form-item label="合同内容" prop="content">
          <el-input v-model="form.content" type="textarea" :rows="3" placeholder="请输入合同内容" />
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

    <el-dialog v-model="detailOpen" title="合同详情" width="700px" append-to-body>
      <el-descriptions :model="detailData" border label-width="120px">
        <el-descriptions-item label="合同编号">{{ detailData.contractNo }}</el-descriptions-item>
        <el-descriptions-item label="合同名称">{{ detailData.contractName }}</el-descriptions-item>
        <el-descriptions-item label="老人姓名">{{ detailData.elderName }}</el-descriptions-item>
        <el-descriptions-item label="服务等级">{{ detailData.levelName }}</el-descriptions-item>
        <el-descriptions-item label="合同金额">{{ detailData.amount }}</el-descriptions-item>
        <el-descriptions-item label="开始日期">{{ detailData.startDate }}</el-descriptions-item>
        <el-descriptions-item label="结束日期">{{ detailData.endDate }}</el-descriptions-item>
        <el-descriptions-item label="合同状态">
          <el-tag :type="getStatusType(detailData.status)">
            {{ getStatusLabel(detailData.status) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="合同内容" :span="2">{{ detailData.content }}</el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ detailData.createTime }}</el-descriptions-item>
        <el-descriptions-item label="备注">{{ detailData.remark || '-' }}</el-descriptions-item>
      </el-descriptions>
      <template #footer>
        <el-button @click="detailOpen = false">关闭</el-button>
      </template>
    </el-dialog>

    <el-dialog v-model="renewOpen" title="合同续签" width="500px" append-to-body>
      <el-form ref="renewRef" :model="renewForm" :rules="renewRules" label-width="100px">
        <el-form-item label="续签开始日期" prop="startDate">
          <el-date-picker v-model="renewForm.startDate" type="date" placeholder="请选择续签开始日期" style="width: 100%" />
        </el-form-item>
        <el-form-item label="续签结束日期" prop="endDate">
          <el-date-picker v-model="renewForm.endDate" type="date" placeholder="请选择续签结束日期" style="width: 100%" />
        </el-form-item>
        <el-form-item label="续签金额" prop="amount">
          <el-input v-model="renewForm.amount" placeholder="请输入续签金额" />
        </el-form-item>
        <el-form-item label="备注" prop="remark">
          <el-input v-model="renewForm.remark" type="textarea" :rows="2" placeholder="请输入备注" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="renewOpen = false">取消</el-button>
        <el-button type="primary" @click="submitRenew">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Contract">
import { ref, reactive, toRefs, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { listContract, getContract, delContract, addContract, updateContract, renewContract } from '@/api/nursing/contract'
import { listElderPageQuery } from '@/api/nursing/elder'
import { listLevel } from '@/api/nursing/level'
import Pagination from '@/components/Pagination'
import { getDictLabel, getDictTagType, useNursingDict } from '@/utils/nursingDict'

// 使用字典获取合同状态
const { contract_status } = useNursingDict('contract_status')

const loading = ref(false)
const open = ref(false)
const detailOpen = ref(false)
const renewOpen = ref(false)
const title = ref('')
const ids = ref([])
const listData = ref([])
const total = ref(0)
const queryRef = ref(null)
const formRef = ref(null)
const renewRef = ref(null)
const oldPeopleOptions = ref([])
const levelOptions = ref([])
const currentContractId = ref(null)
const detailData = ref({})

const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    contractNo: null,
    elderName: null,
    status: null
  },
  form: {
    id: null,
    contractNo: null,
    contractName: null,
    elderId: null,
    levelId: null,
    amount: null,
    startDate: null,
    endDate: null,
    status: '0',
    content: null,
    remark: null
  },
  renewForm: {
    startDate: null,
    endDate: null,
    amount: null,
    remark: null
  },
  rules: {
    contractNo: [
      { required: true, message: '合同编号不能为空', trigger: 'blur' }
    ],
    contractName: [
      { required: true, message: '合同名称不能为空', trigger: 'blur' }
    ],
    elderId: [
      { required: true, message: '老人不能为空', trigger: 'change' }
    ],
    levelId: [
      { required: true, message: '服务等级不能为空', trigger: 'change' }
    ],
    startDate: [
      { required: true, message: '开始日期不能为空', trigger: 'change' }
    ],
    endDate: [
      { required: true, message: '结束日期不能为空', trigger: 'change' }
    ]
  },
  renewRules: {
    startDate: [
      { required: true, message: '续签开始日期不能为空', trigger: 'change' }
    ],
    endDate: [
      { required: true, message: '续签结束日期不能为空', trigger: 'change' }
    ]
  }
})

const { queryParams, form, renewForm, rules, renewRules } = toRefs(data)

function getStatusType(status) {
  return getDictTagType(contract_status.value, status)
}

function getStatusLabel(status) {
  return getDictLabel(contract_status.value, status)
}

function getList() {
  loading.value = true
  listContract(queryParams.value).then(response => {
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
  listLevel({ pageSize: 100 }).then(response => {
    levelOptions.value = response.rows.map(item => ({
      label: item.name,
      value: item.id
    }))
  })
}

function reset() {
  form.value = {
    id: null,
    contractNo: null,
    contractName: null,
    elderId: null,
    levelId: null,
    amount: null,
    startDate: null,
    endDate: null,
    status: '0',
    content: null,
    remark: null
  }
  if (formRef.value) formRef.value.resetFields()
}

function resetQuery() {
  queryParams.value = {
    pageNum: 1,
    pageSize: 10,
    contractNo: null,
    elderName: null,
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
  title.value = '新增合同'
}

function handleUpdate(row) {
  reset()
  loadOptions()
  const _id = row.id || ids.value[0]
  getContract(_id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改合同'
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
    delContract(_ids.join(',')).then(() => {
      ElMessage.success('删除成功')
      getList()
    }).catch(() => {
      ElMessage.error('删除失败')
    })
  })
}

function handleView(row) {
  detailOpen.value = true
  getContract(row.id).then(response => {
    detailData.value = response.data
  })
}

function handleSign(row) {
  ElMessageBox.confirm('确认签署合同 "' + row.contractName + '" 吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    updateContract({ ...row, status: '1' }).then(() => {
      ElMessage.success('合同签署成功')
      getList()
    }).catch(() => {
      ElMessage.error('签署失败')
    })
  })
}

function handleTerminate(row) {
  ElMessageBox.confirm('确认终止合同 "' + row.contractName + '" 吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'error'
  }).then(() => {
    updateContract({ ...row, status: '3' }).then(() => {
      ElMessage.success('合同已终止')
      getList()
    }).catch(() => {
      ElMessage.error('终止失败')
    })
  })
}

function handleRenew(row) {
  currentContractId.value = row.id
  renewForm.value = {
    startDate: row.endDate,
    endDate: null,
    amount: row.amount,
    remark: null
  }
  renewOpen.value = true
}

function submitForm() {
  if (!formRef.value) return
  formRef.value.validate((valid) => {
    if (!valid) return
    const submitData = { ...form.value }
    submitData.totalAmount = form.value.amount
    delete submitData.contractName
    delete submitData.levelName
    delete submitData.content
    delete submitData.amount
    
    if (form.value.id) {
      updateContract(submitData).then(() => {
        ElMessage.success('修改成功')
        open.value = false
        getList()
      }).catch(() => {
        ElMessage.error('修改失败')
      })
    } else {
      addContract(submitData).then(() => {
        ElMessage.success('新增成功')
        open.value = false
        getList()
      }).catch(() => {
        ElMessage.error('新增失败')
      })
    }
  })
}

function submitRenew() {
  if (!renewRef.value) return
  renewRef.value.validate((valid) => {
    if (!valid) return
    const renewData = { ...renewForm.value }
    renewData.totalAmount = renewForm.value.amount
    delete renewData.amount
    renewContract(currentContractId.value, renewData).then(() => {
      ElMessage.success('续签成功')
      renewOpen.value = false
      getList()
    }).catch(() => {
      ElMessage.error('续签失败')
    })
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