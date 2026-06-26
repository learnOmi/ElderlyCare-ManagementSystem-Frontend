<template>
  <el-form ref="formRef" :model="formData" :rules="rules" label-width="100px">
    <el-row :gutter="20">
      <el-col :span="8">
        <el-form-item label="姓名" prop="name">
          <el-input
            v-model="formData.name"
            placeholder="请输入姓名"
            :disabled="isReadonly"
            @input="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="身份证号" prop="idCardNo">
          <el-input
            v-model="formData.idCardNo"
            placeholder="请输入身份证号"
            :disabled="isReadonly"
            @input="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="性别" prop="sex">
          <el-radio-group v-model="formData.sex" :disabled="isReadonly" @change="handleChange">
            <el-radio label="0">男</el-radio>
            <el-radio label="1">女</el-radio>
          </el-radio-group>
        </el-form-item>
      </el-col>
    </el-row>
    <el-row :gutter="20">
      <el-col :span="8">
        <el-form-item label="年龄" prop="age">
          <el-input-number
            v-model="formData.age"
            :min="0"
            :max="150"
            :disabled="isReadonly"
            style="width: 100%"
            @change="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="出生日期" prop="birthday">
          <el-date-picker
            v-model="formData.birthday"
            type="date"
            value-format="YYYY-MM-DD"
            placeholder="请选择出生日期"
            :disabled="isReadonly"
            style="width: 100%"
            @change="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="联系电话" prop="phone">
          <el-input
            v-model="formData.phone"
            placeholder="请输入联系电话"
            :disabled="isReadonly"
            @input="handleChange"
          />
        </el-form-item>
      </el-col>
    </el-row>
    <el-form-item label="家庭住址" prop="address">
      <el-input
        v-model="formData.address"
        placeholder="请输入家庭住址"
        :disabled="isReadonly"
        @input="handleChange"
      />
    </el-form-item>
  </el-form>
</template>

<script setup name="ApplyForm">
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
  name: [
    { required: true, message: '姓名不能为空', trigger: 'blur' }
  ],
  idCardNo: [
    { required: true, message: '身份证号不能为空', trigger: 'blur' },
    { pattern: /(^\d{15}$)|(^\d{18}$)|(^\d{17}(\d|X|x)$)/, message: '身份证号格式不正确', trigger: 'blur' }
  ],
  sex: [
    { required: true, message: '请选择性别', trigger: 'change' }
  ],
  age: [
    { required: true, message: '请输入年龄', trigger: 'blur' }
  ],
  birthday: [
    { required: true, message: '请选择出生日期', trigger: 'change' }
  ],
  phone: [
    { required: true, message: '联系电话不能为空', trigger: 'blur' },
    { pattern: /^1[3-9]\d{9}$/, message: '手机号格式不正确', trigger: 'blur' }
  ],
  address: [
    { required: true, message: '家庭住址不能为空', trigger: 'blur' }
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
