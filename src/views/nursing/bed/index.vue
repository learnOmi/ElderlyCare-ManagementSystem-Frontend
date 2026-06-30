<template>
  <div class="app-container">
    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="100px">
      <el-form-item label="床位号" prop="bedNumber">
        <el-input
          v-model="queryParams.bedNumber"
          placeholder="请输入床位号"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="所属房间" prop="roomId">
        <el-select v-model="queryParams.roomId" placeholder="请选择房间" clearable filterable>
          <el-option
            v-for="item in roomList"
            :key="item.id"
            :label="item.code"
            :value="item.id"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="状态" prop="bedStatus">
        <el-select v-model="queryParams.bedStatus" placeholder="请选择状态" clearable>
          <el-option label="空闲" :value="0" />
          <el-option label="已入住" :value="1" />
          <el-option label="维修中" :value="2" />
        </el-select>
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
          v-hasPermi="['nursing:bed:add']"
        >新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="success"
          plain
          icon="Edit"
          :disabled="single"
          @click="handleUpdate"
          v-hasPermi="['nursing:bed:edit']"
        >修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="danger"
          plain
          icon="Delete"
          :disabled="multiple"
          @click="handleDelete"
          v-hasPermi="['nursing:bed:remove']"
        >删除</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <!-- 数据表格 -->
    <el-table v-loading="loading" :data="bedList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="床位号" align="center" prop="bedNumber" />
      <el-table-column label="所属房间" align="center" prop="roomId" width="150">
        <template #default="scope">
          {{ getRoomInfo(scope.row.roomId) }}
        </template>
      </el-table-column>
      <el-table-column label="状态" align="center" prop="bedStatus" width="100">
        <template #default="scope">
          <el-tag
            :type="scope.row.bedStatus === 0 ? 'success' : scope.row.bedStatus === 1 ? 'danger' : 'warning'"
            size="small"
          >
            {{ scope.row.bedStatus === 0 ? '空闲' : scope.row.bedStatus === 1 ? '已入住' : '维修中' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="入住老人" align="center" prop="elderName" show-overflow-tooltip width="120" />
      <el-table-column label="绑定设备" align="center" prop="deviceName" show-overflow-tooltip width="150">
        <template #default="scope">
          <span>{{ scope.row.deviceName || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="排序" align="center" prop="sort" width="80" />
      <el-table-column label="创建时间" align="center" prop="createTime" width="180">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime, '{y}-{m}-{d}') }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width" width="250">
        <template #default="scope">
          <el-button
            link
            type="primary"
            icon="Edit"
            @click="handleUpdate(scope.row)"
            :disabled="scope.row.bedStatus !== 0"
            v-hasPermi="['nursing:bed:edit']"
          >修改</el-button>
          <el-button
            link
            type="primary"
            icon="Delete"
            @click="handleDelete(scope.row)"
            :disabled="scope.row.bedStatus !== 0"
            v-hasPermi="['nursing:bed:remove']"
          >删除</el-button>
          <el-button
            link
            type="success"
            icon="Link"
            @click="handleBindDevice(scope.row)"
            v-hasPermi="['nursing:bed:edit']"
          >{{ scope.row.deviceName ? '更换设备' : '绑定设备' }}</el-button>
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

    <!-- 添加或修改床位对话框 -->
    <el-dialog :title="title" v-model="open" width="600px" append-to-body>
      <el-form ref="bedRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="床位号" prop="bedNumber">
          <el-input v-model="form.bedNumber" placeholder="请输入床位号" maxlength="10" />
        </el-form-item>
        <el-form-item label="所属房间" prop="roomId">
          <el-select v-model="form.roomId" placeholder="请选择房间" style="width: 100%" filterable>
            <el-option
              v-for="item in roomList"
              :key="item.id"
              :label="item.code + ' - ' + getRoomTypeName(item.roomTypeId)"
              :value="item.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="排序" prop="sort">
          <el-input-number v-model="form.sort" :min="1" :max="99999999" style="width: 100%" />
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">确 定</el-button>
          <el-button @click="cancel">取 消</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 绑定设备对话框 -->
    <el-dialog :title="bindTitle" v-model="bindOpen" width="500px" append-to-body>
      <el-form ref="bindRef" :model="bindForm" label-width="100px">
        <el-form-item label="床位号" disabled>
          <el-input :value="bindForm.bedNumber" disabled />
        </el-form-item>
        <el-form-item label="选择设备" prop="deviceId">
          <el-select v-model="bindForm.deviceId" placeholder="请选择设备" style="width: 100%" filterable>
            <el-option
              v-for="item in deviceOptions"
              :key="item.id"
              :label="item.deviceName + ' (' + item.deviceNo + ')'"
              :value="item.id"
            />
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="cancelBind">取 消</el-button>
          <el-button type="primary" @click="submitBind">确 定</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="Bed">
import { ref, reactive, toRefs, getCurrentInstance, computed, onMounted } from 'vue'
import {
  listBed,
  getBed,
  addBed,
  updateBed,
  delBed
} from '@/api/nursing/bed'
import { listRoom } from '@/api/nursing/room'
import { listRoomType } from '@/api/nursing/roomType'
import { listDevice, bindDeviceBed } from '@/api/nursing/device'

const { proxy } = getCurrentInstance()

// ---------- 数据 ----------
const bedList = ref([])
const roomList = ref([])
const roomTypeList = ref([])
const deviceOptions = ref([])
const open = ref(false)
const bindOpen = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref('')
const bindTitle = ref('')

const data = reactive({
  form: {},
  bindForm: {
    bedId: null,
    bedNumber: null,
    deviceId: null
  },
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    bedNumber: null,
    roomId: null,
    bedStatus: null
  },
  rules: {
    bedNumber: [
      { required: true, message: '床位号为空，请输入床位号', trigger: 'blur' }
    ],
    roomId: [
      { required: true, message: '请选择所属房间', trigger: 'change' }
    ]
  }
})

const { queryParams, form, rules, bindForm } = toRefs(data)

// ---------- 辅助方法 ----------
const getRoomInfo = (roomId) => {
  const room = roomList.value.find(r => r.id === roomId)
  if (!room) return '未知'
  const typeName = getRoomTypeName(room.roomTypeId)
  return `${room.code} (${typeName})`
}

const getRoomTypeName = (typeId) => {
  const item = roomTypeList.value.find(r => r.id === typeId)
  return item ? item.roomTypeName : '未知'
}

// ---------- 查询 ----------
function getList() {
  loading.value = true
  listBed(queryParams.value).then(response => {
    bedList.value = response.rows || response.data || []
    total.value = response.total
    loading.value = false
  }).catch(() => {
    loading.value = false
  })
}

function getAllRooms() {
  listRoom().then(response => {
    roomList.value = response.rows || response.data || []
  })
}

function getAllRoomTypes() {
  listRoomType().then(response => {
    roomTypeList.value = response.rows || response.data || []
  })
}

function getAllDevices() {
  listDevice({ pageSize: 500 }).then(response => {
    deviceOptions.value = response.rows || response.data || []
  })
}

// ---------- 表单操作 ----------
function cancel() {
  open.value = false
  reset()
}

function reset() {
  form.value = {
    id: null,
    bedNumber: null,
    roomId: null,
    sort: 1
  }
  proxy.resetForm('bedRef')
}

function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function resetQuery() {
  proxy.resetForm('queryRef')
  handleQuery()
}

function handleSelectionChange(selection) {
  ids.value = selection.map(item => item.id)
  single.value = selection.length !== 1
  multiple.value = !selection.length
}

/** 新增 */
function handleAdd() {
  reset()
  open.value = true
  title.value = '新增床位'
}

/** 修改 */
function handleUpdate(row) {
  if (row.bedStatus !== 0) {
    proxy.$modal.msgWarning('已入住或维修中的床位不可编辑')
    return
  }
  reset()
  const id = row.id || ids.value
  getBed(id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改床位'
  })
}

/** 提交 */
function submitForm() {
  proxy.$refs['bedRef'].validate(valid => {
    if (valid) {
      if (form.value.id != null) {
        updateBed(form.value).then(() => {
          proxy.$modal.msgSuccess('修改成功')
          open.value = false
          getList()
        })
      } else {
        addBed(form.value).then(() => {
          proxy.$modal.msgSuccess('新增成功')
          open.value = false
          getList()
        })
      }
    }
  })
}

/** 删除 */
function handleDelete(row) {
  if (row.bedStatus !== 0) {
    proxy.$modal.msgWarning('已入住或维修中的床位不可删除')
    return
  }
  const _ids = row.id || ids.value
  proxy.$modal.confirm('是否确认删除床位 "' + row.bedNumber + '" 的数据项？').then(function() {
    return delBed(_ids)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('删除成功')
  }).catch(() => {})
}

/** 绑定设备 */
function handleBindDevice(row) {
  getAllDevices()
  bindForm.value = {
    bedId: row.id,
    bedNumber: row.bedNumber,
    deviceId: row.deviceId || null
  }
  bindTitle.value = row.deviceName ? '更换设备' : '绑定设备'
  bindOpen.value = true
}

/** 取消绑定 */
function cancelBind() {
  bindOpen.value = false
  bindForm.value = {
    bedId: null,
    bedNumber: null,
    deviceId: null
  }
}

/** 提交绑定 */
function submitBind() {
  if (!bindForm.value.deviceId) {
    proxy.$modal.msgWarning('请选择要绑定的设备')
    return
  }
  bindDeviceBed({
    deviceId: bindForm.value.deviceId,
    bedId: bindForm.value.bedId
  }).then(() => {
    proxy.$modal.msgSuccess('绑定成功')
    bindOpen.value = false
    getList()
  }).catch(() => {
    proxy.$modal.msgError('绑定失败')
  })
}

// ---------- 初始化 ----------
onMounted(() => {
  getAllRooms()
  getAllRoomTypes()
  getList()
})
</script>

<style lang="scss" scoped>
</style>
