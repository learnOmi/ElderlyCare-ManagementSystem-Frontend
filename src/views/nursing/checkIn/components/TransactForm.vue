<template>
  <el-form ref="formRef" :model="formData" :rules="rules" label-width="120px">
    <el-row :gutter="20">
      <el-col :span="8">
        <el-form-item label="签约日期" prop="signDate">
          <el-date-picker
            v-model="formData.signDate"
            type="date"
            value-format="YYYY-MM-DD"
            placeholder="请选择签约日期"
            :disabled="isReadonly"
            style="width: 100%"
            @change="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="第三方联系人" prop="thirdPartyContact">
          <el-input
            v-model="formData.thirdPartyContact"
            placeholder="请输入第三方联系人"
            :disabled="isReadonly"
            @input="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="第三方联系电话" prop="thirdPartyPhone">
          <el-input
            v-model="formData.thirdPartyPhone"
            placeholder="请输入第三方联系电话"
            :disabled="isReadonly"
            @input="handleChange"
          />
        </el-form-item>
      </el-col>
    </el-row>
    <el-form-item label="合同名称" prop="contractName">
      <el-input
        v-model="formData.contractName"
        placeholder="请输入合同名称"
        :disabled="isReadonly"
        @input="handleChange"
      />
    </el-form-item>
  </el-form>
</template>

<script setup name="TransactForm">
import { ref, reactive, computed, watch, defineProps, defineEmits } from 'vue'

const props = defineProps({
  type: {
    type: String,
    default: 'add',
    validator: (value) => ['add', 'edit', 'read'].includes(value)
  },
  formData: {
    type: Object,
    default: () => ({})
  }
})

const emit = defineEmits(['getFormData'])

const formRef = ref(null)

const isReadonly = computed(() => props.type === 'read')

const rules = {
  signDate: [
    { required: true, message: '请选择签约日期', trigger: 'change' }
  ],
  thirdPartyContact: [
    { required: true, message: '请输入第三方联系人', trigger: 'blur' }
  ],
  thirdPartyPhone: [
    { required: true, message: '请输入第三方联系电话', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '手机号格式不正确', trigger: 'blur' }
  ],
  contractName: [
    { required: true, message: '请输入合同名称', trigger: 'blur' }
  ]
}

function handleChange() {
  emit('getFormData', props.formData)
}

function validateForm() {
  return formRef.value.validate()
}

defineExpose({
  validateForm,
  formRef
})
</script>
