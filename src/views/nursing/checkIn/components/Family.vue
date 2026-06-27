<template>
  <el-form ref="formRef" :model="formData" label-width="140px" class="family-form">
    <div v-for="(item, index) in familyList" :key="index" class="family-item">
      <el-divider v-if="index > 0">{{ `家属${index + 1}` }}</el-divider>
      <el-form-item label="姓名" :prop="`familyList.${index}.name`">
        <el-input
          v-model="item.name"
          placeholder="请输入姓名"
          :disabled="isReadonly"
          @input="handleChange"
        />
      </el-form-item>
      <el-form-item label="关系" :prop="`familyList.${index}.relation`">
        <el-select
          v-model="item.relation"
          placeholder="请选择关系"
          :disabled="isReadonly"
          @change="handleChange"
        >
          <el-option
            v-for="option in relationOptions"
            :key="option.value"
            :label="option.label"
            :value="option.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item label="联系电话" :prop="`familyList.${index}.phone`">
        <el-input
          v-model="item.phone"
          placeholder="请输入联系电话"
          :disabled="isReadonly"
          @input="handleChange"
        />
      </el-form-item>
      <el-form-item label="紧急联系人">
        <el-checkbox
          v-model="item.isEmergency"
          :disabled="isReadonly || (familyList.length === 1 && index === 0)"
          @change="handleEmergencyChange(index)"
        >
          设为紧急联系人
        </el-checkbox>
        <el-button
          v-if="!isReadonly && familyList.length > 1"
          link
          type="danger"
          icon="Delete"
          @click="removeFamily(index)"
        >
          删除
        </el-button>
      </el-form-item>
    </div>
    <el-button
      v-if="!isReadonly"
      type="primary"
      plain
      icon="Plus"
      @click="addFamily"
    >
      添加家属
    </el-button>
  </el-form>
</template>

<script setup name="Family">
import { ref, reactive, computed, defineProps, defineEmits } from 'vue'

const props = defineProps({
  type: {
    type: String,
    default: 'add',
    validator: (value) => ['add', 'edit', 'read'].includes(value)
  },
  familyList: {
    type: Array,
    default: () => []
  }
})

const emit = defineEmits(['setFamily'])

const formRef = ref(null)

const isReadonly = computed(() => props.type === 'read')

const relationOptions = [
  { label: '配偶', value: '0' },
  { label: '子女', value: '1' },
  { label: '兄弟姐妹', value: '2' },
  { label: '其他', value: '3' }
]

const formData = reactive({
  familyList: props.familyList
})

function addFamily() {
  props.familyList.push({
    name: null,
    relation: null,
    phone: null,
    isEmergency: false
  })
  emit('setFamily', props.familyList)
}

function removeFamily(index) {
  props.familyList.splice(index, 1)
  emit('setFamily', props.familyList)
}

function handleEmergencyChange(currentIndex) {
  if (props.familyList[currentIndex].isEmergency) {
    props.familyList.forEach((item, index) => {
      if (index !== currentIndex) {
        item.isEmergency = false
      }
    })
  }
  emit('setFamily', props.familyList)
}

function handleChange() {
  emit('setFamily', props.familyList)
}

function validateForm() {
  return formRef.value.validate()
}

function resetForm() {
  formRef.value?.resetFields()
}

defineExpose({
  validateForm,
  resetForm,
  formRef
})
</script>

<style lang="scss" scoped>
.family-form {
  max-width: 600px;
  margin: 0 auto;
}

.family-item {
  margin-bottom: 10px;
}
</style>
