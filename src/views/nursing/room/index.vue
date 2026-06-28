<template>
  <div class="app-container">
    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="100px">
      <el-form-item label="房间号" prop="code">
        <el-input
          v-model="queryParams.code"
          placeholder="请输入房间号"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="所属楼层" prop="floorId">
        <el-select v-model="queryParams.floorId" placeholder="请选择楼层" clearable filterable>
          <el-option
            v-for="item in floorList"
            :key="item.id"
            :label="item.name"
            :value="item.id"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="房型" prop="roomTypeId">
        <el-select v-model="queryParams.roomTypeId" placeholder="请选择房型" clearable filterable>
          <el-option
            v-for="item in roomTypeList"
            :key="item.id"
            :label="item.roomTypeName"
            :value="item.id"
          />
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
          v-hasPermi="['nursing:room:add']"
        >新增</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="success"
          plain
          icon="Edit"
          :disabled="single"
          @click="handleUpdate"
          v-hasPermi="['nursing:room:edit']"
        >修改</el-button>
      </el-col>
      <el-col :span="1.5">
        <el-button
          type="danger"
          plain
          icon="Delete"
          :disabled="multiple"
          @click="handleDelete"
          v-hasPermi="['nursing:room:remove']"
        >删除</el-button>
      </el-col>
      <right-toolbar v-model:showSearch="showSearch" @queryTable="getList"></right-toolbar>
    </el-row>

    <!-- 数据表格 -->
    <el-table v-loading="loading" :data="roomList" @selection-change="handleSelectionChange">
      <el-table-column type="selection" width="55" align="center" />
      <el-table-column label="房间号" align="center" prop="code" />
      <el-table-column label="所属楼层" align="center" prop="floorId" width="120">
        <template #default="scope">
          {{ getFloorName(scope.row.floorId) }}
        </template>
      </el-table-column>
      <el-table-column label="房型" align="center" prop="roomTypeId" width="120">
        <template #default="scope">
          {{ getRoomTypeName(scope.row.roomTypeId) }}
        </template>
      </el-table-column>
      <el-table-column label="床位数量" align="center" prop="bedCount" width="100" />
      <el-table-column label="排序" align="center" prop="sort" width="80" />
      <el-table-column label="创建时间" align="center" prop="createTime" width="180">
        <template #default="scope">
          <span>{{ parseTime(scope.row.createTime, '{y}-{m}-{d}') }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" class-name="small-padding fixed-width" width="200">
        <template #default="scope">
          <el-button
            link
            type="primary"
            icon="Edit"
            @click="handleUpdate(scope.row)"
            v-hasPermi="['nursing:room:edit']"
          >修改</el-button>
          <el-button
            link
            type="primary"
            icon="Delete"
            @click="handleDelete(scope.row)"
            v-hasPermi="['nursing:room:remove']"
          >删除</el-button>
          <el-button
            link
            type="primary"
            icon="View"
            @click="handleViewBeds(scope.row)"
            v-hasPermi="['nursing:room:list']"
          >床位</el-button>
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

    <!-- 添加或修改房间对话框 -->
    <el-dialog :title="title" v-model="open" width="600px" append-to-body>
      <el-form ref="roomRef" :model="form" :rules="rules" label-width="100px">
        <el-form-item label="房间号" prop="code">
          <el-input v-model="form.code" placeholder="请输入房间号" maxlength="10" />
        </el-form-item>
        <el-row>
          <el-col :span="12">
            <el-form-item label="所属楼层" prop="floorId">
              <el-select v-model="form.floorId" placeholder="请选择楼层" style="width: 100%" filterable>
                <el-option
                  v-for="item in floorList"
                  :key="item.id"
                  :label="item.name"
                  :value="item.id"
                />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="房型" prop="roomTypeId">
              <el-select v-model="form.roomTypeId" placeholder="请选择房型" style="width: 100%" filterable>
                <el-option
                  v-for="item in roomTypeList"
                  :key="item.id"
                  :label="item.roomTypeName"
                  :value="item.id"
                />
              </el-select>
            </el-form-item>
          </el-col>
        </el-row>
        <el-row>
          <el-col :span="12">
            <el-form-item label="床位数量" prop="bedCount">
              <el-input-number v-model="form.bedCount" :min="1" :max="20" style="width: 100%" />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="排序" prop="sort">
              <el-input-number v-model="form.sort" :min="1" :max="99999999" style="width: 100%" />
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

    <!-- 房间床位列表弹窗 -->
    <el-dialog title="房间床位" v-model="bedDialogVisible" width="700px" append-to-body>
      <div v-if="currentRoom" class="bed-dialog-header">
        <span>{{ currentRoom.code }} - {{ getRoomTypeName(currentRoom.roomTypeId) }}</span>
      </div>
      <el-table :data="currentRoomBeds" border>
        <el-table-column label="床位号" align="center" prop="bedNumber" />
        <el-table-column label="状态" align="center" prop="bedStatus" width="120">
          <template #default="scope">
            <el-tag
              :type="scope.row.bedStatus === 0 ? 'success' : scope.row.bedStatus === 1 ? 'danger' : 'warning'"
              size="small"
            >
              {{ scope.row.bedStatus === 0 ? '空闲' : scope.row.bedStatus === 1 ? '已入住' : '维修中' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="入住老人" align="center" prop="elderName" show-overflow-tooltip />
      </el-table>
      <div v-if="!currentRoomBeds.length" class="empty-beds">暂无床位</div>
    </el-dialog>
  </div>
</template>

<script setup name="Room">
import { ref, reactive, toRefs, getCurrentInstance, computed, onMounted } from 'vue'
import {
  listRoom,
  getRoom,
  addRoom,
  updateRoom,
  delRoom
} from '@/api/nursing/room'
import { listFloor } from '@/api/nursing/floor'
import { listRoomType } from '@/api/nursing/roomType'

const { proxy } = getCurrentInstance()

// ---------- 数据 ----------
const roomList = ref([])
const floorList = ref([])
const roomTypeList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const ids = ref([])
const single = ref(true)
const multiple = ref(true)
const total = ref(0)
const title = ref('')

// 床位弹窗
const bedDialogVisible = ref(false)
const currentRoom = ref(null)
const currentRoomBeds = ref([])

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    code: null,
    floorId: null,
    roomTypeId: null
  },
  rules: {
    code: [
      { required: true, message: '房间号为空，请输入房间号', trigger: 'blur' }
    ],
    floorId: [
      { required: true, message: '请选择所属楼层', trigger: 'change' }
    ],
    roomTypeId: [
      { required: true, message: '请选择房型', trigger: 'change' }
    ],
    bedCount: [
      { required: true, message: '请输入床位数量', trigger: 'blur' }
    ]
  }
})

const { queryParams, form, rules } = toRefs(data)

// ---------- 辅助方法 ----------
const getFloorName = (id) => {
  const item = floorList.value.find(f => f.id === id)
  return item ? item.name : '未知'
}

const getRoomTypeName = (id) => {
  const item = roomTypeList.value.find(r => r.id === id)
  return item ? item.roomTypeName : '未知'
}

// ---------- 查询 ----------
function getList() {
  loading.value = true
  listRoom(queryParams.value).then(response => {
    roomList.value = response.rows || response.data || []
    total.value = response.total
    loading.value = false
  }).catch(() => {
    loading.value = false
  })
}

function getAllFloors() {
  listFloor().then(response => {
    floorList.value = response.rows || response.data || []
  })
}

function getAllRoomTypes() {
  listRoomType().then(response => {
    roomTypeList.value = response.rows || response.data || []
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
    code: null,
    floorId: null,
    roomTypeId: null,
    bedCount: 1,
    sort: 1
  }
  proxy.resetForm('roomRef')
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
  title.value = '新增房间'
}

/** 修改 */
function handleUpdate(row) {
  reset()
  const id = row.id || ids.value
  getRoom(id).then(response => {
    form.value = response.data
    open.value = true
    title.value = '修改房间'
  })
}

/** 提交 */
function submitForm() {
  proxy.$refs['roomRef'].validate(valid => {
    if (valid) {
      if (form.value.id != null) {
        updateRoom(form.value).then(() => {
          proxy.$modal.msgSuccess('修改成功')
          open.value = false
          getList()
        })
      } else {
        addRoom(form.value).then(() => {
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
  const _ids = row.id || ids.value
  // 检查是否有床位关联
  const hasBeds = roomList.value.find(r => r.id === _ids && r.bedList && r.bedList.length > 0)
  if (hasBeds) {
    proxy.$modal.msgWarning('房间内有床位，无法删除')
    return
  }
  proxy.$modal.confirm('是否确认删除房间 "' + row.code + '" 的数据项？').then(function() {
    return delRoom(_ids)
  }).then(() => {
    getList()
    proxy.$modal.msgSuccess('删除成功')
  }).catch(() => {})
}

/** 查看房间床位 */
function handleViewBeds(row) {
  currentRoom.value = row
  currentRoomBeds.value = row.bedList || []
  bedDialogVisible.value = true
}

// ---------- 初始化 ----------
onMounted(() => {
  getAllFloors()
  getAllRoomTypes()
  getList()
})
</script>

<style lang="scss" scoped>
.bed-dialog-header {
  margin-bottom: 12px;
  font-weight: 500;
  font-size: 15px;
}

.empty-beds {
  text-align: center;
  color: #909399;
  padding: 20px 0;
}
</style>
