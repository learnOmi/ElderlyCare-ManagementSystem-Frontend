<template>
  <el-dialog
    title="新增执行记录"
    :model-value="visible"
    @update:model-value="$emit('update:visible', false)"
    @close="handleClose"
    width="550px"
    append-to-body
  >
    <el-form ref="formRef" :model="formData" :rules="rules" label-width="100px">
      <el-form-item label="执行时间" prop="estimatedServerTime">
        <el-date-picker
          v-model="formData.estimatedServerTime"
          type="datetime"
          placeholder="请选择执行时间"
          format="YYYY-MM-DD HH:mm:ss"
          value-format="YYYY-MM-DD HH:mm:ss"
        />
      </el-form-item>
      <el-form-item label="执行图片" prop="taskImage">
        <ImageUpload
          v-model="formData.taskImage"
          :limit="1"
          :fileSize="2"
          :fileType="['jpg', 'jpeg', 'png']"
        />
      </el-form-item>
      <el-form-item label="执行记录" prop="mark">
        <el-input
          v-model="formData.mark"
          type="textarea"
          placeholder="请输入执行记录"
          show-word-limit
          :maxlength="100"
          :rows="3"
          resize="none"
        />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button type="primary" @click="handleSubmit">确 定</el-button>
      <el-button @click="handleClose">取 消</el-button>
    </template>
  </el-dialog>
</template>

<script setup name="ExecuteDialog">
import { ref, reactive, watch, nextTick } from 'vue'
import dayjs from 'dayjs'
import ImageUpload from '@/components/ImageUpload'

const props = defineProps({
  visible: { type: Boolean, default: false }
})

const emit = defineEmits(['close', 'submit', 'update:visible'])

const formRef = ref(null)

const formData = reactive({
  estimatedServerTime: '',
  taskImage: '',
  mark: ''
})

const rules = {
  estimatedServerTime: [
    { required: true, message: '执行时间为空，请选择执行时间', trigger: 'blur' }
  ],
  taskImage: [
    { required: true, message: '请上传执行图片', trigger: 'change' }
  ],
  mark: [
    { required: true, message: '执行记录为空，请输入执行记录', trigger: 'blur' }
  ]
}

watch(() => props.visible, (val) => {
  if (val) {
    formData.estimatedServerTime = dayjs().format('YYYY-MM-DD HH:mm:ss')
    formData.taskImage = ''
    formData.mark = ''
    nextTick(() => {
      formRef.value?.resetFields()
    })
  }
})

function handleSubmit() {
  formRef.value.validate((valid) => {
    if (valid) {
      emit('submit', { ...formData })
      handleClear()
    }
  })
}

function handleClear() {
  formData.estimatedServerTime = ''
  formData.taskImage = ''
  formData.mark = ''
  formRef.value?.resetFields()
}

function handleClose() {
  handleClear()
  emit('close')
}

defineExpose({ handleClear })
</script>
