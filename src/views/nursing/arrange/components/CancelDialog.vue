<template>
  <el-dialog
    title="填写取消原因"
    :model-value="visible"
    @update:model-value="$emit('update:visible', false)"
    @close="handleClose"
    width="500px"
    append-to-body
  >
    <el-form ref="formRef" :model="formData" :rules="rules" label-width="100px">
      <el-form-item label="取消原因" prop="reason">
        <el-input
          v-model="formData.reason"
          type="textarea"
          placeholder="请输入取消原因"
          show-word-limit
          :maxlength="100"
          :rows="4"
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

<script setup name="CancelDialog">
import { ref, reactive, watch, nextTick } from 'vue'

const props = defineProps({
  visible: { type: Boolean, default: false }
})

const emit = defineEmits(['close', 'submit', 'update:visible'])

const formRef = ref(null)

const formData = reactive({
  reason: ''
})

const rules = {
  reason: [
    { required: true, message: '取消原因为空，请输入取消原因', trigger: 'blur' }
  ]
}

watch(() => props.visible, (val) => {
  if (val) {
    formData.reason = ''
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
  formData.reason = ''
  formRef.value?.resetFields()
}

function handleClose() {
  handleClear()
  emit('close')
}

defineExpose({ handleClear })
</script>
