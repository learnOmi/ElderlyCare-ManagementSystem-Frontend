<template>
  <div class="app-container">
    <!-- 基本信息卡片 -->
    <el-card class="mb20">
      <template #header>
        <div class="card-header">
          <span class="card-title">基本信息</span>
        </div>
      </template>
      <el-descriptions :column="3" border>
        <el-descriptions-item label="老人编号">{{ elderInfo.id }}</el-descriptions-item>
        <el-descriptions-item label="老人姓名">{{ elderInfo.name }}</el-descriptions-item>
        <el-descriptions-item label="性别">
          <el-tag :type="getGenderTagType(elderInfo.gender)">
            {{ getGenderLabel(elderInfo.gender) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="年龄">{{ elderInfo.age }}岁</el-descriptions-item>
        <el-descriptions-item label="出生日期">{{ elderInfo.birthday }}</el-descriptions-item>
        <el-descriptions-item label="民族">{{ elderInfo.nation || '-' }}</el-descriptions-item>
        <el-descriptions-item label="身份证号">{{ elderInfo.idCard }}</el-descriptions-item>
        <el-descriptions-item label="联系电话">{{ elderInfo.phone }}</el-descriptions-item>
        <el-descriptions-item label="血型">{{ elderInfo.bloodType || '-' }}</el-descriptions-item>
        <el-descriptions-item label="身高">{{ elderInfo.height ? elderInfo.height + 'cm' : '-' }}</el-descriptions-item>
        <el-descriptions-item label="体重">{{ elderInfo.weight ? elderInfo.weight + 'kg' : '-' }}</el-descriptions-item>
        <el-descriptions-item label="入住状态">
          <el-tag :type="getCheckInStatusTagType(elderInfo.checkInStatus)">
            {{ getCheckInStatusLabel(elderInfo.checkInStatus) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="家庭住址" :span="3">{{ elderInfo.address || '-' }}</el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ elderInfo.createTime }}</el-descriptions-item>
        <el-descriptions-item label="更新时间">{{ elderInfo.updateTime }}</el-descriptions-item>
        <el-descriptions-item label="备注" :span="3">{{ elderInfo.remark || '-' }}</el-descriptions-item>
      </el-descriptions>
    </el-card>

    <!-- 健康档案卡片 -->
    <el-card class="mb20">
      <template #header>
        <div class="card-header">
          <span class="card-title">健康档案</span>
        </div>
      </template>
      <el-descriptions :column="2" border>
        <el-descriptions-item label="过敏史" :span="2">
          {{ elderInfo.allergy || '无' }}
        </el-descriptions-item>
        <el-descriptions-item label="慢性病" :span="2">
          {{ elderInfo.chronicDisease || '无' }}
        </el-descriptions-item>
      </el-descriptions>
    </el-card>

    <!-- 家属信息列表 -->
    <el-card class="mb20">
      <template #header>
        <div class="card-header">
          <span class="card-title">家属信息</span>
        </div>
      </template>
      <el-table :data="familyList" border>
        <el-table-column label="序号" type="index" width="60" align="center" />
        <el-table-column label="家属姓名" prop="name" align="center" />
        <el-table-column label="关系" prop="relation" align="center" width="120">
          <template #default="scope">
            {{ getRelationLabel(scope.row.relation) }}
          </template>
        </el-table-column>
        <el-table-column label="联系电话" prop="phone" align="center" />
        <el-table-column label="身份证号" prop="idCard" align="center" />
        <el-table-column label="工作单位" prop="company" align="center" />
        <el-table-column label="紧急联系人" prop="isEmergency" width="120" align="center">
          <template #default="scope">
            <el-tag :type="scope.row.isEmergency ? 'danger' : 'info'" size="small">
              {{ scope.row.isEmergency ? '是' : '否' }}
            </el-tag>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 入住记录列表 -->
    <el-card class="mb20">
      <template #header>
        <div class="card-header">
          <span class="card-title">入住记录</span>
        </div>
      </template>
      <el-table :data="checkInRecordList" border>
        <el-table-column label="序号" type="index" width="60" align="center" />
        <el-table-column label="入住日期" prop="startDate" align="center" width="150" />
        <el-table-column label="退住日期" prop="endDate" align="center" width="150">
          <template #default="scope">
            {{ scope.row.endDate || '-' }}
          </template>
        </el-table-column>
        <el-table-column label="护理等级" prop="nursingLevel" align="center" width="120">
          <template #default="scope">
            {{ getNursingLevelLabel(scope.row.nursingLevel) }}
          </template>
        </el-table-column>
        <el-table-column label="楼栋" prop="building" align="center" width="100" />
        <el-table-column label="房间号" prop="roomNo" align="center" width="100" />
        <el-table-column label="床位号" prop="bedNo" align="center" width="100" />
        <el-table-column label="状态" prop="status" align="center" width="100">
          <template #default="scope">
            <el-tag :type="scope.row.status === '1' ? 'success' : 'info'" size="small">
              {{ scope.row.status === '1' ? '进行中' : '已结束' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="备注" prop="remark" align="center" show-overflow-tooltip />
      </el-table>
    </el-card>

    <!-- 返回按钮 -->
    <div class="detail-footer">
      <el-button type="primary" @click="handleBack">返回</el-button>
    </div>
  </div>
</template>

<script setup name="ElderDetails">
import { getElder } from "@/api/nursing/elder"
import { useRoute, useRouter } from 'vue-router'

const { proxy } = getCurrentInstance()
const route = useRoute()
const router = useRouter()

// 性别选项
const genderOptions = [
  { label: '男', value: '0' },
  { label: '女', value: '1' }
]

// 入住状态选项
const checkInStatusOptions = [
  { label: '未入住', value: '0' },
  { label: '已入住', value: '1' },
  { label: '已退住', value: '2' }
]

// 家属关系选项
const relationOptions = [
  { label: '配偶', value: '0' },
  { label: '子女', value: '1' },
  { label: '兄弟姐妹', value: '2' },
  { label: '其他', value: '3' }
]

// 护理等级选项
const nursingLevelOptions = [
  { label: '自理', value: '0' },
  { label: '半自理', value: '1' },
  { label: '全护理', value: '2' },
  { label: '特护', value: '3' }
]

// 老人基本信息
const elderInfo = ref({})
// 家属信息列表
const familyList = ref([])
// 入住记录列表
const checkInRecordList = ref([])

// 获取性别标签
function getGenderLabel(value) {
  const item = genderOptions.find(item => item.value === value)
  return item ? item.label : '未知'
}

// 获取性别标签颜色
function getGenderTagType(value) {
  return value === '0' ? 'primary' : 'danger'
}

// 获取入住状态标签
function getCheckInStatusLabel(value) {
  const item = checkInStatusOptions.find(item => item.value === value)
  return item ? item.label : '未知'
}

// 获取入住状态标签颜色
function getCheckInStatusTagType(value) {
  const typeMap = {
    '0': 'info',
    '1': 'success',
    '2': 'warning'
  }
  return typeMap[value] || 'info'
}

// 获取家属关系标签
function getRelationLabel(value) {
  const item = relationOptions.find(item => item.value === value)
  return item ? item.label : '未知'
}

// 获取护理等级标签
function getNursingLevelLabel(value) {
  const item = nursingLevelOptions.find(item => item.value === value)
  return item ? item.label : '未知'
}

// 获取老人详情
function getDetail(id) {
  getElder(id).then(response => {
    if (response.data) {
      elderInfo.value = response.data
      // 模拟家属列表数据（实际应从接口获取）
      familyList.value = response.data.familyList || []
      // 模拟入住记录数据（实际应从接口获取）
      checkInRecordList.value = response.data.checkInRecordList || []
    }
  })
}

// 返回列表
function handleBack() {
  router.push('/nursing/elder/elderList')
}

// 初始化
function init() {
  const id = route.query.id
  if (id) {
    getDetail(id)
  } else {
    proxy.$modal.msgError('参数错误')
    handleBack()
  }
}

init()
</script>

<style lang="scss" scoped>
.card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.card-title {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.mb20 {
  margin-bottom: 20px;
}

.detail-footer {
  text-align: center;
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid #ebeef5;
}
</style>
