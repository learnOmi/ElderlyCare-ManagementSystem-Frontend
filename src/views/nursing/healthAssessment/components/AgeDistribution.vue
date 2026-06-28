<template>
  <div ref="chartRef" class="health-chart"></div>
</template>

<script setup>
import { ref, watch, onMounted, nextTick } from 'vue'
import * as echarts from 'echarts'

const props = defineProps({
  baseData: {
    type: Object,
    default: () => ({})
  }
})

const chartRef = ref(null)

const setOption = () => {
  if (!chartRef.value) return
  const chart = echarts.init(chartRef.value)

  const age = props.baseData.age || 60
  const healthScore = props.baseData.healthScore || 80

  // 年龄段划分
  let ageGroup
  if (age <= 55) ageGroup = '50岁-'
  else if (age <= 65) ageGroup = '60岁'
  else if (age <= 75) ageGroup = '70岁'
  else if (age <= 85) ageGroup = '80岁'
  else ageGroup = '90岁+'

  const ageLabels = ['50岁-', '60岁', '70岁', '80岁', '90岁+']
  const ageIndex = ageLabels.indexOf(ageGroup)

  // 模拟各年龄段健康指数分布数据
  const rawData = [
    [50, 45, 40, 35, 30],
    [20, 25, 25, 25, 20],
    [15, 15, 20, 20, 20],
    [10, 10, 10, 15, 20],
    [5, 5, 5, 5, 10]
  ]

  const totalData = []
  for (let i = 0; i < rawData[0].length; i++) {
    let sum = 0
    for (let j = 0; j < rawData.length; j++) {
      sum += rawData[j][i]
    }
    totalData.push(sum)
  }

  const series = ['健康', '提示', '风险', '危险', '严重危险'].map((name, sid) => ({
    name,
    type: 'barStack',
    stack: 'total',
    barWidth: '40%',
    label: { show: false },
    data: rawData[sid].map((d, did) =>
      totalData[did] <= 0 ? 0 : Math.round(d / totalData[did] * 100) / 100
    ),
    markPoint: sid === ageIndex ? {
      data: [{
        type: 'max',
        name: '当前',
        coord: [ageGroup, healthScore / 100],
        label: { show: true, position: 'top' },
        itemStyle: { color: '#8e0606' }
      }]
    } : {}
  }))

  chart.setOption({
    title: {
      text: '不同年龄人群健康指数分布',
      left: 'center',
      textStyle: { fontSize: 14 }
    },
    color: ['#57c227', '#fbcf00', '#fea102', '#fe464d', '#537cfe'],
    tooltip: {
      trigger: 'axis',
      axisPointer: { type: 'shadow' }
    },
    legend: {
      bottom: 0,
      selectedMode: false
    },
    grid: { left: 80, right: 40, top: 40, bottom: 50 },
    xAxis: {
      type: 'category',
      data: ageLabels
    },
    yAxis: {
      type: 'value',
      axisLabel: { formatter: '{value}' }
    },
    series
  })
}

watch(() => props.baseData, () => {
  nextTick(setOption)
}, { deep: true })

onMounted(() => {
  nextTick(setOption)
})
</script>

<style lang="scss" scoped>
.health-chart {
  width: 100%;
  height: 350px;
}
</style>
