<template>
  <div class="app-container arrange-details">
    <el-card header="基本信息" class="detail-card">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="老人姓名">{{ detail.elderName || '--' }}</el-descriptions-item>
        <el-descriptions-item label="护理等级">{{ detail.nursingLevelName || '--' }}</el-descriptions-item>
        <el-descriptions-item label="性别">{{ detail.sex || '--' }}</el-descriptions-item>
        <el-descriptions-item label="年龄">{{ detail.age || '--' }}</el-descriptions-item>
        <el-descriptions-item label="床位号">{{ detail.bedNumber || '--' }}</el-descriptions-item>
        <el-descriptions-item label="护理员">{{ formatNurseName(detail.nursingName) }}</el-descriptions-item>
      </el-descriptions>
    </el-card>

    <el-card header="护理项目" class="detail-card">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="护理项目名称">{{ detail.projectName || '--' }}</el-descriptions-item>
        <el-descriptions-item label="执行状态">
          <el-tag :type="getStatusType(detail.status)">
            {{ getStatusText(detail.status) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ detail.createTime || '--' }}</el-descriptions-item>
        <el-descriptions-item label="期望服务时间">{{ detail.estimatedServerTime || '--' }}</el-descriptions-item>
        <el-descriptions-item label="备注信息" :span="2">{{ detail.remark || '--' }}</el-descriptions-item>
      </el-descriptions>
    </el-card>

    <!-- 执行记录 -->
    <el-card v-if="detail.status === 2" header="执行记录" class="detail-card">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="执行人">{{ detail.updater || '--' }}</el-descriptions-item>
        <el-descriptions-item label="执行时间">{{ detail.realServerTime || '--' }}</el-descriptions-item>
        <el-descriptions-item label="执行图片" v-if="detail.taskImage">
          <el-image
            :src="detail.taskImage"
            style="width: 100px; height: 100px"
            fit="cover"
            :preview-src-list="[detail.taskImage]"
          />
        </el-descriptions-item>
        <el-descriptions-item label="执行记录" :span="2">{{ detail.mark || '--' }}</el-descriptions-item>
      </el-descriptions>
    </el-card>

    <!-- 取消记录 -->
    <el-card v-if="detail.status === 3" header="取消记录" class="detail-card">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="取消人">{{ detail.updater || '--' }}</el-descriptions-item>
        <el-descriptions-item label="取消时间">{{ detail.updateTime || '--' }}</el-descriptions-item>
        <el-descriptions-item label="取消原因" :span="2">{{ detail.cancelReason || '--' }}</el-descriptions-item>
      </el-descriptions>
    </el-card>

    <div class="back-btn">
      <el-button @click="handleBack">返回</el-button>
    </div>
  </div>
</template>

<script setup name="ArrangeDetails">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getNursingTask } from '@/api/nursing/arrange'
import { useNursingDict } from '@/utils/nursingDict'

// 使用字典获取护理排班状态
const { arrange_status } = useNursingDict('arrange_status')

const route = useRoute()
const router = useRouter()
const detail = ref({})

const getStatusText = (status) => {
  // 优先使用字典
  if (arrange_status.value && arrange_status.value.length > 0) {
    const item = arrange_status.value.find(opt => String(opt.value) === String(status))
    return item ? item.label : '未知'
  }
  const map = { 1: '待执行', 2: '已执行', 3: '已取消' }
  return map[status] || '未知'
}

const getStatusType = (status) => {
  // 优先使用字典
  if (arrange_status.value && arrange_status.value.length > 0) {
    const item = arrange_status.value.find(opt => String(opt.value) === String(status))
    return item ? (item.elTagType || 'info') : 'info'
  }
  const map = { 1: 'warning', 2: 'success', 3: 'info' }
  return map[status] || 'info'
}

const formatNurseName = (names) => {
  if (!names) return '--'
  if (Array.isArray(names)) return names.join(', ')
  return names
}

function getDetail() {
  const id = route.query.id
  if (id) {
    getNursingTask(id).then(res => {
      detail.value = res.data || {}
    })
  }
}

function handleBack() {
  router.back()
}

onMounted(() => {
  getDetail()
})
</script>

<style lang="scss" scoped>
.arrange-details {
  .detail-card {
    margin-bottom: 16px;
  }

  .back-btn {
    margin-top: 16px;
    text-align: center;
  }
}
</style>
