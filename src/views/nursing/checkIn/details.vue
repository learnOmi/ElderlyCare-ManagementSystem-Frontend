<template>
  <div class="app-container">
    <!-- 只读详情模式 -->
    <template v-if="type === 'read'">
      <!-- 老人基本信息卡片 -->
      <el-card class="mb20">
        <template #header>
          <div class="card-header">
            <span class="card-title">老人信息</span>
          </div>
        </template>
        <el-descriptions :column="3" border label-width="120px">
          <el-descriptions-item label="老人姓名">{{ detailData.elderName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="性别">
            <el-tag :type="detailData.elderGender === 0 ? 'primary' : 'danger'">
              {{ detailData.elderGender === 0 ? '男' : '女' }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="年龄">{{ detailData.elderAge ? detailData.elderAge + '岁' : '-' }}</el-descriptions-item>
          <el-descriptions-item label="出生日期">{{ detailData.elderBirthday || '-' }}</el-descriptions-item>
          <el-descriptions-item label="身份证号">{{ detailData.elderIdCard || '-' }}</el-descriptions-item>
          <el-descriptions-item label="联系电话">{{ detailData.elderPhone || '-' }}</el-descriptions-item>
          <el-descriptions-item label="健康状况">
            <el-tag :type="getHealthStatusTagType(detailData.elderHealthStatus)">
              {{ getHealthStatusLabel(detailData.elderHealthStatus) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="入住状态">
            <el-tag :type="getCheckInStatusTagType(detailData.elderCheckInStatus)">
              {{ getCheckInStatusLabel(detailData.elderCheckInStatus) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="家庭住址" :span="3">{{ detailData.elderAddress || '-' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <!-- 床位信息卡片 -->
      <el-card class="mb20">
        <template #header>
          <div class="card-header">
            <span class="card-title">床位信息</span>
          </div>
        </template>
        <el-descriptions :column="3" border label-width="120px">
          <el-descriptions-item label="楼层">{{ detailData.floorName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="房间号">{{ detailData.roomNo || '-' }}</el-descriptions-item>
          <el-descriptions-item label="床位号">{{ detailData.bedNo || '-' }}</el-descriptions-item>
          <el-descriptions-item label="房间类型">{{ detailData.roomTypeName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="床位数量">{{ detailData.roomTypeBedCount || '-' }}</el-descriptions-item>
          <el-descriptions-item label="床位状态">
            <el-tag :type="detailData.bedStatus === 0 ? 'success' : 'info'">
              {{ detailData.bedStatus === 0 ? '空闲' : '已入住' }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="房间价格(元/月)">{{ detailData.roomTypePrice || '-' }}</el-descriptions-item>
          <el-descriptions-item label="设备绑定">
            <el-tag :type="detailData.bedDeviceBind === 1 ? 'success' : 'info'">
              {{ detailData.bedDeviceBind === 1 ? '已绑定' : '未绑定' }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="设备编号">{{ detailData.bedDeviceNo || '-' }}</el-descriptions-item>
          <el-descriptions-item label="房间类型描述" :span="3">{{ detailData.roomTypeDescription || '-' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <!-- 护理等级与计划卡片 -->
      <el-card class="mb20">
        <template #header>
          <div class="card-header">
            <span class="card-title">护理等级与计划</span>
          </div>
        </template>
        <el-descriptions :column="2" border label-width="120px">
          <el-descriptions-item label="护理等级">{{ detailData.levelName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="护理费用(元/月)">{{ detailData.levelFee || '-' }}</el-descriptions-item>
          <el-descriptions-item label="等级描述" :span="2">{{ detailData.levelDescription || '-' }}</el-descriptions-item>
          <el-descriptions-item label="护理计划">{{ detailData.planName || '-' }}</el-descriptions-item>
          <el-descriptions-item label="计划状态">
            <el-tag :type="detailData.planStatus === 0 ? 'success' : 'info'">
              {{ detailData.planStatus === 0 ? '启用' : '停用' }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="计划描述" :span="2">{{ detailData.planDescription || '-' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <!-- 入住信息卡片 -->
      <el-card class="mb20">
        <template #header>
          <div class="card-header">
            <span class="card-title">入住信息</span>
          </div>
        </template>
        <el-descriptions :column="3" border label-width="120px">
          <el-descriptions-item label="申请日期">{{ detailData.applyDate || '-' }}</el-descriptions-item>
          <el-descriptions-item label="入住日期">{{ detailData.checkInDate || '-' }}</el-descriptions-item>
          <el-descriptions-item label="预计退住日期">{{ detailData.expectedCheckOutDate || '-' }}</el-descriptions-item>
          <el-descriptions-item label="实际退住日期">{{ detailData.checkOutDate || '-' }}</el-descriptions-item>
          <el-descriptions-item label="入住状态">
            <el-tag :type="detailData.status === 0 ? 'success' : 'info'">
              {{ detailData.status === 0 ? '已入住' : '已退住' }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="备注" :span="3">{{ detailData.remark || '-' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <!-- 家属信息列表 -->
      <el-card class="mb20">
        <template #header>
          <div class="card-header">
            <span class="card-title">家属信息</span>
          </div>
        </template>
        <el-table :data="detailData.familyList || []" border>
          <el-table-column label="序号" type="index" width="60" align="center" />
          <el-table-column label="家属姓名" prop="familyName" align="center" width="100" />
          <el-table-column label="性别" prop="familyGender" align="center" width="60">
            <template #default="scope">
              <span>{{ scope.row.familyGender === 0 ? '男' : '女' }}</span>
            </template>
          </el-table-column>
          <el-table-column label="关系" prop="relation" align="center" width="100">
            <template #default="scope">
              {{ getRelationLabel(scope.row.relation) }}
            </template>
          </el-table-column>
          <el-table-column label="联系电话" prop="familyPhone" align="center" width="120" />
          <el-table-column label="身份证号" prop="familyIdCard" align="center" width="180" />
          <el-table-column label="家庭住址" prop="familyAddress" align="center" show-overflow-tooltip />
          <el-table-column label="紧急联系人" prop="isEmergency" width="100" align="center">
            <template #default="scope">
              <el-tag :type="scope.row.isEmergency === 1 ? 'danger' : 'info'" size="small">
                {{ scope.row.isEmergency === 1 ? '是' : '否' }}
              </el-tag>
            </template>
          </el-table-column>
        </el-table>
      </el-card>

      <!-- 审核信息卡片 -->
      <el-card class="mb20" v-if="detailData.auditBy || detailData.auditTime">
        <template #header>
          <div class="card-header">
            <span class="card-title">审核信息</span>
          </div>
        </template>
        <el-descriptions :column="3" border label-width="120px">
          <el-descriptions-item label="审核人">{{ detailData.auditBy || '-' }}</el-descriptions-item>
          <el-descriptions-item label="审核时间">{{ detailData.auditTime || '-' }}</el-descriptions-item>
          <el-descriptions-item label="审核备注" :span="3">{{ detailData.auditRemark || '-' }}</el-descriptions-item>
        </el-descriptions>
      </el-card>

      <!-- 返回按钮 -->
      <div class="detail-footer">
        <el-button type="primary" @click="handleBack">返回</el-button>
      </div>
    </template>

    <!-- 新增/编辑模式 - 步骤表单 -->
    <template v-else>
      <!-- 步骤条 -->
      <el-steps :active="activeStep" finish-status="success" align-center class="mb20">
        <el-step title="申请表单" />
        <el-step title="家属信息" />
        <el-step title="入住配置" />
        <el-step title="签约办理" />
      </el-steps>

      <!-- 步骤内容 -->
      <div class="step-content">
        <!-- 步骤1：申请表单 -->
        <div v-show="activeStep === 0">
          <ApplyForm
            ref="applyFormRef"
            :type="type"
            :form-data="applyFormData"
            @get-form-data="handleApplyFormChange"
          />
        </div>

        <!-- 步骤2：家属信息 -->
        <div v-show="activeStep === 1">
          <Family
            ref="familyRef"
            :type="type"
            :family-list="familyList"
            @set-family="handleFamilyChange"
          />
        </div>

        <!-- 步骤3：入住配置 -->
        <div v-show="activeStep === 2">
          <ConfigurationForm
            ref="configurationFormRef"
            :type="type"
            :form-data="configurationFormData"
            @get-form-data="handleConfigurationFormChange"
          />
        </div>

        <!-- 步骤4：签约办理 -->
        <div v-show="activeStep === 3">
          <TransactForm
            ref="transactFormRef"
            :type="type"
            :form-data="transactFormData"
            @get-form-data="handleTransactFormChange"
          />
        </div>
      </div>

      <!-- 底部操作按钮 -->
      <div class="step-footer">
        <el-button @click="handleBack">返回</el-button>
        <el-button v-if="activeStep > 0" @click="prevStep">上一步</el-button>
        <el-button v-if="activeStep < 3" type="primary" @click="nextStep">下一步</el-button>
        <el-button v-if="activeStep === 3" type="primary" @click="submitForm">提交</el-button>
      </div>
    </template>
  </div>
</template>

<script setup name="CheckInDetails">
import { ref, reactive, toRefs, getCurrentInstance, computed, watch, nextTick } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import ApplyForm from './components/ApplyForm.vue'
import Family from './components/Family.vue'
import ConfigurationForm from './components/ConfigurationForm.vue'
import TransactForm from './components/TransactForm.vue'
import { applyCheckIn, getCheckInInfo } from '@/api/nursing/checkIn'

const { proxy } = getCurrentInstance()
const route = useRoute()
const router = useRouter()

const type = computed(() => route.query.type || 'add')
const id = computed(() => route.query.id)

// ---------- 只读详情模式数据 ----------
const detailData = ref({})

// ---------- 步骤表单模式数据 ----------
const activeStep = ref(0)
const applyFormRef = ref(null)
const familyRef = ref(null)
const configurationFormRef = ref(null)
const transactFormRef = ref(null)

const data = reactive({
  applyFormData: {
    name: null,
    idCardNo: null,
    sex: '0',
    age: null,
    birthday: null,
    phone: null,
    address: null
  },
  familyList: [
    {
      name: null,
      relation: null,
      phone: null,
      isEmergency: true
    }
  ],
  configurationFormData: {
    startDate: null,
    endDate: null,
    nursingLevel: null,
    bedNo: null,
    deposit: null
  },
  transactFormData: {
    signDate: null,
    thirdPartyContact: null,
    thirdPartyPhone: null,
    contractName: null
  }
})

const { applyFormData, familyList, configurationFormData, transactFormData } = toRefs(data)

// ---------- 重置表单数据 ----------
function resetFormData() {
  activeStep.value = 0
  detailData.value = {}
  applyFormData.value = {
    name: null,
    idCardNo: null,
    sex: '0',
    age: null,
    birthday: null,
    phone: null,
    address: null
  }
  familyList.value = []
  configurationFormData.value = {
    startDate: null,
    endDate: null,
    nursingLevel: null,
    bedNo: null,
    deposit: null
  }
  transactFormData.value = {
    signDate: null,
    thirdPartyContact: null,
    thirdPartyPhone: null,
    contractName: null
  }
  // 清空所有表单的校验状态
  nextTick(() => {
    // 确保表单组件已挂载后再重置
    if (applyFormRef.value) applyFormRef.value.resetForm()
    if (familyRef.value) familyRef.value.resetForm()
    if (configurationFormRef.value) configurationFormRef.value.resetForm()
    if (transactFormRef.value) transactFormRef.value.resetForm()
  })
}

// ---------- 监听路由参数变化 ----------
watch([type, id], ([newType, newId], [oldType, oldId]) => {
  if (newType !== oldType || newId !== oldId) {
    resetFormData()
    if (newId) {
      getDetail(newId)
    }
  }
}, { immediate: false })

// ---------- 字典选项 ----------
const healthStatusOptions = [
  { label: '健康', value: 0 },
  { label: '良好', value: 1 },
  { label: '一般', value: 2 },
  { label: '较差', value: 3 }
]

const checkInStatusOptions = [
  { label: '未入住', value: 0 },
  { label: '已入住', value: 1 },
  { label: '已退住', value: 2 }
]

const relationOptions = [
  { label: '配偶', value: '0' },
  { label: '子女', value: '1' },
  { label: '兄弟姐妹', value: '2' },
  { label: '其他', value: '3' }
]

// ---------- 只读详情模式方法 ----------
function getHealthStatusLabel(value) {
  const item = healthStatusOptions.find(item => item.value === value)
  return item ? item.label : '未知'
}

function getHealthStatusTagType(value) {
  const typeMap = {
    0: 'success',
    1: 'primary',
    2: 'warning',
    3: 'danger'
  }
  return typeMap[value] || 'info'
}

function getCheckInStatusLabel(value) {
  const item = checkInStatusOptions.find(item => item.value === value)
  return item ? item.label : '未知'
}

function getCheckInStatusTagType(value) {
  const typeMap = {
    0: 'info',
    1: 'success',
    2: 'warning'
  }
  return typeMap[value] || 'info'
}

function getRelationLabel(value) {
  const item = relationOptions.find(item => item.value === value)
  return item ? item.label : value || '-'
}

// ---------- 步骤表单模式方法 ----------
function handleApplyFormChange(formData) {
  applyFormData.value = { ...formData }
}

function handleFamilyChange(list) {
  familyList.value = [...list]
}

function handleConfigurationFormChange(formData) {
  configurationFormData.value = { ...formData }
}

function handleTransactFormChange(formData) {
  transactFormData.value = { ...formData }
}

function nextStep() {
  const formRefMap = [applyFormRef, familyRef, configurationFormRef]
  const currentRef = formRefMap[activeStep.value]

  if (currentRef && currentRef.value) {
    currentRef.value.validateForm().then(valid => {
      if (valid) {
        activeStep.value++
      }
    }).catch(() => {})
  } else {
    activeStep.value++
  }
}

function prevStep() {
  activeStep.value--
}

function assembleSubmitData() {
  return {
    ...applyFormData.value,
    familyList: familyList.value,
    ...configurationFormData.value,
    ...transactFormData.value
  }
}

function submitForm() {
  transactFormRef.value.validateForm().then(valid => {
    if (valid) {
      proxy.$modal.confirm('确认提交入住申请吗？').then(() => {
        const submitData = assembleSubmitData()
        applyCheckIn(submitData).then(() => {
          proxy.$modal.msgSuccess('提交成功')
          handleBack()
        })
      }).catch(() => {})
    }
  }).catch(() => {})
}

// ---------- 公共方法 ----------
function getDetail(id) {
  getCheckInInfo(id).then(response => {
    if (response.data) {
      const res = response.data
      // 只读详情模式：填充详情数据
      if (type.value === 'read') {
        detailData.value = res
      }
      // 编辑模式：填充详情数据 + 表单数据
      if (type.value === 'edit') {
        detailData.value = res
      }
      // 非新增模式：填充表单数据
      if (type.value !== 'add') {
        applyFormData.value = {
          name: res.elderName,
          idCardNo: res.elderIdCard,
          sex: String(res.elderGender),
          age: res.elderAge,
          birthday: res.elderBirthday,
          phone: res.elderPhone,
          address: res.elderAddress
        }
        if (res.familyList && res.familyList.length > 0) {
          familyList.value = res.familyList.map(item => ({
            name: item.familyName,
            relation: item.relation,
            phone: item.familyPhone,
            isEmergency: item.isEmergency === 1
          }))
        } else {
          familyList.value = [{
            name: null,
            relation: null,
            phone: null,
            isEmergency: true
          }]
        }
        configurationFormData.value = {
          startDate: res.checkInDate,
          endDate: res.expectedCheckOutDate,
          nursingLevel: String(res.levelId),
          bedNo: res.bedNo,
          deposit: null
        }
        transactFormData.value = {
          signDate: res.applyDate,
          thirdPartyContact: null,
          thirdPartyPhone: null,
          contractName: null
        }
      }
    }
  })
}

function handleBack() {
  if (window.history.length > 1) {
    router.back()
  } else {
    router.push('/nursing/elder/checkIn')
  }
}

function init() {
  if (id.value && type.value !== 'add') {
    getDetail(id.value)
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

.step-content {
  background: #fff;
  padding: 20px;
  border-radius: 4px;
  min-height: 400px;
}

.step-footer {
  text-align: center;
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid #ebeef5;
}
</style>
