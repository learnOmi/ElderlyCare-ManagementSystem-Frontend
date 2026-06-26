<template>
  <div class="dashboard-container">
    <!-- 欢迎区域 -->
    <el-card class="welcome-card" shadow="never">
      <div class="welcome-content">
        <div class="welcome-left">
          <h2 class="welcome-title">您好，{{ userName }}，欢迎回来 👋</h2>
          <p class="welcome-desc">今天是 {{ currentDate }}，祝您工作愉快！</p>
        </div>
        <div class="welcome-right">
          <div class="weather-item">
            <el-icon :size="28" class="weather-icon"><Sunny /></el-icon>
            <span class="weather-text">晴 26°C</span>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 顶部数据概览 -->
    <TopPanel />

    <!-- 中部图表 + 快捷入口 -->
    <MiddleChart />

    <!-- 底部排名 + 待办 -->
    <RankList />
  </div>
</template>

<script setup name="Dashboard">
import { computed } from 'vue'
import { Sunny } from '@element-plus/icons-vue'
import TopPanel from './components/TopPanel.vue'
import MiddleChart from './components/MiddleChart.vue'
import RankList from './components/RankList.vue'
import useUserStore from '@/store/modules/user'

// 用户信息
const userStore = useUserStore()
const userName = computed(() => userStore.name || '管理员')

// 当前日期
const currentDate = computed(() => {
  const now = new Date()
  const weekDays = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六']
  return `${now.getFullYear()}年${now.getMonth() + 1}月${now.getDate()}日 ${weekDays[now.getDay()]}`
})
</script>

<style lang="scss" scoped>
.dashboard-container {
  padding: 16px;

  .welcome-card {
    border-radius: 8px;
    margin-bottom: 16px;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    border: none;
    color: #fff;

    :deep(.el-card__body) {
      padding: 20px 24px;
    }

    .welcome-content {
      display: flex;
      justify-content: space-between;
      align-items: center;
    }

    .welcome-title {
      margin: 0 0 8px 0;
      font-size: 22px;
      font-weight: 600;
    }

    .welcome-desc {
      margin: 0;
      font-size: 14px;
      opacity: 0.85;
    }

    .welcome-right {
      .weather-item {
        display: flex;
        align-items: center;
        gap: 8px;
      }

      .weather-icon {
        color: #ffd700;
      }

      .weather-text {
        font-size: 16px;
        font-weight: 500;
      }
    }
  }
}
</style>
