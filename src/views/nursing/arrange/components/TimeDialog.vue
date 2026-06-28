<template>
  <el-dialog
    title="修改执行时间"
    :model-value="visible"
    @update:model-value="$emit('update:visible', false)"
    @close="handleClose"
    width="500px"
    append-to-body
  >
    <el-form ref="formRef" :model="formData" :rules="rules" label-width="120px">
      <el-form-item label="期望服务时间" prop="estimatedServerTime">
        <el-date-picker
          v-model="formData.estimatedServerTime"
          type="datetime"
          placeholder="请选择期望服务时间"
          format="YYYY-MM-DD HH:mm:ss"
          value-format="YYYY-MM-DD HH:mm:ss"
        />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button type="primary" @click="handleSubmit">确 定</el-button>
      <el-button @click="handleClose">取 消</el-button>
    </template>
  </el-dialog>
</template>

<script setup name="TimeDialog">
import { ref, reactive, watch, nextTick } from 'vue'
import dayjs from 'dayjs'

const props = defineProps({
  visible: { type: Boolean, default: false },
  timeData: { type: String, default: '' }
})

const emit = defineEmits(['close', 'submit', 'update:visible'])

const formRef = ref(null)

const formData = reactive({
  estimatedServerTime: ''
})

const rules = {
  estimatedServerTime: [
    { required: true, message: '期望服务时间为空，请选择时间', trigger: 'change' }
  ]
}

watch(() => props.visible, (val) => {
  if (val) {
    formData.estimatedServerTime = props.timeData || ''
    nextTick(() => {
      formRef.value?.resetFields()
    })
  }
})

function handleSubmit() {
  formRef.value.validate((valid) => {
    if (valid) {
      const time = formData.estimatedServerTime
        ? dayjs(formData.estimatedServerTime).format('YYYY-MM-DD HH:mm:ss')
        : ''
      emit('submit', { estimatedServerTime: time })
      handleClear()
    }
  })
}

function handleClear() {
  formData.estimatedServerTime = ''
  formRef.value?.resetFields()
}

function handleClose() {
  handleClear()
  emit('close')
}

defineExpose({ handleClear })
</script>
