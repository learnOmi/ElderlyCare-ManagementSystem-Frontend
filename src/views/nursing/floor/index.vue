<template>
  <div class="app-container floor-container">
    <!-- 楼层 Tab 栏 -->
    <div class="floor-tabs">
      <span
        v-for="(item, index) in floorList"
        :key="item.id"
        :class="['floor-tab', { active: currentFloorId === item.id }]"
        @click="selectFloor(item)"
      >
        {{ item.name }}
        <el-icon class="tab-edit" @click.stop="handleFloorEdit(item)"><Edit /></el-icon>
      </span>
      <el-button type="primary" link @click="handleFloorAdd">
        <el-icon><Plus /></el-icon> 新增楼层
      </el-button>
    </div>

    <!-- 操作提示 -->
    <div class="floor-actions">
      <span class="action-tip">房间和床位管理请前往独立页面操作：</span>
      <el-button type="primary" link @click="$router.push('/nursing/base/room')">
        <el-icon><House /></el-icon> 房间管理
      </el-button>
      <el-button type="primary" link @click="$router.push('/nursing/base/bed')">
        <el-icon><List /></el-icon> 床位管理
      </el-button>
    </div>

    <!-- 图例 -->
    <div class="floor-legend">
      <div class="legend-items">
        <span class="legend-item"><span class="legend-dot leisure"></span> 空闲</span>
        <span class="legend-item"><span class="legend-dot check-in"></span> 已入住</span>
        <span class="legend-item"><span class="legend-dot maintenance"></span> 维修中</span>
        <span class="legend-item"><span class="legend-dot reserved"></span> 预订</span>
      </div>
    </div>

    <!-- 房间列表 -->
    <div v-if="currentRoomList.length" class="room-grid">
      <div v-for="(room, rIndex) in currentRoomList" :key="room.id" class="room-card">
        <!-- 房间标题栏 -->
        <div class="room-header">
          <div class="room-title">
            <span class="room-code">{{ room.roomNo }}</span>
            <el-tag size="small" type="info">{{ getRoomTypeName(room.roomTypeId) }}</el-tag>
          </div>
          <div class="room-actions">
            <el-button
              link
              type="primary"
              size="small"
              @click="handleViewRoom(room)"
            >
              <el-icon><View /></el-icon> 查看房间
            </el-button>
          </div>
        </div>
        <!-- 房间信息 -->
        <div class="room-info">
          <span class="info-item">床位: {{ (room.bedList || []).length }}</span>
          <span class="info-item">入住: {{ (room.bedList || []).filter(b => b.bedStatus === 1).length }}</span>
          <span class="info-item">入住率: {{ getOccupancyRate(room) }}</span>
        </div>
        <!-- 床位列表 -->
        <div class="bed-list">
          <div
            v-for="(bed, bIndex) in room.bedList"
            :key="bed.id"
            :class="['bed-item', getBedStatusClass(bed.bedStatus)]"
          >
            <div class="bed-main">
              <span :class="['bed-icon', bed.bedStatus === 1 ? 'check-in-icon' : 'leisure-icon']"></span>
              <div class="bed-text">
                <p class="bed-number">{{ bed.bedNo }}</p>
                <p class="bed-status">{{ getBedStatusLabel(bed.bedStatus) }}</p>
              </div>
            </div>
            <div class="bed-hover">
              <span class="bed-status-label">{{ getBedStatusLabel(bed.bedStatus) }}</span>
            </div>
          </div>
          <div v-if="!room.bedList || room.bedList.length === 0" class="no-data">
            当前房间没有安排床位
          </div>
        </div>
      </div>
    </div>
    <el-empty v-else description="暂无房间数据，请先添加房间" />

    <!-- 弹窗：新增/编辑楼层 -->
    <AddFloor
      ref="floorFormRef"
      :visible="floorVisible"
      :title="floorTitle"
      :data="floorFormData"
      @close="floorVisible = false"
      @update:visible="floorVisible = false"
      @add="handleFloorAddSubmit"
      @edit="handleFloorEditSubmit"
      @delete="handleFloorDeleteSubmit"
    />

    <!-- 房间详情弹窗（只读查看） -->
    <el-dialog title="房间详情" v-model="roomDetailVisible" width="600px" append-to-body>
      <div v-if="currentViewRoom" class="room-detail-content">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="房间号">{{ currentViewRoom.roomNo }}</el-descriptions-item>
          <el-descriptions-item label="房型">{{ getRoomTypeName(currentViewRoom.roomTypeId) }}</el-descriptions-item>
          <el-descriptions-item label="床位数量">{{ (currentViewRoom.bedList || []).length }}</el-descriptions-item>
        </el-descriptions>
        <div class="beds-section">
          <h4>床位列表</h4>
          <el-table :data="currentViewRoom.bedList" border size="small">
            <el-table-column label="床位号" prop="bedNo" width="100" />
            <el-table-column label="状态" prop="bedStatus" width="120">
              <template #default="scope">
                <el-tag
                  :type="scope.row.bedStatus === 0 ? 'success' : scope.row.bedStatus === 1 ? 'danger' : scope.row.bedStatus === 2 ? 'warning' : 'info'"
                  size="small"
                >
                  {{ getBedStatusLabel(scope.row.bedStatus) }}
                </el-tag>
              </template>
            </el-table-column>
          </el-table>
          <div v-if="!currentViewRoom.bedList || !currentViewRoom.bedList.length" class="empty-beds">暂无床位</div>
        </div>
      </div>
    </el-dialog>
  </div>
</template>

<script setup name="Floor">
import { ref, reactive, toRefs, getCurrentInstance, computed, onMounted, nextTick } from 'vue'
import {
  listFloor,
  getFloor,
  addFloor,
  updateFloor,
  delFloor,
  getRoomBedList
} from '@/api/nursing/floor'
import { listRoomType } from '@/api/nursing/roomType'
import AddFloor from './components/AddFloor.vue'

const { proxy } = getCurrentInstance()

// ---------- 数据 ----------
const floorList = ref([])
const currentFloorId = ref('')
const currentRoomList = ref([])
const roomTypeList = ref([])

const floorFormRef = ref(null)

const floorVisible = ref(false)
const roomDetailVisible = ref(false)

const floorTitle = ref('新增')

const floorFormData = ref({})

const currentViewRoom = ref(null)

const floorId = ref('')

const data = reactive({
  form: {}
})

// ---------- 计算属性 ----------
const getRoomTypeName = (typeId) => {
  const item = roomTypeList.value.find(r => r.id === typeId)
  return item ? item.roomTypeName : '未知'
}

const getFloorName = (id) => {
  const item = floorList.value.find(f => f.id === id)
  return item ? item.name : '未知'
}

const getOccupancyRate = (room) => {
  const beds = room.bedList || []
  const total = beds.length
  const occupied = beds.filter(b => b.bedStatus === 1).length
  if (total === 0) return '0%'
  return Math.round((occupied / total) * 100) + '%'
}

const getBedStatusClass = (status) => {
  const map = { 0: 'leisure', 1: 'check-in', 2: 'maintenance', 3: 'reserved' }
  return map[status] || 'leisure'
}

const getBedStatusLabel = (status) => {
  const map = { 0: '空闲', 1: '已入住', 2: '维修中', 3: '预订' }
  return map[status] || '未知'
}

// ---------- 楼层操作 ----------
function getAllFloorList() {
  listFloor().then(response => {
    floorList.value = response.rows || response.data || []
    if (floorList.value.length > 0) {
      selectFloor(floorList.value[0])
    }
  })
}

function selectFloor(floor) {
  currentFloorId.value = floor.id
  floorId.value = floor.id
  getRoomListData(floor.id)
}

function handleFloorAdd() {
  floorTitle.value = '新增'
  floorFormData.value = { sort: 1 }
  floorVisible.value = true
}

function handleFloorEdit(item) {
  floorTitle.value = '编辑'
  floorFormData.value = { ...item }
  floorVisible.value = true
}

function handleFloorAddSubmit(val) {
  addFloor({ ...val, sort: Number(val.sort) }).then(() => {
    proxy.$modal.msgSuccess('新增成功')
    floorVisible.value = false
    floorFormRef.value?.handleClear()
    getAllFloorList()
  })
}

function handleFloorEditSubmit(val) {
  updateFloor({ id: floorFormData.value.id, name: val.name, sort: Number(val.sort) }).then(() => {
    proxy.$modal.msgSuccess('编辑成功')
    floorVisible.value = false
    floorFormRef.value?.handleClear()
    getAllFloorList()
  })
}

function handleFloorDeleteSubmit(id) {
  delFloor(id).then(() => {
    proxy.$modal.msgSuccess('删除成功')
    floorVisible.value = false
    floorFormRef.value?.handleClear()
    getAllFloorList()
  })
}

// ---------- 房间操作 ----------
function getRoomListData(floorId) {
  getRoomBedList(floorId).then(response => {
    // 后端返回格式: { code: 200, msg: "...", data: { id, name, floorNo, status, roomList: [...] } }
    const data = response.data || {}
    currentRoomList.value = data.roomList || data || []
  })
}

function handleViewRoom(room) {
  currentViewRoom.value = { ...room }
  roomDetailVisible.value = true
}

// ---------- 初始化 ----------
onMounted(() => {
  getAllFloorList()
  listRoomType().then(response => {
    roomTypeList.value = response.rows || response.data || []
  })
})
</script>

<style lang="scss" scoped>
.floor-container {
  padding: 0;
}

.floor-tabs {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 16px 0;
  border-bottom: 1px solid #ebeef5;
  flex-wrap: wrap;

  .floor-tab {
    position: relative;
    padding: 8px 20px;
    font-size: 14px;
    color: #606266;
    cursor: pointer;
    border-radius: 4px;
    transition: all 0.2s;
    user-select: none;

    &:hover {
      color: #409eff;
      background: #f0f9ff;
    }

    &.active {
      color: #409eff;
      font-weight: 500;
      background: #ecf5ff;

      &::after {
        content: '';
        position: absolute;
        bottom: -17px;
        left: 0;
        width: 100%;
        height: 2px;
        background: #409eff;
      }
    }

    .tab-edit {
      display: none;
      margin-left: 4px;
      font-size: 14px;
      vertical-align: middle;

      &:hover {
        color: #409eff;
      }
    }

    &:hover .tab-edit {
      display: inline-block;
    }
  }
}

.floor-actions {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 12px 0;
  font-size: 13px;
  color: #909399;

  .action-tip {
    margin-right: 4px;
  }

  .el-button {
    padding: 0;
  }
}

.floor-legend {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 0;

  .legend-items {
    display: flex;
    gap: 20px;

    .legend-item {
      display: flex;
      align-items: center;
      gap: 6px;
      font-size: 13px;
      color: #606266;

      .legend-dot {
        display: inline-block;
        width: 14px;
        height: 14px;
        border-radius: 2px;
      }

      .leisure {
        background: #f5f5f5;
        border: 1px solid #dcdfe6;
      }

      .check-in {
        background: #e1f3d8;
        border: 1px solid #67c23a;
      }

      .maintenance {
        background: #fef0e7;
        border: 1px solid #e6a23c;
      }

      .reserved {
        background: #e8f4ff;
        border: 1px solid #409eff;
      }
    }
  }
}

.room-grid {
  display: flex;
  flex-wrap: wrap;
  margin-left: -16px;
}

.room-card {
  box-shadow: 0 2px 12px 0 rgba(147, 147, 147, 0.2);
  border-radius: 4px;
  margin-left: 16px;
  margin-bottom: 16px;
  padding: 16px;
  width: calc(50% - 16px);
  min-width: 340px;
  background: #fff;

  .room-header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 12px;

    .room-title {
      display: flex;
      align-items: center;
      gap: 8px;

      .room-code {
        font-size: 18px;
        font-weight: 500;
        color: #303133;
      }
    }

    .room-actions {
      display: flex;
      align-items: center;
      gap: 8px;
    }
  }

  .room-info {
    display: flex;
    gap: 16px;
    margin-bottom: 12px;
    font-size: 12px;
    color: #909399;
  }

  .bed-list {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;

    .bed-item {
      position: relative;
      width: calc(50% - 4px);
      min-width: 140px;
      padding: 10px 12px;
      border-radius: 4px;
      font-size: 13px;
      color: #606266;
      transition: all 0.2s;

      .bed-main {
        display: flex;
        align-items: center;
        gap: 8px;

        .bed-icon {
          display: inline-block;
          width: 24px;
          height: 24px;
          flex-shrink: 0;
        }

        .leisure-icon {
          background: #f5f5f5;
          border: 1px solid #e4e7ed;
          border-radius: 2px;
        }

        .check-in-icon {
          background: #e1f3d8;
          border: 1px solid #67c23a;
          border-radius: 2px;
        }
      }

      .bed-text {
        .bed-number {
          margin: 0;
          font-size: 13px;
          font-weight: 500;
        }

        .bed-status {
          margin: 2px 0 0;
          font-size: 12px;
          color: #909399;
        }
      }

      .bed-hover {
        display: none;
        position: absolute;
        inset: 0;
        background: rgba(0, 0, 0, 0.3);
        align-items: center;
        justify-content: center;
        border-radius: 4px;

        .bed-status-label {
          color: #fff;
          font-size: 13px;
          font-weight: 500;
        }
      }

      &:hover {
        .bed-hover {
          display: flex;
        }

        .bed-main,
        .bed-text {
          display: none;
        }
      }

      &.leisure {
        background: #f5f7fa;
      }

      &.check-in {
        background: #f0f9eb;
      }

      &.maintenance {
        background: #fdf6ec;
        border: 1px solid #e6a23c;
      }

      &.reserved {
        background: #e8f4ff;
        border: 1px solid #409eff;
      }
    }

    .no-data {
      width: 100%;
      text-align: center;
      color: #c0c4cc;
      font-size: 13px;
      padding: 12px 0;
    }
  }
}

.room-detail-content {
  .beds-section {
    margin-top: 16px;

    h4 {
      margin-bottom: 12px;
      font-size: 14px;
      color: #303133;
    }
  }
}

.empty-beds {
  text-align: center;
  color: #909399;
  padding: 12px 0;
  font-size: 13px;
}

@media screen and (min-width: 1600px) {
  .room-card {
    width: calc(33.33% - 16px);
  }
}
</style>
