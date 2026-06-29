<template>
  <div class="app-container">
    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true" v-show="showSearch" label-width="80px">
      <el-form-item label="老人姓名" prop="elderName">
        <el-input
          v-model="queryParams.elderName"
          placeholder="请输入老人姓名"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="身份证号" prop="idCard">
        <el-input
          v-model="queryParams.idCard"
          placeholder="请输入身份证号"
          clearable
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="入住情况" prop="admissionStatus">
        <el-select v-model="queryParams.admissionStatus" placeholder="请选择" clearable>
          <el-option label="已入住" :value="0" />
          <el-option label="未入住" :value="1" />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button type="primary" icon="Search" @click="handleQuery">搜索</el-button>
        <el-button icon="Refresh" @click="resetQuery">重置</el-button>
      </el-form-item>
    </el-form>

    <!-- 操作按钮 -->
    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button
          type="primary"
          plain
          icon="Upload"
          @click="handleUpload"
        >上传体检报告</el-button>
      </el-col>
    </el-row>

    <!-- 数据表格 -->
    <el-table v-loading="loading" :data="assessmentList">
      <el-table-column label="序号" type="index" align="center" width="55" />
      <el-table-column label="老人姓名" align="center" prop="elderName" width="150" />
      <el-table-column label="身份证号" align="center" prop="idCard" width="200">
        <template #default="scope">
          <span>{{ maskIdCard(scope.row.idCard) }}</span>
        </template>
      </el-table-column>
      <el-table-column label="健康评分" align="center" prop="healthScore" width="100" />
      <el-table-column label="建议入住" align="center" prop="suggestionForAdmission" width="100">
        <template #default="scope">
          <el-tag :type="scope.row.suggestionForAdmission === 0 ? 'success' : 'danger'" size="small">
            {{ scope.row.suggestionForAdmission === 0 ? '建议' : '不建议' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="推荐护理等级" align="center" prop="nursingLevelName" width="150" />
      <el-table-column label="入住情况" align="center" prop="admissionStatus" width="100">
        <template #default="scope">
          <el-tag :type="scope.row.admissionStatus === 0 ? 'success' : 'info'" size="small">
            {{ scope.row.admissionStatus === 0 ? '已入住' : '未入住' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="总检日期" align="center" prop="totalCheckDate" width="180" />
      <el-table-column label="评估时间" align="center" prop="assessmentTime" width="180">
        <template #default="scope">
          <span>{{ parseTime(scope.row.assessmentTime, '{y}-{m}-{d}') }}</span>
        </template>
      </el-table-column>
      <el-table-column label="操作" align="center" width="100">
        <template #default="scope">
          <el-button link type="primary" icon="ZoomIn" @click="handleView(scope.row)">查看</el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 分页 -->
    <pagination
      v-show="total > 0"
      :total="total"
      v-model:page="queryParams.pageNum"
      v-model:limit="queryParams.pageSize"
      @pagination="getList"
    />

    <!-- 上传体检报告弹窗 -->
    <el-dialog
      title="上传体检报告"
      v-model="open"
      @close="handleDialogClose"
      width="600px"
      append-to-body
    >
      <el-form ref="formRef" :model="form" :rules="rules" label-width="120px">
        <el-form-item label="老人姓名" prop="elderName">
          <el-input
            v-model="form.elderName"
            maxlength="20"
            show-word-limit
            placeholder="请输入老人姓名"
          />
        </el-form-item>
        <el-form-item label="老人身份证号" prop="idCard">
          <el-input
            v-model="form.idCard"
            maxlength="18"
            show-word-limit
            placeholder="请输入身份证号"
          />
        </el-form-item>
        <el-form-item label="体检单位" prop="physicalExamInstitution">
          <el-input
            v-model="form.physicalExamInstitution"
            maxlength="50"
            placeholder="请输入体检机构"
          />
        </el-form-item>
        <el-form-item label="体检报告" prop="physicalReportUrl">
          <el-upload
            ref="pdfUpload"
            :action="pdfUploadUrl"
            :headers="uploadHeaders"
            :data="uploadData"
            accept=".pdf"
            :limit="1"
            :auto-upload="true"
            :on-success="handleUploadSuccess"
            :on-remove="handleUploadRemove"
            :before-upload="beforePdfUpload"
          >
            <el-button size="small" type="primary">点击上传</el-button>
            <template #tip>
              <div class="el-upload__tip">仅支持PDF格式，大小不超过60MB</div>
            </template>
          </el-upload>
        </el-form-item>
        <div v-if="aiLoading" class="ai-loading-overlay">
          <div class="ai-loading-spinner">
            <div class="spinner-ring big"></div>
            <div class="spinner-ring small"></div>
            <div class="spinner-text">
              <p class="text">AI</p>
              <p>分析中...</p>
            </div>
          </div>
        </div>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="submitForm">确 定</el-button>
          <el-button @click="handleDialogClose">取 消</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup name="HealthAssessment">
import { ref, reactive, toRefs, getCurrentInstance, onMounted } from 'vue'
import {
  listHealthAssessment,
  getHealthAssessment,
  addHealthAssessment
} from '@/api/nursing/healthAssessment'
import { getToken } from '@/utils/auth'
import { maskIdCard } from '@/utils/validate'

const { proxy } = getCurrentInstance()

// ---------- 数据 ----------
const assessmentList = ref([])
const open = ref(false)
const loading = ref(true)
const showSearch = ref(true)
const total = ref(0)

// 上传
const pdfUploadUrl = ref(import.meta.env.VITE_APP_BASE_API + '/nursing/healthAssessment/upload')
const uploadHeaders = ref({ Authorization: 'Bearer ' + getToken() })
const uploadData = ref({})
const aiLoading = ref(false)

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
    elderName: null,
    idCard: null,
    admissionStatus: null
  },
  rules: {
    elderName: [
      { required: true, message: '请输入老人姓名', trigger: 'blur' }
    ],
    idCard: [
      { required: true, message: '请输入老人身份证号', trigger: 'blur' },
      { validator: validateIdCard, trigger: 'blur' }
    ],
    physicalExamInstitution: [
      { required: true, message: '请输入体检单位', trigger: 'blur' }
    ],
    physicalReportUrl: [
      { required: true, message: '请上传体检报告', trigger: 'change' }
    ]
  }
})

const { queryParams, form, rules } = toRefs(data)

// ---------- 身份证校验 ----------
function validateIdCard(rule, value, callback) {
  if (value && !/^\d{17}[\dXx]|\d{15}$/.test(value)) {
    callback(new Error('身份证格式错误，请重新输入'))
  } else {
    callback()
  }
}

// ---------- 查询 ----------
function getList() {
  loading.value = true
  listHealthAssessment(queryParams.value).then(response => {
    assessmentList.value = response.rows || []
    total.value = response.total || 0
    loading.value = false
  }).catch(() => {
    loading.value = false
  })
}

// ---------- 表单操作 ----------
function handleQuery() {
  queryParams.value.pageNum = 1
  getList()
}

function resetQuery() {
  proxy.resetForm('queryRef')
  handleQuery()
}

function handleView(row) {
  proxy.$router.push({
    path: '/nursing/healthAssessment/details',
    query: { id: row.id }
  })
}

function handleUpload() {
  form.value = {
    elderName: null,
    idCard: null,
    physicalExamInstitution: null,
    physicalReportUrl: null
  }
  uploadData.value = {}
  open.value = true
  aiLoading.value = false
}

function handleDialogClose() {
  open.value = false
  aiLoading.value = false
  proxy.resetForm('formRef')
}

// ---------- 上传处理 ----------
function beforePdfUpload(file) {
  const isLt = file.size / 1024 / 1024 < 60
  if (!isLt) {
    proxy.$modal.msgError('文件大小超过60MB，请重新上传！')
    return false
  }
  if (file.type !== 'application/pdf') {
    proxy.$modal.msgError('只能上传PDF格式的文件')
    return false
  }
  return true
}

function handleUploadSuccess(res, file) {
  if (res.code === 200) {
    form.value.physicalReportUrl = res.url
  }
}

function handleUploadRemove() {
  form.value.physicalReportUrl = ''
}

function submitForm() {
  proxy.$refs['formRef'].validate(async (valid) => {
    if (!valid) return
    aiLoading.value = true
    uploadData.value.idCardNo = form.value.idCard
    try {
      const res = await addHealthAssessment({ ...form.value })
      if (res.code === 200) {
        proxy.$modal.msgSuccess('操作成功')
        open.value = false
        // 跳转到详情页
        proxy.$router.push({
          path: '/nursing/healthAssessment/details',
          query: { id: res.data }
        })
      }
    } finally {
      aiLoading.value = false
    }
  })
}

// ---------- 初始化 ----------
onMounted(() => {
  getList()
})
</script>

<style lang="scss" scoped>
.ai-loading-overlay {
  position: absolute;
  width: 100%;
  height: 80%;
  top: 0;
  left: 0;
  background: rgba(255, 255, 255, 0.85);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 10;

  .ai-loading-spinner {
    position: relative;
    width: 200px;
    height: 200px;

    .spinner-ring {
      position: absolute;
      width: 100%;
      height: 100%;
      border-radius: 50%;
    }

    .big {
      border: 4px solid transparent;
      border-top-color: #409eff;
      animation: spin 3s linear infinite;
    }

    .small {
      border: 4px solid transparent;
      border-top-color: #67c23a;
      animation: spin 2s linear infinite reverse;
    }

    .spinner-text {
      position: absolute;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      text-align: center;
      color: #409eff;
      line-height: 1.5;

      .text {
        font-size: 32px;
        font-weight: 600;
        margin: 0;
      }
    }
  }
}

@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}
</style>
