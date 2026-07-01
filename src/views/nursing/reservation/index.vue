<template>
  <div class="app-container">
    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="120px">
      <el-form-item label="预约人姓名" prop="name">
        <el-input
          v-model="queryParams.name"
          placeholder="请输入预约人姓名"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="预约人手机" prop="phone">
        <el-input
          v-model="queryParams.phone"
          placeholder="请输入预约人手机号"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="预约类型" prop="type">
        <el-select v-model="queryParams.type" placeholder="请选择预约类型" clearable>
          <el-option label="参观预约" :value="0" />
          <el-option label="探访预约" :value="1" />
        </el-select>
      </el-form-item>
      <el-form-item label="预约状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择预约状态" clearable>
          <el-option label="待报道" :value="0" />
          <el-option label="已完成" :value="1" />
          <el-option label="已取消" :value="2" />
          <el-option label="已过期" :value="3" />
        </el-select>
      </el-form-item>
      <el-form-item label="预约时间" prop="time">
        <el-date-picker
          clearable
          v-model="queryParams.time"
          type="date"
          value-format="YYYY-MM-DD"
          placeholder="请选择预约时间"
        />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <!-- 操作按钮 -->
    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button
          type="primary"
          plain
          icon="Plus"
          @click="handleAdd"
        >新增预约</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="success"
          plain
          icon="Edit"
          :disabled="single"
          @click="handleUpdateStatus(1)"
        >标记完成</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="danger"
          plain
          icon="Delete"
          :disabled="multiple"
          @click="handleCancel"
        >批量取消</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <!-- 数据表格 -->
    <el-table v-loading="loading" :data="reservationList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="编号" align="center" prop="id" width="80" />
      <el-table-column label="预约人姓名" align="center" prop="name" />
      <el-table-column label="预约人手机" align="center" prop="phone" width="120">
        <template #default="scope">
          <span>{{ maskPhone(scope.row.phone) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="预约类型" align="center" prop="type" width="100">
        <template #default="scope">
          <el-tag :type="scope.row.type === 0 ? 'primary' : 'success'">
            {{ scope.row.type === 0 ? '参观预约' : '探访预约' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="探访人" align="center" prop="visitor" v-if="isVisitorType" />
      <el-table-column label="预约时间" align="center" prop="time" width="180">
        <template #default="scope">
          <span>{{ parseTime(scope.row.time, '{y}-{m}-{d} {h}:{i}') }}</span>
        </template>
      </el-table-column>
      <el-table-column label="预约状态" align="center" prop="status" width="100">
        <template #default="scope">
          <el-tag :type="getStatusTagType(scope.row.status)">
            {{ getStatusText(scope.row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="创建时间" align="center" prop="createTime" width="180">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime, '{y}-{m}-{d} {h}:{i}') }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width" width="200">
        <template #default="scope">
          <el-button
            link
            type="primary"
            icon="Edit"
            @click="handleUpdate(scope.row)"
          >修改</el-button>
          <el-button
            link
            type="success"
            icon="Check"
            @click="handleMarkDone(scope.row)"
            v-if="scope.row.status === 0"
          >完成</el-button>
          <el-button
            link
            type="warning"
            icon="Close"
            @click="handleCancelOne(scope.row)"
            v-if="scope.row.status === 0"
          >取消</el-button>
          <el-button
            link
            type="danger"
            icon="Delete"
            @click="handleDelete(scope.row)"
          >删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 分页 -->
    <pagination
      v-show="total>0"
      :total="total"
      v-model:page="queryParams.pageNum"
      v-model:limit="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 添加或修改预约信息对话框 -->
    <el-dialog :title="title" v-model="open" width="600px" append-to-body>
      <el-form ref="reservationRef" :model="form" :rules="rules" label-width="140px">
        <el-row>
          <el-col :span="12">
            <el-form-item label="预约类型" prop="type">
              <el-radio-group v-model="form.type">
                <el-radio :value="0">参观预约</el-radio>
                <el-radio :value="1">探访预约</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="预约人姓名" prop="name">
              <el-input v-model="form.name" placeholder="请输入预约人姓名" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="预约人手机" prop="phone">
              <el-input v-model="form.phone" placeholder="请输入预约人手机号" maxlength="11" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="预约时间" prop="time">
              <el-date-picker
                v-model="form.time"
                type="datetime"
                value-format="YYYY-MM-DD HH:mm:ss"
                placeholder="请选择预约时间"
                style="width: 100%"
              />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="探访人" prop="visitor" v-if="form.type === 1">
              <el-input v-model="form.visitor" placeholder="请输入探访人姓名" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="24">
            <el-form-item label="备注" prop="remark">
              <el-input v-model="form.remark" type="textarea" :rows="3" placeholder="请输入备注信息" />
            </el-form-item>
          </el-col>
        </el-row>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">确 定</el-button>
          <el-button @click="cancel">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Reservation">
import { ref, reactive, toRefs, computed, getCurrentInstance, onMounted, onUnmounted } from 'vue'
import {
  listReservation,
  getReservation,
  delReservation,
  addReservation,
  updateReservation
} from '@/api/nursing/reservation'
import { maskPhone } from '@/utils/validate'
import { getDictLabel, getDictTagType, useNursingDict } from '@/utils/nursingDict'

const { proxy } = getCurrentInstance()

// 使用字典获取预约状态和类型
const { reservation_status, reservation_type } = useNursingDict('reservation_status', 'reservation_type')

// ---------- 状态定义 ----------
const reservationList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref('')
let expireTimer = null

// ---------- 数据对象 ----------
const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    name: null,
    phone: null,
    type: null,
    status: null,
    time: null
  },
  // 表单校验规则
  rules: {
    name: [{ required: true, message: '预约人姓名不能为空', trigger: 'blur' }],
    phone: [
      { required: true, message: '预约人手机号不能为空', trigger: 'blur' },
      { pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号', trigger: 'blur' }
    ],
    type: [{ required: true, message: '预约类型不能为空', trigger: 'change' }],
    time: [{ required: true, message: '预约时间不能为空', trigger: 'change' }]
  }
})

const { queryParams, form, rules } = toRefs(data)

// ---------- 计算属性 ----------
// 是否显示探访人列（当列表中有探访预约时显示）
const isVisitorType = computed(() => {
  return reservationList.value.some(item => item.type === 1)
})

// ---------- 方法定义 ----------

/** 获取预约列表 */
function getList() {
  loading.value = true
  listReservation(queryParams.value).then(response => {
    reservationList.value = response.rows
    total.value = response.total
    loading.value = false
  }).catch(() => {
    loading.value = false
  })
}

/** 状态文字映射 */
function getStatusText(status) {
  return getDictLabel(reservation_status.value, status)
}

/** 状态标签颜色映射 */
function getStatusTagType(status) {
  return getDictTagType(reservation_status.value, status)
}

/** 多选框选中数据 */
function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length !== 1
  multiple.value = !selection.length
}

/** 搜索按钮 */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** 重置按钮 */
function resetQuery() {
  proxy.resetForm('queryRef')
  handleQuery()
}

/** 新增按钮 */
function handleAdd() {
  resetForm()
  open.value = true
  title.value = '新增预约'
}

/** 修改按钮 */
function handleUpdate(row) {
  resetForm()
  const id = row.id || ids.value
  getReservation(id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改预约'
  })
}

/** 提交按钮 */
function submitForm() {
  proxy.$refs['reservationRef'].validate(valid => {
    if (valid) {
      const submitData = { ...form.value }
      submitData.reservationType = form.value.type
      if (form.value.time) {
        const [date, time] = form.value.time.split(' ')
        submitData.reservationDate = date
        submitData.reservationTime = time || '00:00:00'
      }
      delete submitData.type
      delete submitData.time
      
      if (form.value.id != null) {
        updateReservation(submitData).then(response => {
          proxy.$modal.msgSuccess('修改成功')
          open.value = false
          getList()
        })
      } else {
        addReservation(submitData).then(response => {
          proxy.$modal.msgSuccess('新增成功')
          open.value = false
          getList()
        })
      }
    }
  })
}

/** 删除按钮 */
function handleDelete(row) {
  const reservationIds = row.id || ids.value
  proxy.$modal.confirm('是否确认删除预约编号为"' + reservationIds + '"的数据项？').then(function() {
    return delReservation(reservationIds)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('删除成功')
  }).catch(() => {})
}

/** 标记单个完成 */
function handleMarkDone(row) {
  proxy.$modal.confirm('确认标记该预约为已完成吗？').then(function() {
    return updateReservation({ id: row.id, status: 1 })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('操作成功')
  }).catch(() => {})
}

/** 取消单个预约 */
function handleCancelOne(row) {
  proxy.$modal.confirm('确认取消该预约吗？').then(function() {
    return updateReservation({ id: row.id, status: 2 })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('取消成功')
  }).catch(() => {})
}

/** 批量标记状态 */
function handleUpdateStatus(status) {
  proxy.$modal.confirm('是否确认选中的预约数据？').then(function() {
    return updateReservation({ ids: ids.value, status })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('操作成功')
  }).catch(() => {})
}

/** 批量取消 */
function handleCancel() {
  proxy.$modal.confirm('是否确认取消选中的预约数据？').then(function() {
    return updateReservation({ ids: ids.value, status: 2 })
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('取消成功')
  }).catch(() => {})
}

/** 重置表单 */
function resetForm() {
  form.value = {
    id: null,
    name: null,
    phone: null,
    type: 0,
    time: null,
    visitor: null,
    remark: null,
    status: 0
  }
  proxy.resetForm('reservationRef')
}

/** 取消按钮 */
function cancel() {
  open.value = false
  resetForm()
}

/** 检查并更新过期预约 */
function checkExpiredReservations() {
  const now = new Date().getTime()
  const expiredIds = []
  reservationList.value.forEach(item => {
    if (item.status === 0 && item.time) {
      const reserveTime = new Date(item.time).getTime()
      if (now > reserveTime + 30 * 60 * 1000) {
        expiredIds.push(item.id)
      }
    }
  })
  if (expiredIds.length > 0) {
    updateReservation({ ids: expiredIds, status: 3 }).then(() => {
      getList()
      proxy.$modal.msgSuccess(`自动标记 ${expiredIds.length} 条预约为已过期`)
    }).catch(() => {})
  }
}

/** 启动定时检查 */
function startExpireTimer() {
  expireTimer = setInterval(() => {
    checkExpiredReservations()
  }, 60 * 1000)
}

/** 停止定时检查 */
function stopExpireTimer() {
  if (expireTimer) {
    clearInterval(expireTimer)
    expireTimer = null
  }
}

// ---------- 初始化 ----------
onMounted(() => {
  getList()
  startExpireTimer()
})

onUnmounted(() => {
  stopExpireTimer()
})
</script>
