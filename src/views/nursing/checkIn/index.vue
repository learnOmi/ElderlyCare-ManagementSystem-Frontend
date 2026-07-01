<template>
  <div class="app-container">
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
      <el-form-item label="身份证号" prop="elderIdCard">
        <el-input
          v-model="queryParams.elderIdCard"
          placeholder="请输入身份证号"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="入住状态" prop="status">
        <el-select v-model="queryParams.status" placeholder="请选择状态" clearable>
          <el-option label="待审核" :value="0" />
          <el-option label="已审核" :value="1" />
          <el-option label="已入住" :value="2" />
          <el-option label="已退住" :value="3" />
          <el-option label="已拒绝" :value="4" />
        </el-select>
      </el-form-item>
      <el-form-item label="入住时间" prop="checkInDate">
        <el-date-picker
          clearable
          v-model="dateRange"
          type="daterange"
          value-format="YYYY-MM-DD"
          range-separator="至"
          start-placeholder="开始日期"
          end-placeholder="结束日期"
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
        >发起入住申请</el-button>
      </el-col>
      <right-toolbar :showSearch.sync="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <!-- 数据表格 -->
    <el-table v-loading="loading" :data="checkInList">
      <el-table-column label="编号" align="center" prop="id" width="80" />
      <el-table-column label="老人姓名" align="center" prop="elderName" />
      <el-table-column label="性别" align="center" prop="elderGender" width="80">
        <template #default="scope">
          <el-tag :type="scope.row.elderGender === 0 ? 'primary' : 'danger'">
            {{ scope.row.elderGender === 0 ? '男' : '女' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="年龄" align="center" prop="elderAge" width="80" />
      <el-table-column label="身份证号" align="center" prop="elderIdCard">
        <template #default="scope">
          <span>{{ maskIdCard(scope.row.elderIdCard) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="联系电话" align="center" prop="elderPhone">
        <template #default="scope">
          <span>{{ maskPhone(scope.row.elderPhone) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="护理等级" align="center" prop="levelName" />
      <el-table-column label="床位号" align="center" prop="bedName" />
      <el-table-column label="评估建议" align="center" prop="assessmentSuggestion" width="100">
        <template #default="scope">
          <el-tag v-if="scope.row.assessmentSuggestion !== undefined" :type="scope.row.assessmentSuggestion === 0 ? 'success' : 'danger'" size="small">
            {{ scope.row.assessmentSuggestion === 0 ? '建议入住' : '不建议' }}
          </el-tag>
          <span v-else>-</span>
        </template>
      </el-table-column>
      <el-table-column label="入住时间" align="center" prop="checkInDate" width="120">
        <template #default="scope">
          <span>{{ parseTime(scope.row.checkInDate, '{y}-{m}-{d}') }}</span>
        </template>
      </el-table-column>
      <el-table-column label="入住状态" align="center" prop="status" width="100">
        <template #default="scope">
          <el-tag :type="getStatusTagType(scope.row.status)">
            {{ getStatusLabel(scope.row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width" width="200">
        <template #default="scope">
          <el-button link type="primary" icon="View" @click="handleView(scope.row)">详情</el-button>
          <el-button link type="primary" icon="Edit" @click="handleEdit(scope.row)" v-if="scope.row.status === 0">编辑</el-button>
          <el-button link type="warning" icon="Close" @click="handleCheckOut(scope.row)" v-if="scope.row.status === 0">退住</el-button>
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
  </div>
</template>

<script setup name="CheckIn">
import { ref, reactive, toRefs, getCurrentInstance } from 'vue'
import { useRouter } from 'vue-router'
import { listCheckIn, updateCheckIn } from '@/api/nursing/checkIn'
import { updateBed } from '@/api/nursing/bed'
import { maskIdCard, maskPhone } from '@/utils/validate'
import { getDictLabel, getDictTagType, useNursingDict } from '@/utils/nursingDict'

const { proxy } = getCurrentInstance()
const router = useRouter()

const { check_in_status } = useNursingDict('check_in_status')

function getStatusLabel(status) {
  return getDictLabel(check_in_status.value, status)
}

function getStatusTagType(status) {
  return getDictTagType(check_in_status.value, status)
}

// ---------- 状态定义 ----------
const checkInList = ref([])
const loading = ref(true)
const showSearch = ref(true)
const total = ref(0)
const dateRange = ref([])

// ---------- 数据对象 ----------
const data = reactive({
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    elderName: null,
    elderIdCard: null,
    status: null
  }
})

const { queryParams } = toRefs(data)

// ---------- 方法定义 ----------

/** 获取入住列表 */
function getList() {
  loading.value = true
  // 组装日期范围参数
  const params = { ...queryParams.value }
  if (dateRange.value && dateRange.value.length === 2) {
    params.params = {
      beginTime: dateRange.value[0],
      endTime: dateRange.value[1]
    }
  }

  listCheckIn(params).then(response => {
    checkInList.value = response.rows
    total.value = response.total
    loading.value = false
  }).catch(() => {
    loading.value = false
  })
}

/** 搜索按钮 */
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

/** 重置按钮 */
function resetQuery() {
  dateRange.value = []
  proxy.resetForm('queryRef')
  handleQuery()
}

/** 新增入住申请 */
function handleAdd() {
  router.push({ path: '/nursing/checkIn/details', query: { type: 'add' } })
}

/** 查看详情 */
function handleView(row) {
  router.push({ path: '/nursing/checkIn/details', query: { type: 'read', id: row.id } })
}

/** 编辑 */
function handleEdit(row) {
  router.push({ path: '/nursing/checkIn/details', query: { type: 'edit', id: row.id } })
}

/** 退住 */
function handleCheckOut(row) {
  proxy.$modal.confirm('确认办理老人【' + row.elderName + '】的退住手续吗？').then(function() {
    return Promise.all([
      updateCheckIn({ id: row.id, status: 1 }),
      row.bedId ? updateBed({ id: row.bedId, bedStatus: 0 }) : Promise.resolve()
    ])
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('退住成功，床位已恢复空闲')
  }).catch(() => {})
}

// ---------- 初始化 ----------
getList()
</script>
