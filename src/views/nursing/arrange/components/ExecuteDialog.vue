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
        <el-upload
          class="image-uploader"
          action=""
          :auto-upload="false"
          :show-file-list="false"
          :on-change="handleImageChange"
          accept="image/*"
          :limit="1"
        >
          <img v-if="formData.taskImage" :src="formData.taskImage" class="uploaded-image" />
          <el-icon v-else class="uploader-icon"><Plus /></el-icon>
        </el-upload>
        <span class="upload-tip">支持jpg/png格式，不超过2MB</span>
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

function handleImageChange(file) {
  if (file.size > 2 * 1024 * 1024) {
    emit('close')
    // 这里用 proxy 需要在父组件注入，简化处理
    return
  }
  const reader = new FileReader()
  reader.onload = (e) => {
    formData.taskImage = e.target.result
  }
  reader.readAsDataURL(file.raw)
}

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

<style lang="scss" scoped>
.image-uploader {
  :deep(.el-upload) {
    border: 1px dashed #d9d9d9;
    border-radius: 6px;
    cursor: pointer;
    position: relative;
    overflow: hidden;
    transition: all 0.3s;

    &:hover {
      border-color: #409eff;
    }
  }

  .uploaded-image {
    width: 120px;
    height: 120px;
    display: block;
    object-fit: cover;
  }

  .uploader-icon {
    font-size: 28px;
    color: #8c939d;
    width: 120px;
    height: 120px;
    text-align: center;
    line-height: 120px;
  }
}

.upload-tip {
  display: block;
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}
</style>
