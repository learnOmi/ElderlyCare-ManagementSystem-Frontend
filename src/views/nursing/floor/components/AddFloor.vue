<template>
  <el-dialog width="500px" append-to-body :title="title + '楼层'" :model-value="visible" @update:model-value="$emit('update:visible', false)" @close="handleClose">
    <el-form ref="formRef" :model="formData" :rules="rules" label-width="100px">
      <el-form-item label="楼层名称" prop="name">
        <el-input v-model="formData.name" placeholder="请输入楼层名称" maxlength="20" />
      </el-form-item>
      <el-form-item label="排序" prop="sort">
        <el-input-number v-model="formData.sort" :min="1" :max="99999999" style="width: 100%" />
      </el-form-item>
    </el-form>
    <template #footer>
      <el-button v-if="formData.id" type="danger" plain @click="handleDelete">删 除</el-button>
      <el-button @click="handleClose">取 消</el-button>
      <el-button type="primary" @click="handleSubmit">确 定</el-button>
    </template>
  </el-dialog>
</template>

<script setup name="AddFloor">
import { ref, reactive, watch, computed, nextTick, getCurrentInstance } from 'vue'

const { proxy } = getCurrentInstance()

const props = defineProps({
  visible: { type: Boolean, default: false },
  data: { type: Object, default: () => ({}) },
  title: { type: String, default: '新增' }
})

const emit = defineEmits(['close', 'add', 'edit', 'delete', 'update:visible'])

const formRef = ref(null)

const formData = reactive({
  id: null,
  name: null,
  sort: 1
})

const rules = {
  name: [
    { required: true, message: '楼层名称为空，请输入楼层名称', trigger: 'blur' }
  ],
  sort: [
    { required: true, message: '排序为空，请输入排序', trigger: 'blur' }
  ]
}

const title = computed(() => props.title)

watch(() => props.visible, (val) => {
  if (val) {
    formData.id = null
    formData.name = null
    formData.sort = 1
    nextTick(() => {
      formRef.value?.resetFields()
    })
  }
})

watch(() => props.data, (val) => {
  if (val && val.id) {
    formData.id = val.id
    formData.name = val.name
    formData.sort = val.sort
  }
}, { immediate: true })

function handleSubmit() {
  formRef.value.validate((valid) => {
    if (valid) {
      if (props.title === '新增') {
        emit('add', { ...formData })
      } else {
        emit('edit', { ...formData })
      }
    }
  })
}

function handleDelete() {
  emit('delete', formData.id)
}

function handleClose() {
  formData.id = null
  formData.name = null
  formData.sort = 1
  formRef.value?.resetFields()
  emit('close')
}

defineExpose({ handleClear: handleClose })
</script>
