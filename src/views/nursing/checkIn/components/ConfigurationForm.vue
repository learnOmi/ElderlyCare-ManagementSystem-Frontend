<template>
  <el-form ref="formRef" :model="formData" :rules="rules" label-width="100px">
    <el-row :gutter="20">
      <el-col :span="8">
        <el-form-item label="入住开始时间" prop="startDate">
          <el-date-picker
            v-model="formData.startDate"
            type="date"
            value-format="YYYY-MM-DD"
            placeholder="请选择入住开始时间"
            :disabled="isReadonly"
            style="width: 100%"
            @change="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="入住结束时间" prop="endDate">
          <el-date-picker
            v-model="formData.endDate"
            type="date"
            value-format="YYYY-MM-DD"
            placeholder="请选择入住结束时间"
            :disabled="isReadonly"
            style="width: 100%"
            @change="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="护理等级" prop="nursingLevel">
          <el-select
            v-model="formData.nursingLevel"
            placeholder="请选择护理等级"
            :disabled="isReadonly"
            style="width: 100%"
            @change="handleChange"
          >
            <el-option
              v-for="item in nursingLevelOptions"
              :key="item.value"
              :label="item.label"
              :value="item.value"
            />
          </el-select>
        </el-form-item>
      </el-col>
    </el-row>
    <el-row :gutter="20">
      <el-col :span="8">
        <el-form-item label="床位号" prop="bedNo">
          <el-input
            v-model="formData.bedNo"
            placeholder="请输入床位号"
            :disabled="isReadonly"
            @input="handleChange"
          />
        </el-form-item>
      </el-col>
      <el-col :span="8">
        <el-form-item label="押金" prop="deposit">
          <el-input-number
            v-model="formData.deposit"
            :min="0"
            :precision="2"
            :disabled="isReadonly"
            style="width: 100%"
            @change="handleChange"
          />
        </el-form-item>
      </el-col>
    </el-row>
  </el-form>
</template>

<script setup name="ConfigurationForm">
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

const nursingLevelOptions = [
  { label: '自理', value: '0' },
  { label: '半自理', value: '1' },
  { label: '全护理', value: '2' },
  { label: '特护', value: '3' }
]

const rules = {
  startDate: [
    { required: true, message: '请选择入住开始时间', trigger: 'change' }
  ],
  endDate: [
    { required: true, message: '请选择入住结束时间', trigger: 'change' }
  ],
  nursingLevel: [
    { required: true, message: '请选择护理等级', trigger: 'change' }
  ],
  bedNo: [
    { required: true, message: '请输入床位号', trigger: 'blur' }
  ],
  deposit: [
    { required: true, message: '请输入押金', trigger: 'blur' }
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
  formRef,
  nursingLevelOptions
})
</script>
