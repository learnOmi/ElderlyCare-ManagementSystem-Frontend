<template>
  <div class="app-container">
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
      <el-button v-if="activeStep > 0 && type !== 'read'" @click="prevStep">上一步</el-button>
      <el-button v-if="activeStep < 3 && type !== 'read'" type="primary" @click="nextStep">下一步</el-button>
      <el-button v-if="activeStep === 3 && type !== 'read'" type="primary" @click="submitForm">提交</el-button>
    </div>
  </div>
</template>

<script setup name="CheckInDetails">
import { ref, reactive, toRefs, getCurrentInstance, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import ApplyForm from './components/ApplyForm.vue'
import Family from './components/Family.vue'
import ConfigurationForm from './components/ConfigurationForm.vue'
import TransactForm from './components/TransactForm.vue'
import { applyCheckIn, getCheckInInfo } from '@/api/nursing/checkIn'

const { proxy } = getCurrentInstance()
const route = useRoute()
const router = useRouter()

// ---------- 状态定义 ----------
const activeStep = ref(0)
const applyFormRef = ref(null)
const familyRef = ref(null)
const configurationFormRef = ref(null)
const transactFormRef = ref(null)

const type = computed(() => route.query.type || 'add')

// ---------- 数据对象 ----------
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

// ---------- 方法定义 ----------

/** 申请表单数据变化 */
function handleApplyFormChange(formData) {
  applyFormData.value = { ...formData }
}

/** 家属信息数据变化 */
function handleFamilyChange(list) {
  familyList.value = [...list]
}

/** 入住配置表单数据变化 */
function handleConfigurationFormChange(formData) {
  configurationFormData.value = { ...formData }
}

/** 签约办理表单数据变化 */
function handleTransactFormChange(formData) {
  transactFormData.value = { ...formData }
}

/** 下一步 */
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

/** 上一步 */
function prevStep() {
  activeStep.value--
}

/** 返回列表 */
function handleBack() {
  router.push('/nursing/elder/checkIn')
}

/** 组装提交数据 */
function assembleSubmitData() {
  return {
    ...applyFormData.value,
    familyList: familyList.value,
    ...configurationFormData.value,
    ...transactFormData.value
  }
}

/** 提交表单 */
function submitForm() {
  transactFormRef.value.validateForm().then(valid => {
    if (valid) {
      proxy.$modal.confirm('确认提交入住申请吗？').then(() => {
        const submitData = assembleSubmitData()
        applyCheckIn(submitData).then(() => {
          proxy.$modal.msgSuccess('提交成功')
          router.push('/nursing/elder/checkIn')
        })
      }).catch(() => {})
    }
  }).catch(() => {})
}

/** 获取详情数据 */
function getDetail(id) {
  getCheckInInfo(id).then(response => {
    if (response.data) {
      const detailData = response.data
      applyFormData.value = {
        name: detailData.name,
        idCardNo: detailData.idCardNo,
        sex: detailData.sex,
        age: detailData.age,
        birthday: detailData.birthday,
        phone: detailData.phone,
        address: detailData.address
      }
      if (detailData.familyList && detailData.familyList.length > 0) {
        familyList.value = detailData.familyList
      }
      configurationFormData.value = {
        startDate: detailData.startDate,
        endDate: detailData.endDate,
        nursingLevel: detailData.nursingLevel,
        bedNo: detailData.bedNo,
        deposit: detailData.deposit
      }
      transactFormData.value = {
        signDate: detailData.signDate,
        thirdPartyContact: detailData.thirdPartyContact,
        thirdPartyPhone: detailData.thirdPartyPhone,
        contractName: detailData.contractName
      }
    }
  })
}

/** 初始化 */
function init() {
  const id = route.query.id
  if (id && type.value !== 'add') {
    getDetail(id)
  }
}

init()
</script>

<style lang="scss" scoped>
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

.mb20 {
  margin-bottom: 20px;
}
</style>
