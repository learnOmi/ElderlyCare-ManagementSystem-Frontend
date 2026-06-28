<template>
  <div ref="chartRef" class="health-chart"></div>
</template>

<script setup>
import { ref, watch, onMounted, nextTick } from 'vue'
import * as echarts from 'echarts'

const props = defineProps({
  systemScore: {
    type: Object,
    default: () => ({})
  }
})

const chartRef = ref(null)

const setOption = () => {
  if (!chartRef.value) return
  const chart = echarts.init(chartRef.value)

  const score = props.systemScore || {}
  const arr = [
    score.digestiveSystem || 0,
    score.breathingSystem || 0,
    score.senseSystem || 0,
    score.motionSystem || 0,
    score.urinarySystem || 0,
    score.circulatorySystem || 0,
    score.immuneSystem || 0,
    score.endocrineSystem || 0
  ]

  const indicators = [
    { name: '消化系统', max: 100 },
    { name: '呼吸系统', max: 100 },
    { name: '感官系统', max: 100 },
    { name: '运动系统', max: 100 },
    { name: '泌尿系统', max: 100 },
    { name: '循环系统', max: 100 },
    { name: '免疫系统', max: 100 },
    { name: '内分泌系统', max: 100 }
  ]

  const avg = Math.round(arr.reduce((a, b) => a + b, 0) / arr.length)

  chart.setOption({
    title: {
      text: '不同系统健康指数分布',
      left: 'center',
      textStyle: { fontSize: 14 }
    },
    radar: {
      shape: 'circle',
      splitNumber: 4,
      axisLine: {
        lineStyle: { color: 'rgba(131,141,158,.1)' }
      },
      indicator: indicators,
      radius: '65%',
      axisName: {
        color: '#333',
        lineHeight: 18,
        textAlign: 'center',
        padding: [-5, 0],
        formatter: (value, o) => `{a|${o.value}分}\n{b|${value}}`,
        rich: {
          a: { textAlign: 'center' },
          b: { fontSize: 12, lineHeight: 18, textAlign: 'center' }
        }
      },
      splitArea: { show: false },
      splitLine: {
        lineStyle: { width: 1, type: 'dashed', color: '#d9d9d9' }
      }
    },
    series: [{
      type: 'radar',
      symbol: 'circle',
      symbolSize: 6,
      data: [{
        value: arr,
        name: '健康指数',
        itemStyle: { color: '#409eff' },
        areaStyle: { color: 'rgba(64,158,255,0.3)' }
      }]
    }],
    graphic: {
      type: 'text',
      left: 'center',
      top: 'center',
      z: 100,
      style: {
        text: avg + '分',
        textAlign: 'center',
        fill: '#303133',
        fontSize: 24,
        fontWeight: 'bold'
      }
    }
  })
}

watch(() => props.systemScore, () => {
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
