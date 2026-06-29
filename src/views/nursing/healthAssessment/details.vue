<template>
  <div class="app-container health-details">
    <!-- 基本信息 -->
    <el-card header="基本信息" class="section-card">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="老人姓名">{{ detail.elderName || '--' }}</el-descriptions-item>
        <el-descriptions-item label="身份证号">{{ detail.idCard ? maskIdCard(detail.idCard) : '--' }}</el-descriptions-item>
        <el-descriptions-item label="出生日期">{{ detail.birthDate || '--' }}</el-descriptions-item>
        <el-descriptions-item label="年龄">{{ detail.age || '--' }}</el-descriptions-item>
        <el-descriptions-item label="性别">
          {{ detail.gender === 0 ? '男' : detail.gender === 1 ? '女' : '--' }}
        </el-descriptions-item>
        <el-descriptions-item label="体检机构">{{ detail.physicalExamInstitution || '--' }}</el-descriptions-item>
        <el-descriptions-item label="总检日期">{{ detail.totalCheckDate || '--' }}</el-descriptions-item>
        <el-descriptions-item label="体检报告" v-if="detail.physicalReportUrl">
          <a :href="detail.physicalReportUrl" target="_blank">{{ detail.elderName }}的体检报告.pdf</a>
        </el-descriptions-item>
      </el-descriptions>
    </el-card>

    <!-- 体检总结 -->
    <el-card header="体检总结" class="section-card">
      <el-descriptions :column="2" border>
        <el-descriptions-item label="健康评分">
          <el-rate :model-value="detail.healthScore / 20" disabled show-score text-position="right" />
        </el-descriptions-item>
        <el-descriptions-item label="风险等级">{{ detail.riskLevel || '--' }}</el-descriptions-item>
        <el-descriptions-item label="建议入住">
          <el-tag :type="detail.suggestionForAdmission === 0 ? 'success' : 'danger'" size="small">
            {{ detail.suggestionForAdmission === 0 ? '建议' : '不建议' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="推荐护理等级">{{ detail.nursingLevelName || '--' }}</el-descriptions-item>
        <el-descriptions-item label="入住情况">
          <el-tag :type="detail.admissionStatus === 0 ? 'success' : 'info'" size="small">
            {{ detail.admissionStatus === 0 ? '已入住' : '未入住' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="评估时间">{{ detail.assessmentTime || '--' }}</el-descriptions-item>
        <el-descriptions-item label="报告总结" :span="2">{{ detail.reportSummary || '--' }}</el-descriptions-item>
      </el-descriptions>
    </el-card>

    <!-- 疾病风险 -->
    <el-card header="疾病风险" class="section-card">
      <div class="chart-row">
        <!-- 不同年龄人群健康指数分布 -->
        <div class="chart-wrapper">
          <AgeDistribution :base-data="detail" />
        </div>
        <!-- 不同系统健康指数分布 -->
        <div class="chart-wrapper">
          <SystemDistribution :system-score="systemScore" />
        </div>
      </div>
    </el-card>

    <!-- 异常分析 -->
    <el-card header="异常分析" class="section-card">
      <el-table :data="abnormalList" border size="default">
        <el-table-column type="expand">
          <template #default="props">
            <div class="expand-content">
              <p><strong>异常解读：</strong>{{ props.row.interpret || '--' }}</p>
              <p><strong>AI建议：</strong>{{ props.row.advice || '--' }}</p>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="结论" prop="conclusion" width="150" />
        <el-table-column label="项目名称" prop="examinationItem" width="200" />
        <el-table-column label="检查结果" prop="result" />
        <el-table-column label="参考值" prop="referenceValue" width="150" />
        <el-table-column label="单位" prop="unit" width="100" />
      </el-table>
      <el-empty v-if="!abnormalList.length" description="暂无异常数据" />
    </el-card>

    <div class="back-btn">
      <el-button @click="handleBack">返回</el-button>
    </div>
  </div>
</template>

<script setup name="HealthAssessmentDetails">
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { getHealthAssessment } from '@/api/nursing/healthAssessment'
import { maskIdCard } from '@/utils/validate'
import AgeDistribution from './components/AgeDistribution.vue'
import SystemDistribution from './components/SystemDistribution.vue'

const route = useRoute()
const router = useRouter()
const detail = ref({})
const abnormalList = ref([])
const systemScore = ref({})

function getDetail() {
  const id = route.query.id
  if (id) {
    getHealthAssessment(id).then(res => {
      detail.value = res.data || {}
      // 解析 JSON 字段
      try {
        abnormalList.value = JSON.parse(detail.value.abnormalAnalysis || '[]')
      } catch {
        abnormalList.value = []
      }
      try {
        systemScore.value = JSON.parse(detail.value.systemScore || '{}')
      } catch {
        systemScore.value = {}
      }
    })
  }
}

function handleBack() {
  router.back()
}

onMounted(() => {
  getDetail()
})
</script>

<style lang="scss" scoped>
.health-details {
  .section-card {
    margin-bottom: 16px;
  }

  .chart-row {
    display: flex;
    gap: 24px;
    flex-wrap: wrap;
  }

  .chart-wrapper {
    flex: 1;
    min-width: 400px;
    height: 400px;
  }

  .expand-content {
    padding: 12px 20px;
    background: #fafafa;

    p {
      margin: 8px 0;
      line-height: 1.6;
    }
  }

  .back-btn {
    margin-top: 16px;
    text-align: center;
  }
}
</style>
