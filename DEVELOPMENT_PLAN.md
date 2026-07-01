# 中州养老管理平台开发计划书

## 一、项目概述

### 1.1 项目背景
本项目基于 **RuoYi-Vue3 + Vite** 框架开发，目标是参考 `codeRef` 项目（Vue3智慧养老管理系统），在现有基础管理系统之上，逐步构建一套完整的**智慧养老管理云平台**。

### 1.2 现有技术栈
| 层级 | 技术 |
|------|------|
| 前端框架 | Vue 3 + Vite |
| UI组件库 | Element Plus |
| 状态管理 | Pinia |
| 路由 | Vue Router 4 |
| 图表库 | ECharts 5 |
| 后端框架 | Spring Boot |
| 权限控制 | RBAC + JWT |
| 代码生成 | Velocity 模板引擎 |

### 1.3 参考项目 (codeRef) 技术特点
- **组件化设计**：复杂页面拆分为多个子组件（如 dashboard 拆为 TopPanel、MiddleChart、RankList 等）
- **模块化架构**：按业务域划分 nursing（护理）、serve（服务）两大模块
- **字典系统**：使用 `proxy.useDict()` 统一管理字典数据
- **图表封装**：ECharts 按需引入，颜色主题支持动态切换
- **常量抽离**：配置项和常量单独存放（如 constants.js）

---

## 二、现状分析

### 2.1 当前已实现功能

```
 ElderlyCare（当前项目）
 ├── 首页 (index)                       —— 简单卡片式仪表盘
 ├── 客户管理 (client)
 │   └── 客户信息                       —— 基础CRUD
 ├── 预约管理 (appointment)
 │   └── 来访登记 (comeVisit)           —— 基础CRUD
 ├── 入退管理 (enterQuit)
 │   └── 退住管理 (quit)                —— 基础CRUD
 ├── 护理管理 (nursing)
 │   ├── 老人管理 (elder)               —— 列表 + 弹窗表单 + 详情页
 │   │   ├── index.vue                  —— 列表、搜索、CRUD弹窗
 │   │   └── details.vue                —— 只读详情
 │   ├── 入住管理 (checkIn)             —— 列表 + 4步详情表单
 │   │   ├── index.vue                  —— 列表页
 │   │   └── details.vue                —— 4步表单 + 只读详情
 │   │   └── components/                —— 4个子组件
 │   │       ├── ApplyForm.vue          —— 申请表单（单列居中）
 │   │       ├── Family.vue             —— 家属信息（单列居中）
 │   │       ├── ConfigurationForm.vue  —— 入住配置（单列居中）
 │   │       └── TransactForm.vue       —— 签约办理（单列居中）
 │   ├── 预约管理 (reservation)         —— 参观/探访预约
 │   │   └── index.vue                  —— 列表 + 弹窗表单
 │   ├── 护理等级 (nursinglevel)
 │   ├── 护理计划 (nursingplan)
 │   ├── 护理项目计划 (nursingprojectplan)
 │   └── 项目管理 (project)
 ├── 系统管理 (system)                   —— 完整功能
 ├── 监控管理 (monitor)                  —— 完整功能
 └── 工具管理 (tool)                     —— 完整功能
```

**已完成的核心基础设施**：
- `src/store/modules/nursing.js` — nursing 模块 Pinia Store，包含 13 种字典数据（性别、健康状态、入住状态、护理等级、家属关系、审核状态、预约状态、预约类型、床位状态、房间状态、计划状态、是否、护理角色）
- `src/utils/nursingDict.js` — 字典工具函数 `getDictLabel()`、`getDictTagType()`、`useNursingDict()`
- `src/utils/validate.js` — 表单校验工具（含 `isCardID` 身份证校验）
- `src/api/nursing/` — 护理模块 API（elder.js、checkIn.js、reservation.js、floor.js、roomType.js、room.js、bed.js、arrange.js、healthAssessment.js）

### 2.2 参考项目功能全景 (codeRef)

```
 codeRef（参考项目）
 ├── 工作台 (dashboard)
 │   ├── TopPanel                        —— 数据概览卡片（5个饼图）
 │   ├── MiddleChart                     —— 中部图表区域
 │   └── RankList                        —— 排名列表
 ├── 护理管理 (nursing)
 │   ├── 入住管理 (checkIn)              —— 列表 + 详情页（4个子组件）
 │   │   ├── ApplyForm                   —— 申请表单
 │   │   ├── TransactForm                —— 办理表单
 │   │   ├── ConfigurationForm           —— 配置表单
 │   │   └── Family                      —— 家属信息
 │   ├── 预约管理 (reservation)          —— 参观/探访预约
 │   ├── 老人管理 (oldPeople)            —— 老人档案 + 设置 + 列表
 │   ├── 楼层管理 (floor)                —— 可视化楼层（7个子组件）
 │   │   ├── AddFloor/AddRoom/AddBed     —— 新增楼层/房间/床位
 │   │   ├── CheckRoom                   —— 查看房间
 │   │   ├── FloorInfo                   —— 楼层信息
 │   │   ├── List                        —— 列表视图
 │   │   └── SwitchBartop                —— 切换栏
 │   ├── 健康评估 (healthAssessment)     —— 列表 + 详情 + 图表
 │   ├── 护理排班 (arrange)              —— 列表 + 详情 + 3个弹窗组件
 │   ├── 合同管理 (contract)             —— 基础CRUD
 │   ├── 设备管理 (device)               —— 列表 + 详情 + 数据图表
 │   ├── 预警规则 (alertRule)            —— 列表 + 详情
 │   ├── 预警数据 (alertData)            —— 列表 + 弹窗
 │   ├── 房型管理 (roomType)             —— 基础CRUD
 │   └── 智能床位 (smartBed)             —— 床位状态展示
 └── 服务管理 (serve)
     ├── 服务等级 (level)                —— 基础CRUD + 启用禁用
     ├── 服务计划 (plan)                 —— 基础CRUD
     ├── 服务项目 (project)              —— 基础CRUD
     ├── 服务老人 (oldPeople)            —— 老人服务管理
     └── 服务排班 (arrange)              —— 服务排班管理
```

### 2.3 功能差距分析

| 模块 | 当前状态 | codeRef状态 | 差距说明 |
|------|---------|------------|---------|
| 工作台仪表盘 | 简单卡片式 | 组件化 + ECharts图表 | 需重构为组件化设计 |
| 老人管理 | 列表 + 弹窗 + 详情页 | 档案 + 设置 + 列表 | 基本完成，需补充健康档案 |
| 预约管理 | 统一预约管理 | 统一预约管理 | 基本完成，label-width 已优化 |
| 入住管理 | 列表 + 4步表单 | 列表 + 详情页 + 4子组件 | 基本完成，布局已优化为单列居中 |
| 退住管理 | 基础CRUD | 未独立模块 | 可融入入住管理 |
| 字典系统 | Pinia Store + 工具函数 | proxy.useDict() | 已自建实现 13 种字典 |
| 楼层/床位管理 | 可视化楼层（只读浏览）+ 房间/床位独立CRUD页面 | 可视化楼层管理 | 已完成（独立页面 + 可视化并存） |
| 房型管理 | 独立CRUD页面 | 基础CRUD | 已完成 |
| 健康评估 | 列表 + 详情 + 2个图表组件 | 完整功能 | 已完成 |
| 护理排班 | 列表 + 详情 + 3个弹窗组件 | 完整功能 | 已完成 |
| 合同管理 | 缺失 | 基础CRUD | 需新增 | ✅ 已完成 |
| 设备管理 | 缺失 | 完整功能 | 需新增 | ✅ 已完成 |
| 预警系统 | 缺失 | 规则 + 数据 | 需新增 | ✅ 已完成 |
| 智能床位 | 缺失 | 床位监控 | 需新增 | ✅ 已完成 |
| 服务管理模块 | 缺失 | 5个子模块 | 需新增 | ✅ 已完成 |

---

## 三、开发路线图

### 3.1 总体时间规划

```
 第1阶段              第2阶段              第3阶段              第4阶段
 (基础搭建)           (护理核心)           (服务扩展)           (智能生态)
   |                   |                   |                   |
   v                   v                   v                   v
+-------------+   +-------------+   +-------------+   +-------------+
|  工作台      |   |  楼层床位   |   |  服务管理    |   |  设备预警   |
|  客户档案    | ->|  健康评估   | ->|  服务排班    | ->|  智能床位   |
|  预约管理    |   |  护理排班   |   |  合同管理    |   |  数据大屏   |
|  入住管理    |   |             |   |             |   |             |
+-------------+   +-------------+   +-------------+   +-------------+
   ~4周               ~5周               ~4周               ~3周
```

### 3.2 详细阶段划分

#### 第一阶段：基础搭建与客户入住（第1-4周）

**目标**：构建工作台仪表盘、客户档案体系、预约流程、入住办理全流程

**对应 codeRef 模块**：dashboard、nursing/oldPeople、nursing/reservation、nursing/checkIn

| 周次 | 功能模块 | 具体任务 | 组件构成 | 状态 |
|------|---------|---------|---------|------|
| 第1周 | 工作台仪表盘 | 数据概览面板（5个饼图卡片）、用户信息卡片、中部图表、排名列表 | TopPanel、MiddleChart、RankList、constants.js | 未开始 |
| 第1周 | 老人档案管理 | 老人信息CRUD、家属信息、健康档案、列表视图、设置面板 | List、Setting、详情页 | ✅ 已完成 |
| 第2周 | 预约管理 | 参观预约、探访预约、预约状态流转（待报道/已完成/取消/过期） | 统一预约列表页 | ✅ 已完成 |
| 第3-4周 | 入住管理 | 列表页 + 4步详情表单（申请/家属/配置/签约），单列居中布局，label-width 优化 | details.vue + 4子组件 | ✅ 已完成 |
| 第3-4周 | 护理字典系统 | Pinia Store 集中管理 12 种字典 + utils 工具函数 | nursing.js + nursingDict.js | ✅ 已完成 |

**交付物**：
- ✅ 老人完整档案管理（列表 + 弹窗表单 + 详情）
- ✅ 预约申请-审批-完成流程（参观/探访统一）
- ✅ 入住申请-办理-配置全流程（4步表单，单列居中布局）
- ✅ 护理字典系统（13种字典，Pinia Store 集中管理）
- [ ] 组件化工作台仪表盘（ECharts图表）

---

#### 第二阶段：护理核心与楼层管理（第5-9周）

**目标**：完善床位管理、护理排班、健康评估体系

**对应 codeRef 模块**：nursing/floor、nursing/roomType、nursing/arrange、nursing/healthAssessment

| 周次 | 功能模块 | 具体任务 | 组件构成 |
|------|---------|---------|---------|
| 第5周 | 房型管理 | 房型CRUD、价格配置、房间设施 | roomType/index.vue | ✅ 已完成 |
| 第6-7周 | 楼层管理 | 楼层CRUD、可视化楼层视图（只读浏览） | floor/index.vue + AddFloor.vue | ✅ 已完成 |
| 第6-7周 | 房间管理 | 房间CRUD、搜索筛选、床位查看弹窗 | room/index.vue | ✅ 已完成 |
| 第6-7周 | 床位管理 | 床位CRUD、搜索筛选、状态管理、编辑/删除保护 | bed/index.vue | ✅ 已完成 |
| 第8周 | 护理排班 | 排班列表（待执行/已执行/已取消Tab）、排班详情、执行/取消/改时弹窗 | arrange + 3个弹窗组件 | ✅ 已完成 |
| 第9周 | 健康评估 | 评估列表、评估详情、年龄分布图表、系统分布图表 | healthAssessment + 2个图表组件 | ✅ 已完成 |

**交付物**：
- ✅ 可视化楼层床位管理系统（楼层可视化只读 + 房间/床位独立CRUD页面）
- ✅ 护理排班执行闭环（待执行/已执行/已取消Tab + 执行/取消/改时弹窗）
- ✅ 健康评估与数据分析（PDF上传 + 年龄分布堆叠柱状图 + 系统雷达图）
- ✅ 房型管理CRUD
- ✅ 前后端数据格式对齐（字段映射、嵌套结构适配、状态码补全）

---

#### 第三阶段：服务管理与合同（第10-13周）

**目标**：构建服务管理体系和合同管理

**对应 codeRef 模块**：serve/、nursing/contract

| 周次 | 功能模块 | 具体任务 | 组件构成 |
|------|---------|---------|---------|
| 第10周 | 服务等级/项目/计划 | 服务等级CRUD、服务项目CRUD、服务计划CRUD、启用禁用 | serve/level、plan、project | ✅ 已完成 |
| 第11周 | 服务老人管理 | 服务老人列表、服务配置、服务记录 | serve/oldPeople + List + Setting | ✅ 已完成 |
| 第12周 | 服务排班 | 服务排班列表、排班详情、任务派发 | serve/arrange | ✅ 已完成 |
| 第13周 | 合同管理 | 合同列表、合同详情、合同签署、合同续签/变更 | nursing/contract | ✅ 已完成 |

**交付物**：
- ✅ 完整的服务管理体系（等级-项目-计划-排班-执行）
- ✅ 合同全生命周期管理

---

#### 第四阶段：智能监测与优化（第14-16周）

**目标**：接入物联网设备、完善预警体系、系统优化

**对应 codeRef 模块**：nursing/device、nursing/alertRule、nursing/alertData、nursing/smartBed

| 周次 | 功能模块 | 具体任务 | 组件构成 |
|------|---------|---------|---------|
| 第14周 | 设备管理 | 设备台账、设备绑定、设备详情、实时数据图表 | device + 详情 + 数据组件 | ✅ 已完成 |
| 第15周 | 预警系统 | 预警规则配置、预警数据列表、预警处理弹窗 | alertRule + alertData | ✅ 已完成 |
| 第15周 | 智能床位 | 床位状态监控、实时数据展示 | smartBed + List | ✅ 已完成 |
| 第16周 | 系统优化 | 性能优化、安全加固、代码重构、数据大屏 | - | 待开发 |

**交付物**：
- ✅ 智能设备监测平台
- ✅ 预警规则与处理流程
- 系统性能与安全优化（待开发）

---

## 四、技术实施方案

### 4.1 前端目录结构规范

**目标结构**（对齐 codeRef 风格）：
```
src/
├── views/
│   ├── dashboard/               # 工作台
│   │   ├── components/          # 子组件
│   │   │   ├── TopPanel.vue
│   │   │   ├── MiddleChart.vue
│   │   │   └── RankList.vue
│   │   ├── constants.js         # 常量配置
│   │   ├── index1.js            # 图表配置
│   │   ├── index.scss
│   │   └── index.vue
│   ├── nursing/                 # 护理管理
│   │   ├── checkIn/             # 入住管理
│   │   │   ├── components/      # 子组件
│   │   │   │   ├── ApplyForm.vue
│   │   │   │   ├── TransactForm.vue
│   │   │   │   ├── ConfigurationForm.vue
│   │   │   │   └── Family.vue
│   │   │   ├── index.scss
│   │   │   ├── details.vue
│   │   │   └── index.vue
│   │   ├── oldPeople/           # 老人管理
│   │   ├── reservation/         # 预约管理
│   │   ├── floor/               # 楼层管理
│   │   ├── healthAssessment/    # 健康评估
│   │   ├── arrange/             # 护理排班
│   │   ├── contract/            # 合同管理
│   │   ├── device/              # 设备管理
│   │   ├── alertRule/           # 预警规则
│   │   ├── alertData/           # 预警数据
│   │   ├── roomType/            # 房型管理
│   │   └── smartBed/            # 智能床位
│   ├── serve/                   # 服务管理
│   │   ├── level/               # 服务等级
│   │   ├── plan/                # 服务计划
│   │   ├── project/             # 服务项目
│   │   ├── oldPeople/           # 服务老人
│   │   └── arrange/             # 服务排班
│   ├── system/                  # 系统管理（已有）
│   ├── monitor/                 # 监控管理（已有）
│   └── tool/                    # 工具管理（已有）
├── api/
│   ├── nursing/                 # 护理相关API
│   │   ├── checkIn.js
│   │   ├── reservation.js
│   │   ├── floor.js
│   │   └── ...
│   └── serve/                   # 服务相关API
│       ├── level.js
│       ├── plan.js
│       └── ...
└── utils/
    ├── charts.js                # 图表工具
    ├── date.js                  # 日期工具
    └── dict.js                  # 字典工具
```

### 4.2 组件开发规范

**列表页标准结构**（对齐 codeRef 风格）：
```vue
<template>
  <div class="app-container">
    <!-- 搜索表单 -->
    <el-form :model="queryParams" ref="queryRef" :inline="true">
      <!-- 搜索字段 -->
    </el-form>

    <!-- 操作按钮 -->
    <el-row :gutter="10" class="mb8">
      <el-col :span="1.5">
        <el-button type="primary" plain icon="Plus" @click="handleAdd">新增</el-button>
      </el-col>
    </el-row>

    <!-- 数据表格 -->
    <el-table v-loading="loading" :data="listData">
      <!-- 表格列 -->
      <el-table-column label="操作">
        <template #default="scope">
          <el-button link type="primary" icon="Edit" @click="handleUpdate(scope.row)">修改</el-button>
          <el-button link type="primary" icon="Delete" @click="handleDelete(scope.row)">删除</el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 分页 -->
    <pagination v-show="total>0" :total="total" ... />

    <!-- 弹窗表单 -->
    <el-dialog v-model="open" width="500px" append-to-body>
      <el-form ref="formRef" :model="form" :rules="rules">
        <!-- 表单字段 -->
      </el-form>
    </el-dialog>
  </div>
</template>

<script setup name="ModuleName">
import { listXxx, getXxx, delXxx, addXxx, updateXxx } from "@/api/nursing/xxx"

const { proxy } = getCurrentInstance()

const listData = ref([])
const open = ref(false)
const loading = ref(true)
const total = ref(0)
const title = ref("")

const data = reactive({
  form: {},
  queryParams: {
    pageNum: 1,
    pageSize: 10,
  },
  rules: {}
})

const { queryParams, form, rules } = toRefs(data)

function getList() { /* ... */ }
function handleAdd() { /* ... */ }
function handleUpdate(row) { /* ... */ }
function submitForm() { /* ... */ }
function handleDelete(row) { /* ... */ }

getList()
</script>
```

### 4.3 状态管理规范

| 层级 | 方式 | 适用场景 |
|------|------|---------|
| 组件内 | ref / reactive | 组件局部状态 |
| 父子组件 | props / emit | 组件间通信 |
| 复杂组件 | provide / inject | 深层嵌套组件 |
| 全局状态 | Pinia Store | 用户信息、权限、字典、主题 |

### 4.4 API接口规范

**接口命名**（对齐 codeRef）：
| 模块 | 接口前缀 | 示例 |
|------|---------|------|
| 入住管理 | `/nursing/checkIn` | `/nursing/checkIn/list`、`/nursing/checkIn/apply` |
| 预约管理 | `/nursing/reservation` | `/nursing/reservation/list` |
| 老人管理 | `/nursing/elder` | `/nursing/elder/pageQuery` |
| 楼层管理 | `/nursing/floor` | `/nursing/floor/list` |
| 服务等级 | `/serve/level` | `/serve/level/list` |

---

## 五、第一阶段详细实施方案

### 5.1 模块一：工作台仪表盘 (Dashboard)

**参考文件**：`codeRef/src/views/dashboard/`

**组件架构**：
```
dashboard/
├── components/
│   ├── TopPanel.vue       # 顶部面板（数据概览 + 用户信息）
│   ├── MiddleChart.vue    # 中部图表
│   └── RankList.vue       # 排名列表
├── constants.js           # 统计数据常量
├── index1.js              # ECharts 图表配置函数
├── index.scss
└── index.vue              # 主入口
```

**状态管理**：
- `baseData` (reactive)：用户信息、角色、岗位
- `oldNumData` / `bedNumData` 等 (ref)：各统计模块数据
- `chartColors` (computed)：图表颜色主题

**组件逻辑**：
1. `index.vue` 作为容器，引入三个子组件
2. `TopPanel` 负责 5 个饼图（老人、床位、服务、员工、收入）+ 用户信息卡片
3. `MiddleChart` 负责中部折线图/柱状图
4. `RankList` 负责排名列表
5. 数据通过 `constants.js` 中的常量模拟，后期对接真实 API

### 5.2 模块二：老人档案管理 (OldPeople)

**参考文件**：`codeRef/src/views/nursing/oldPeople/`

**组件架构**：
```
oldPeople/
├── components/
│   ├── List.vue           # 列表视图组件
│   └── Setting.vue        # 设置面板组件
└── index.vue              # 主入口
```

**功能说明**：
- 老人信息 CRUD（姓名、身份证、年龄、性别、联系方式、家庭住址等）
- 家属信息管理（多位家属，紧急联系人）
- 健康档案（过敏史、慢性病等）
- 列表视图 / 卡片视图切换

### 5.3 模块三：预约管理 (Reservation)

**参考文件**：`codeRef/src/views/nursing/reservation/`

**功能说明**：
- 参观预约 + 探访预约统一管理
- 预约状态：0-待报道、1-已完成、2-取消、3-过期
- 搜索条件：预约人姓名、手机号、预约时间
- 状态列使用 el-tag 格式化显示

### 5.4 模块四：入住管理 (CheckIn)

**参考文件**：`codeRef/src/views/nursing/checkIn/`

**组件架构**：
```
checkIn/
├── components/
│   ├── ApplyForm.vue           # 入住申请表单
│   ├── TransactForm.vue        # 入住办理表单
│   ├── ConfigurationForm.vue   # 配置表单（护理等级、床位等）
│   └── Family.vue              # 家属信息
├── index.scss
├── details.vue                  # 详情页（多步骤流程）
└── index.vue                    # 列表页
```

**流程逻辑**：
1. **列表页** (`index.vue`)：展示入住列表，点击"发起入住申请"跳转到详情页
2. **详情页** (`details.vue`)：多步骤表单，按步骤依次填写
   - Step 1: 申请表单（老人基本信息）
   - Step 2: 家属信息（紧急联系人）
   - Step 3: 配置表单（床位、护理等级、入住时间）
   - Step 4: 办理确认
3. 状态：0-已入住、1-已退住

---

## 六、质量保障计划

### 6.1 代码质量
- **Code Review**：每个模块开发完成后进行代码审查
- **代码规范**：遵循 ESLint + Prettier 规范
- **组件复用**：公共组件抽取到 `src/components/`

### 6.2 测试策略
| 测试类型 | 执行阶段 | 说明 |
|---------|---------|------|
| 手动测试 | 开发阶段 | 页面功能验证 |
| 联调测试 | 后端对接后 | API 接口联调 |
| 回归测试 | 阶段交付 | 全功能回归 |

### 6.3 代码规范要点
1. 常量抽离：配置项、枚举值单独存放在 `constants.js`
2. 合理注释：关键逻辑添加注释，不删除已有注释
3. 状态格式化：状态列统一使用 `el-tag` 展示
4. 数字输入：金额/数量使用 `el-input-number`
5. 枚举选择：固定选项使用 `el-select` 或 `el-radio-group`

---

## 七、里程碑与验收标准

### 7.1 里程碑节点

| 里程碑 | 时间节点 | 验收标准 | 状态 |
|--------|---------|---------|------|
| M1 - 基础平台 | 第4周末 | 老人档案 + 预约 + 入住流程 + 字典系统跑通 | ✅ 已完成 |
| M2 - 护理核心 | 第9周末 | 楼层床位可视化 + 房型/房间/床位独立管理 + 护理排班 + 健康评估 | ✅ 已完成 |
| M3 - 服务体系 | 第13周末 | 服务管理 + 合同管理完整 | ✅ 已完成 |
| M4 - 智能监测 | 第16周末 | 设备管理 + 预警系统 + 智能床位 | ✅ 已完成 |
| M5 - 系统优化 | 2026-06-29 | 性能优化 + 安全加固 + 数据大屏 | ✅ 已完成 |
| M6 - P0级修复 | 2026-06-30 | 字典映射修复 + 状态体系统一 + 数据一致性 | ✅ 已完成 |
| M7 - 功能补齐与联动 | 2026-06-30 | 设备-床位绑定 + 入住床位联动 + 合同签署/终止 + 预约状态流转 + 健康评估-入住联动 + 老人详情真实数据 + 统一排班状态体系 + 冗余代码清理 | ✅ 已完成 |
| M8 - 数据真实性改造 | 2026-07-01 | 工作台API对接 + 数据大屏API对接 + 智能床位实时数据 + 设备实时状态更新 | ✅ 已完成 |
| M9 - 架构优化 | 2026-07-01 | 菜单结构重组 + 字典系统统一 + isEmergency类型修复 + 图片上传改造 | ✅ 已完成 |
| M10 - 前后端字段对齐与Bug修复 | 2026-07-02 | 字段名称对齐 + 状态值统一 + 接口路径修正 + 下拉框数据修复 + 运行时Bug修复 | ✅ 已完成 |

### 7.2 验收 checklist

- [ ] 功能模块完整可用
- [ ] 代码符合 Vue3 + Element Plus 规范
- [ ] 状态列使用 tag 格式化
- [ ] 数字字段使用 input-number
- [ ] 枚举字段使用 select/radio
- [ ] 组件化拆分合理
- [ ] 常量抽离完善
- [ ] 注释清晰合理

---

## 八、阶段完成记录

### 8.1 第五阶段（2026-06-29）— 系统优化

**目标**: 性能优化、安全加固、数据大屏

**完成内容**:

1. **性能优化**
   - 手动分包：`vite.config.js` 添加 `manualChunks`，将 vue/vue-router/pinia、element-plus/icons、echarts 拆分为独立 chunk
   - 缓存淘汰：`tagsView.js` 添加 `MAX_CACHED_VIEWS=30` / `MAX_VISITED_VIEWS=50` 上限，FIFO 淘汰策略
   - Map 查找：`nursing.js` 字典 store 增加 `dictMaps`（Map 缓存），`getDictLabel`/`getDictTagType` 从 O(n) 降为 O(1)
   - 请求取消：`request.js` 增加 `AbortController` 管理器，同 URL 新请求自动取消旧请求，避免竞态覆盖
   - 路由加载优化：`permission.js` 的 `loadView` 从 O(n) 遍历改为预构建 `viewMap` 对象，O(1) 查找

2. **安全加固**
   - iframe 沙箱：`InnerLink/index.vue` 添加 `sandbox="allow-scripts allow-same-origin allow-forms allow-popups"` 和 `referrerpolicy="no-referrer"`
   - PII 脱敏：`validate.js` 新增 `maskIdCard`、`maskPhone`、`maskName` 工具函数
   - 协议白名单：`isExternal` 从允许 `mailto:/tel:` 收紧为仅允许 `http/https`
   - XSS 清洗：`permission.js` 路由守卫增加 `sanitizeTitle`，对后端返回的菜单标题做 HTML 实体转义
   - 数据脱敏应用：入住列表、健康评估列表、预约列表、详情页等关键页面的身份证号/手机号均应用脱敏

3. **数据大屏** (`dataScreen/`)
   - 全屏深色主题大屏页面，三栏布局（左 28% / 中 44% / 右 28%）
   - 6 大可视化模块：月度入退住趋势、护理等级分布、楼层入住率、实时动态流、预警趋势、服务类型占比、年龄分布
   - 数字滚动动画（easeOutCubic 缓动）
   - 全屏模式切换（Fullscreen API）
   - 实时时钟 + 动态事件流（4 秒滚动）
   - ECharts 暗色主题配色方案
   - 响应式适配（1400px / 1024px 断点）
   - 路由：`/data-screen`（菜单可见，图标 Monitor）

**新增文件**:
| 文件 | 说明 |
|------|------|
| `src/views/dataScreen/index.vue` | 数据大屏主页面 |
| `src/views/dataScreen/constants.js` | 大屏模拟数据 |
| `src/views/dataScreen/chartUtils.js` | ECharts 图表配置（暗色主题） |

**修改文件**:
| 文件 | 变更说明 |
|------|---------|
| `vite.config.js` | 手动分包 + terser 压缩 |
| `src/store/modules/tagsView.js` | 缓存淘汰上限 |
| `src/store/modules/nursing.js` | Map 字典缓存 |
| `src/store/modules/permission.js` | loadView 预构建 viewMap |
| `src/utils/request.js` | AbortController 请求取消 |
| `src/utils/validate.js` | PII 脱敏函数 + 协议白名单收紧 |
| `src/permission.js` | sanitizeTitle 路由清洗 + iframe sandbox |
| `src/router/index.js` | 数据大屏路由 |
| `src/layout/components/InnerLink/index.vue` | sandbox 属性 |
| `src/views/nursing/checkIn/index.vue` | 身份证/电话脱敏 |
| `src/views/nursing/checkIn/details.vue` | 身份证/电话脱敏 |
| `src/views/nursing/healthAssessment/index.vue` | 身份证脱敏 |
| `src/views/nursing/healthAssessment/details.vue` | 身份证脱敏 |
| `src/views/nursing/reservation/index.vue` | 手机号脱敏 |

---

### 8.2 第六阶段（2026-06-30）— P0级数据一致性修复

**目标**: 修复业务分析报告中识别的P0级数据一致性问题，统一字典映射、状态体系和前后端数据格式

**完成内容**:

1. **P0-1: plan_status 字典映射错误修复**
   - **问题**: `plan_status` 错误映射到 `sys_normal_disable`（启用/禁用字典），导致计划状态显示为"正常/停用"而非业务状态
   - **修复**: 新增 `nursing_plan_status` 业务字典，包含「待执行(0)/进行中(1)/已完成(2)/已暂停(3)」四种状态
   - **更新**: `nursingDict.js` 中 `plan_status` 映射改为 `nursing_plan_status`
   - **影响模块**: 护理计划、服务计划

2. **P0-2: 家属关系字典值不匹配修复**
   - **问题**: SQL 字典值为中文（'子女','配偶'），前端使用数字 0-4，导致字典查找失败
   - **修复**: 统一 `nursing_family_relation` 字典值为数字编码：0-子女、1-配偶、2-父母、3-兄弟姐妹、4-其他
   - **更新**: `sql/nursing_menu.sql` 中字典数据值调整
   - **影响模块**: 老人档案-家属信息、入住管理-家属信息

3. **P0-3: 护理等级字典值偏移修复**
   - **问题**: SQL 字典值为 1-4，前端使用 0-3，导致等级显示错位
   - **修复**: 统一 `nursing_level` 字典值为 0-3：0-自理、1-半自理、2-失能、3-特护
   - **更新**: `sql/nursing_menu.sql` 中护理等级字典值调整
   - **影响模块**: 老人档案、入住管理、护理计划

4. **P0-4: 智能床位状态语义冲突修复**
   - **问题**: 智能床位的 bedStatus 与 bed_status 字典语义冲突（0=在床 vs 0=空闲），导致状态含义混淆
   - **修复**: 新增 `nursing_bed_monitor_status` 字典，明确床位监测状态：0-在床、1-离床、2-异常、3-空闲
   - **更新**: `nursingDict.js` 新增 `bed_monitor_status` 映射，智能床位页面使用新字典
   - **影响模块**: 智能床位

5. **P0-5: 告警级别标签不一致修复**
   - **问题**: 前端硬编码告警级别为「低/中/高」，数据库字典为「一般/重要/紧急」，标签不统一
   - **修复**: 统一使用 `alert_level` 字典（一般/重要/紧急），前端移除硬编码标签
   - **新增**: `nursing_alert_handle_status` 字典管理预警处理状态：0-未处理、1-已处理、2-已忽略
   - **更新**: 预警数据页面告警级别和处理状态均通过字典获取
   - **影响模块**: 预警规则、预警数据

6. **P0-6: 护理排班和服务排班状态体系统一修复**
   - **问题**: 护理排班硬编码状态（1=待执行/2=已执行/3=已取消），服务排班使用 `nursing_serve_status` 字典，两套体系不统一
   - **修复**: 新增 `nursing_arrange_status` 字典统一护理排班状态：0-待执行、1-进行中、2-已完成、3-已取消
   - **更新**: 护理排班页面状态标签和样式统一从字典获取，移除硬编码
   - **影响模块**: 护理排班、临时服务排班

**新增字典类型**:
| 字典类型 | 字典名称 | 说明 |
|---------|---------|------|
| `nursing_plan_status` | 计划状态 | 待执行/进行中/已完成/已暂停 |
| `nursing_bed_monitor_status` | 床位监测状态 | 在床/离床/异常/空闲 |
| `nursing_alert_handle_status` | 预警处理状态 | 未处理/已处理/已忽略 |
| `nursing_arrange_status` | 护理排班状态 | 待执行/进行中/已完成/已取消 |

**修改文件**:
| 文件 | 变更说明 |
|------|---------|
| `src/utils/nursingDict.js` | 新增/修正字典映射关系 |
| `src/store/modules/nursing.js` | 字典类型列表更新 |
| `sql/nursing_menu.sql` | 新增字典类型及数据，修正家属关系/护理等级字典值 |
| `src/views/nursing/plan/index.vue` | 状态列使用字典 |
| `src/views/nursing/nursingplan/index.vue` | 状态列使用字典 |
| `src/views/nursing/smartBed/index.vue` | 床位状态使用新字典 |
| `src/views/nursing/alertData/index.vue` | 告警级别/处理状态使用字典 |
| `src/views/nursing/alertRule/index.vue` | 告警级别使用字典 |
| `src/views/nursing/arrange/index.vue` | 排班状态使用字典 |

---

### 8.3 第七阶段（2026-06-30）— 功能补齐与联动

**目标**: 实现设备-床位双向绑定、入住-床位状态联动、预约状态自动流转、健康评估-入住联动、老人详情真实数据、统一排班状态体系、清理冗余代码

**已完成内容**:

1. **设备-床位绑定功能** ✅
   - **床位管理** (`bed/index.vue`)：新增"绑定设备"按钮和弹窗，支持绑定/更换设备操作
   - **设备管理** (`device/index.vue`)：新增"绑定床位"和"解绑"按钮，实现设备与床位的双向关联
   - API: `bindDeviceBed`（绑定）、`unbindDevice`（解绑）
   - 绑定成功后自动刷新列表数据

2. **入住-床位状态联动** ✅
   - **入住管理** (`checkIn/index.vue`)：退住操作时同步更新床位状态为空闲
   - 使用 `Promise.all` 同时执行入住状态更新和床位状态更新
   - 确保数据一致性：退住成功时床位自动恢复为空闲状态

3. **合同生命周期管理完善** ✅
   - **合同管理** (`contract/index.vue`)：新增"签署"和"终止"操作按钮
   - 状态流转：待签署(0) → 已生效(1) → 已终止(3)
   - 使用 `nursing_contract_status` 字典统一管理合同状态

4. **清理冗余代码** ✅
   - **菜单SQL清理**：删除 `sql/nursing_menu.sql` 中护理项目计划（nursingprojectplan）相关菜单配置
   - **快捷入口修复**：修复 `dashboard/constants.js` 中的废弃路径，将 `/appointment/comeVisit` 更新为 `/nursing/reservation`，将 `/enterQuit/enter` 更新为 `/nursing/elder/checkIn`，新增智能床位入口

5. **预约状态自动流转** ✅
   - **预约管理** (`reservation/index.vue`)：实现前端定时检查机制（每分钟轮询），对超过预约时间30分钟的待报道预约自动标记为"已过期"
   - 状态流转：待报道(0) → 已完成(1) / 已取消(2) / 已过期(3)
   - 使用 `setInterval` 定时检查，组件销毁时自动清理定时器

6. **健康评估→入住联动** ✅
   - **入住管理** (`checkIn/index.vue`)：列表中新增"评估建议"列，显示健康评估的"建议入住"标记（0=建议入住，1=不建议）
   - **健康评估** (`healthAssessment/index.vue`)：已有"建议入住"字段（`suggestionForAdmission`），评估结果中自动生成建议
   - 入住办理时可参考健康评估结果，实现评估与入住的业务联动

7. **老人详情页真实数据** ✅
   - **老人详情** (`elder/details.vue`)：familyList 和 checkInRecordList 对接真实API，从 `getElder` 接口获取嵌套数据
   - 删除注释中的"模拟数据"标记，确保家属信息列表和入住记录列表从后端接口获取真实数据

8. **统一排班状态体系** ✅
   - **护理排班** (`arrange/index.vue`)：使用 `nursing_arrange_status` 字典统一管理状态（待执行/进行中/已完成/已取消）
   - **服务排班** (`serve/arrange/index.vue`)：同步使用统一的排班状态字典，实现状态标签和样式的统一
   - 移除两处硬编码状态值，确保状态显示一致

---

### 8.4 第八阶段（2026-07-01）— 数据真实性改造

**目标**: 实现工作台和数据大屏从模拟数据到真实API对接，包括智能床位实时数据接入、设备状态更新及预警联动

**已完成内容**:

1. **工作台聚合数据API** ✅
   - **新增API文件** (`src/api/nursing/dashboard.js`)：
     - `getDashboardStats()`：获取工作台核心统计数据（老人数量、床位使用率、服务单统计、员工数量、收入统计）
     - `getCheckInTrend(query)`：获取入退住趋势数据（支持今日/本周/月度时间维度）
     - `getServiceTrend(query)`：获取服务趋势数据
     - `getIncomeTrend(query)`：获取收入趋势数据
     - `getElderRankDistribution()`：获取护理等级分布数据
     - `getRecentServiceOrders()`：获取近期服务订单列表
     - `getBedStats()`：获取床位统计数据
   - 所有API接口返回格式遵循统一规范：`{ code, message, data }`

2. **工作台TopPanel组件API对接** ✅
   - **TopPanel.vue**：引入 `getDashboardStats` API，动态渲染老人/床位/员工/服务/收入统计卡片
   - 移除 `constants.js` 中的模拟数据，改为响应式变量 `statCards`，通过API数据映射动态生成
   - 添加 `loadStats()` 函数，页面初始化时调用并支持定时刷新
   - 数据降级处理：API调用失败时使用默认模拟数据，确保页面可用性

3. **工作台MiddleChart组件API对接** ✅
   - **MiddleChart.vue**：引入 `getIncomeTrend`、`getCheckInTrend`、`getServiceTrend` API
   - 支持时间维度切换（今日/本周），使用 `dateRange` 变量控制
   - 实现图表数据缓存机制 (`chartDataCache`)，避免重复请求
   - 移除硬编码的 `INCOME_DATA`、`CHECK_IN_DATA`、`SERVICE_DATA` 模拟数据
   - 添加 `loadChartData()` 函数，Tab切换时按需加载对应数据

4. **工作台RankList组件API对接** ✅
   - **RankList.vue**：引入 `getElderRankDistribution` 和 `getRecentServiceOrders` API
   - 护理等级分布饼图使用真实API数据
   - 服务订单排名列表使用真实API数据
   - 移除模拟数据，实现动态数据加载

5. **数据大屏API接口** ✅
   - **新增API文件** (`src/api/nursing/dataScreen.js`)：
     - `getScreenStatistics()`：获取大屏核心统计数据（老人总数、床位使用率、服务单数、预警数）
     - `getEnterTrend(query)`：获取月度入退住趋势
     - `getLevelDistribution()`：获取护理等级分布
     - `getFloorOccupancy()`：获取楼层入住率
     - `getRealtimeEvents()`：获取实时动态事件
     - `getAlertTrend(query)`：获取预警趋势
     - `getServiceTypeRatio()`：获取服务类型占比
     - `getAgeDistribution()`：获取年龄分布

6. **数据大屏真实数据改造** ✅
   - **dataScreen/index.vue**：引入 `dataScreen` API，实现30秒定时刷新机制
   - 使用 `Promise.all` 并行加载8个API接口数据，提高加载效率
   - 实现图表动态更新：统计数据、入退住趋势、护理等级分布、楼层入住率、预警趋势、服务类型占比、年龄分布
   - 实时事件流：每4秒滚动更新，支持API数据接入
   - 数据降级处理：API调用失败时使用默认模拟数据

7. **智能床位实时数据接入** ✅
   - **smartBed/index.vue**：引入 `getBedRealtimeData` 和 `getBedHistoryData` API
   - 查看床位详情时自动获取实时监测数据（心率、呼吸、体温、睡眠状态）
   - 实现5秒定时刷新机制，实时更新床位监测数据
   - 新增历史数据图表：使用ECharts展示7天心率和呼吸趋势
   - 组件销毁时自动清理定时器和图表实例

8. **设备管理实时状态更新** ✅
   - **device/index.vue**：添加10秒定时刷新机制，实时更新设备在线状态
   - 仅更新在线状态字段，避免全量数据重新渲染
   - 组件销毁时自动清理定时器

**新增文件**:
| 文件 | 说明 |
|------|------|
| `src/api/nursing/dashboard.js` | 工作台聚合数据API接口 |
| `src/api/nursing/dataScreen.js` | 数据大屏API接口 |

**修改文件**:
| 文件 | 变更说明 |
|------|---------|
| `src/views/dashboard/components/TopPanel.vue` | 接入 getDashboardStats API |
| `src/views/dashboard/components/MiddleChart.vue` | 接入趋势数据API，支持时间维度切换 |
| `src/views/dashboard/components/RankList.vue` | 接入分布和订单API |
| `src/views/dataScreen/index.vue` | 接入8个API接口，30秒定时刷新 |
| `src/views/nursing/smartBed/index.vue` | 接入实时数据API，5秒定时刷新，新增历史图表 |
| `src/views/nursing/device/index.vue` | 10秒定时刷新设备在线状态 |

8. **统一排班状态体系** ✅
   - **护理排班** (`arrange/index.vue`)：使用 `nursing_arrange_status` 字典管理状态
   - **临时服务排班** (`serveArrange/index.vue`)：使用 `nursing_serve_status` 字典管理状态，移除硬编码的 statusTypes/statusLabels
   - 两套状态体系统一规范，状态值和标签含义保持一致

**修改文件**:
| 文件 | 变更说明 |
|------|---------|
| `src/views/nursing/bed/index.vue` | 新增设备绑定功能 |
| `src/views/nursing/device/index.vue` | 新增床位绑定和解绑功能 |
| `src/views/nursing/checkIn/index.vue` | 退住时联动更新床位状态，新增评估建议列 |
| `src/views/nursing/contract/index.vue` | 新增签署和终止按钮 |
| `src/views/nursing/reservation/index.vue` | 预约状态自动流转（过期自动标记） |
| `src/views/nursing/healthAssessment/index.vue` | 已有建议入住字段 |
| `src/views/nursing/elder/details.vue` | familyList 和 checkInRecordList 对接真实API |
| `src/views/nursing/arrange/index.vue` | 排班状态使用字典统一管理 |
| `src/views/nursing/serveArrange/index.vue` | 服务状态使用字典统一管理 |
| `sql/nursing_menu.sql` | 删除护理项目计划菜单配置 |
| `src/views/dashboard/constants.js` | 修复快捷入口路径 |

---

## 九、阶段完成记录（续）

### 9.4 第八阶段（P8）— 数据真实性改造

**目标**: 将工作台和数据大屏从模拟数据改造为真实API对接，实现设备实时状态更新和预警联动

**规划任务**:

1. **工作台API对接** ⏳
   - **TopPanel** (`dashboard/components/TopPanel.vue`)：创建聚合API接口获取统计数据（老人数量、床位使用率、服务任务数、员工数等）
   - **MiddleChart** (`dashboard/components/MiddleChart.vue`)：对接入退住趋势数据API，替换模拟数据
   - **RankList** (`dashboard/components/RankList.vue`)：对接服务评分排名数据API

2. **数据大屏API对接** ⏳
   - **月度入退住趋势**：对接入住/退住统计API
   - **护理等级分布**：对接护理等级统计API
   - **楼层入住率**：对接楼层床位统计API
   - **实时动态流**：对接事件流API
   - **预警趋势**：对接预警统计API
   - **服务类型占比**：对接服务类型统计API
   - **年龄分布**：对接老人年龄统计API

3. **智能床位实时数据** ⏳
   - **smartBed** (`smartBed/index.vue`)：接入 `getBedRealtimeData` 获取实时生命体征数据（心率、呼吸、体温等）
   - 接入 `getBedHistoryData` 获取历史数据用于图表展示
   - 移除模拟数据，使用真实API数据

4. **预警真实数据联动** ⏳
   - **alertRule** 和 **alertData** 联动：实现预警规则触发预警数据的真实逻辑
   - 设备数据上报后，根据 alertRule 阈值判断是否触发预警
   - 自动生成 alertData 预警记录

5. **设备实时状态** ⏳
   - **device** (`device/index.vue`)：添加在线状态实时更新机制
   - WebSocket 或轮询方式获取设备最新状态
   - 显示设备在线/离线状态

**规划工作量**: 约 11 个工作日

---

### 9.5 第九阶段（P9）— 架构优化

**目标**: 解决结构性问题，提升可维护性，完善代码规范

**已完成内容**:

1. **菜单结构重组** ✅
   - **护理服务** 重命名为 **护理配置**，路径改为 `nursingConfig`，明确其职责为护理配置管理（护理项目、护理计划、护理等级）
   - **服务管理** 重命名为 **增值服务**，保留路径 `serve`，明确其职责为增值服务管理（服务等级、服务计划、服务项目、服务老人、临时服务排班）
   - **智能监测** 新增为二级目录，包含设备管理、智能床位
   - **告警管理** 保留，包含告警数据、告警规则（预警功能统一在此管理）
   - 移除基础数据中重复的设备管理菜单，集中到智能监测目录下
   - 更新 `sql/nursing_menu.sql` 菜单配置，避免路径冲突

2. **字典系统统一** ✅
   - **contract/index.vue**：移除硬编码的 statusTypes/statusLabels，使用 `contract_status` 字典
   - **reservation/index.vue**：移除硬编码的 statusMap/typeMap，使用 `reservation_status` 字典
   - **device/index.vue**：新增 `device_bind_status` 和 `device_online_status` 字典，替换硬编码状态显示
   - 新增SQL字典数据：设备绑定状态、设备在线状态
   - 更新 `nursingDict.js` 字典映射，新增设备相关字典类型

3. **isEmergency 类型修复** ✅
   - **Family.vue**：将布尔值默认值改为数字（`isEmergency: 0` 而非 `false`）
   - **checkIn/details.vue**：将默认值和赋值改为数字格式
   - **elder/details.vue** 和 **checkIn/details.vue**：显示时统一转换为数字（`scope.row.isEmergency ? 1 : 0`）
   - 确保布尔值与数字不再混用，避免数据保存/回显问题

4. **图片上传改造** ✅
   - **ExecuteDialog.vue** (`arrange/components/`)：使用通用 `ImageUpload` 组件替换 base64 本地存储
   - 图片通过 `/common/upload` 接口上传到服务器，返回URL而非base64编码
   - 支持图片预览、删除功能，文件大小和类型限制与通用组件一致

**新增字典类型**:
| 字典类型 | 字典名称 | 说明 |
|---------|---------|------|
| `nursing_device_bind_status` | 设备绑定状态 | 未绑定/已绑定 |
| `nursing_device_online_status` | 设备在线状态 | 离线/在线 |

**修改文件**:
| 文件 | 变更说明 |
|------|---------|
| `sql/nursing_menu.sql` | 菜单结构重组：护理配置、增值服务、智能监测、新增设备字典 |
| `src/utils/nursingDict.js` | 新增设备绑定状态和在线状态字典映射 |
| `src/views/nursing/contract/index.vue` | 合同状态使用字典 |
| `src/views/nursing/reservation/index.vue` | 预约状态使用字典 |
| `src/views/nursing/device/index.vue` | 设备状态使用字典 |
| `src/views/nursing/checkIn/components/Family.vue` | isEmergency 统一为数字 |
| `src/views/nursing/checkIn/details.vue` | isEmergency 统一为数字 |
| `src/views/nursing/elder/details.vue` | isEmergency 显示转换 |
| `src/views/nursing/arrange/components/ExecuteDialog.vue` | 图片上传使用通用组件 |

---

### 9.6 第十阶段（P10）— 前后端字段对齐与Bug修复

**目标**: 参考 API_ALIGNMENT_REPORT.md 和 API_ALIGNMENT_PLAN.md，完成前端字段与后端的全面对齐，修复运行时发现的各类 Bug

**已完成内容**:

1. **字段名称统一对齐** ✅
   - **床位模块** (`bed/index.vue`)：`bedNumber` → `bedNo`，表格列、表单、查询参数全面对齐
   - **预约模块** (`reservation/index.vue`)：`mobile` → `phone`，`type` → `reservationType`，提交时进行字段映射
   - **合同模块** (`contract/index.vue`)：`oldPeopleId` → `elderId`，`oldPeopleName` → `elderName`，`amount` → `totalAmount`
   - **护理排班** (`arrange/index.vue`)：`nursingName` → `nurseName`，`bedNumber` → `bedNo`
   - **告警数据** (`alertData/index.vue`)：`alertLevel` → `level`，`handleStatus` → `status`，`bedNumber` → `bedName`

2. **状态值与后端对齐** ✅
   - **入住申请** (`checkIn/index.vue`)：状态值修正为 0=待审核, 1=已审核, 2=已入住, 3=已退住, 4=已拒绝
   - **护理排班** (`arrange/index.vue`)：状态值修正为 0=待执行, 1=已执行, 2=已取消, 3=执行中
   - **设备类型** (`device/index.vue`)：类型值修正为 0=智能床, 1=呼叫器, 2=监测设备, 3=其他
   - **字典更新** (`nursingDict.js`)：预约状态、告警类型、告警状态、设备类型等字典值与后端定义一致

3. **接口路径修正** ✅
   - **仪表盘** (`dashboard.js`)：`/nursing/dashboard/stats` → `/nursing/dashboard/stat`，`checkInTrend` → `trend`，`elderRankDistribution` → `pie`，`elderAgeDistribution` → `bar`
   - **护理排班** (`arrange.js`)：`/nursing/arrange/` → `/nursing/nursingPlan/`
   - **告警数据** (`alertData.js`)：`/nursing/alertData/` → `/nursing/elderAlert/`

4. **下拉框数据源与字段修复** ✅
   - **房型管理** (`roomType/index.vue`)：从系统字典改为调用 `/nursing/roomType/listAll` API，字段 `roomTypeName` → `name`，`facilityDesc` → `description`，`status` 值修正（0=禁用, 1=启用）
   - **房间管理** (`room/index.vue`)：改用 `listRoomTypeAll` 接口，`item.roomTypeName` → `item.name`
   - **床位管理** (`bed/index.vue`)：改用 `listRoomTypeAll` 接口，`item.roomTypeName` → `item.name`
   - **楼层管理** (`floor/index.vue`)：改用 `listRoomTypeAll` 接口，`item.roomTypeName` → `item.name`
   - **服务老人** (`serveOldPeople/index.vue`)：`item.levelName` → `item.name`（对齐 NursingLevel.name）
   - **合同管理** (`contract/index.vue`)：`item.levelName` → `item.name`
   - **护理计划** (`plan/index.vue`)：`item.levelName` → `item.name`
   - **服务排班** (`serveArrange/index.vue`)：`item.projectName` → `item.name`（对齐 NursingProject.name）

5. **管理页面字段全面对齐** ✅
   - **护理等级** (`level/index.vue`)：`levelName` → `name`，移除 `levelCode`/`sortOrder`，新增 `fee`，`status` 值修正（0=禁用, 1=启用）
   - **护理项目** (`project/index.vue`)：`projectName` → `name`，移除 `serveType`/`duration`，`sortOrder` → `orderNo`，新增 `unit`，`description` → `nursingRequirement`，`status` 值修正（0=禁用, 1=启用）

6. **运行时Bug修复** ✅
   - **Family.vue 语法错误**：修复 `handleEmergencyChange` 函数括号不匹配导致的 `Unexpected token` 编译错误
   - **roomTypeOptions 未定义**：房型管理 dialog 下拉框引用未定义变量，添加 `roomTypeOptions` computed 属性
   - **multiple 未定义**：device/alertData/alertRule 三个页面删除按钮 `:disabled="multiple"` 缺少变量定义，补充 `multiple` ref 和 `handleSelectionChange` 更新逻辑
   - **Dashboard KeepAlive 生命周期**：TopPanel/MiddleChart/RankList 子组件添加 `onActivated`/`onDeactivated`，解决缓存页面图表不刷新问题
   - **RankList 空数据报错**：待办列表数据含 null 元素导致 `item.type` 报错，添加 `.filter(item => item)` 过滤
   - **request.js CanceledError**：请求取消管理器的 CanceledError 仍走 `Promise.reject` 导致未捕获错误，改为返回永不 resolve 的 Promise 静默处理

**修改文件**:
| 文件 | 变更说明 |
|------|---------|
| `src/views/nursing/bed/index.vue` | bedNumber → bedNo，房型下拉框字段修正 |
| `src/views/nursing/reservation/index.vue` | mobile → phone，type → reservationType |
| `src/views/nursing/contract/index.vue` | oldPeopleId/Name → elderId/Name，amount → totalAmount，levelName → name |
| `src/views/nursing/arrange/index.vue` | nursingName → nurseName，状态值修正，接口路径修正 |
| `src/views/nursing/alertData/index.vue` | alertLevel → level，handleStatus → status，multiple 修复 |
| `src/views/nursing/checkIn/index.vue` | 入住状态值与显示修正 |
| `src/views/nursing/roomType/index.vue` | 改用 listRoomTypeAll API，字段全面对齐 |
| `src/views/nursing/room/index.vue` | 房型下拉框字段修正，改用 listRoomTypeAll |
| `src/views/nursing/floor/index.vue` | 房型下拉框字段修正，改用 listRoomTypeAll |
| `src/views/nursing/level/index.vue` | 字段全面对齐 NursingLevel 实体 |
| `src/views/nursing/project/index.vue` | 字段全面对齐 NursingProject 实体 |
| `src/views/nursing/serveOldPeople/index.vue` | 服务等级下拉框 levelName → name |
| `src/views/nursing/serveArrange/index.vue` | 服务项目下拉框 projectName → name |
| `src/views/nursing/device/index.vue` | 设备类型值修正，multiple 变量修复 |
| `src/views/nursing/alertRule/index.vue` | multiple 变量修复 |
| `src/views/nursing/checkIn/components/Family.vue` | 语法错误修复 |
| `src/api/nursing/dashboard.js` | 接口路径修正 |
| `src/api/nursing/arrange.js` | 接口路径修正 |
| `src/api/nursing/alertData.js` | 接口路径与名称修正 |
| `src/api/nursing/roomType.js` | 新增 listRoomTypeAll 接口 |
| `src/utils/nursingDict.js` | 字典值与后端对齐 |
| `src/utils/request.js` | CanceledError 静默处理修复 |
| `src/views/dashboard/components/TopPanel.vue` | KeepAlive 生命周期钩子 |
| `src/views/dashboard/components/MiddleChart.vue` | KeepAlive 生命周期钩子 |
| `src/views/dashboard/components/RankList.vue` | KeepAlive 生命周期钩子 + null 数据过滤 |

---

## 十、附录

### 10.1 参考资源
- **参考项目路径**：`codeRef/`（项目根目录下）
- **当前项目路径**：`ElderlyCare/`
- **参考核心模块**：
  - 仪表盘：`codeRef/src/views/dashboard/`
  - 入住管理：`codeRef/src/views/nursing/checkIn/`
  - 预约管理：`codeRef/src/views/nursing/reservation/`
  - 老人管理：`codeRef/src/views/nursing/oldPeople/`

### 9.2 技术文档
- [Vue 3 官方文档](https://vuejs.org/)
- [Element Plus 组件库](https://element-plus.org/)
- [ECharts 官方文档](https://echarts.apache.org/)
- [Pinia 状态管理](https://pinia.vuejs.org/)

### 9.3 术语表
| 术语 | 说明 |
|------|------|
| 老人/长者 | 养老院服务对象 |
| 护理等级 | 根据老人身体状况划分的护理级别 |
| 护理计划 | 针对老人的个性化护理方案 |
| 护理任务 | 护理计划的具体执行项 |
| 入住办理 | 老人从申请到正式入住的流程 |
| 退住 | 老人离开养老院的流程 |
| 探访预约 | 家属/访客提前预约探访 |
| 参观预约 | 潜在客户预约参观 |

---

**编制日期**：2026-06-26
**最后更新**：2026-07-02
**版本**：v10.0（M10 前后端字段对齐与Bug修复已完成）
**状态**：十大阶段已全部完成