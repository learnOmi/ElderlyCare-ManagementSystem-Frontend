# 中州养老管理系统 - 前端

## 项目简介

基于 RuoYi-Vue3 框架开发的中州养老管理系统前端项目，参考 codeRef 项目的业务模块结构进行开发。

## 技术栈

- **框架**: Vue 3 + Vite
- **UI 组件库**: Element Plus
- **状态管理**: Pinia
- **路由**: Vue Router 4
- **HTTP 客户端**: Axios
- **图表**: ECharts

## 项目结构

```
src/
├── api/                    # API 接口
│   ├── nursing/            # 养老护理模块接口
│   │   ├── elder.js        # 老人档案
│   │   ├── checkIn.js      # 入住管理
│   │   ├── reservation.js  # 预约管理
│   │   ├── floor.js        # 楼层管理
│   │   ├── roomType.js     # 房型管理
│   │   ├── room.js         # 房间管理
│   │   ├── bed.js          # 床位管理
│   │   ├── arrange.js      # 护理排班
│   │   ├── healthAssessment.js  # 健康评估
│   │   ├── level.js        # 服务等级
│   │   ├── plan.js         # 服务计划
│   │   ├── project.js      # 服务项目
│   │   ├── serveOldPeople.js  # 服务老人
│   │   ├── serveArrange.js    # 临时服务排班
│   │   └── contract.js     # 合同管理
│   ├── dashboard/          # 工作台接口
│   ├── system/             # 系统管理接口
│   └── ...
├── views/                  # 页面组件
│   ├── nursing/            # 养老护理模块
│   │   ├── elder/          # 老人档案（列表 + 详情）
│   │   ├── checkIn/        # 入住管理（列表 + 4步详情表单）
│   │   ├── reservation/    # 预约管理
│   │   ├── floor/          # 楼层可视化（只读浏览 + 楼层CRUD弹窗）
│   │   ├── room/           # 房间管理（CRUD + 床位查看弹窗）
│   │   ├── bed/            # 床位管理（CRUD + 状态管理）
│   │   ├── roomType/       # 房型管理
│   │   ├── arrange/        # 护理排班（列表 + 详情 + 执行/取消/改时弹窗）
│   │   │   └── components/ # 排班弹窗组件
│   │   │       ├── CancelDialog.vue
│   │   │       ├── ExecuteDialog.vue
│   │   │       └── TimeDialog.vue
│   │   ├── healthAssessment/  # 健康评估（列表 + 详情 + 图表）
│   │   │   └── components/
│   │   │       ├── AgeDistribution.vue  # 年龄分布堆叠柱状图
│   │   │       └── SystemDistribution.vue  # 系统健康雷达图
│   │   ├── level/             # 服务等级
│   │   ├── plan/              # 服务计划
│   │   ├── project/           # 服务项目
│   │   ├── serveOldPeople/    # 服务老人
│   │   ├── serveArrange/      # 临时服务排班
│   │   ├── contract/          # 合同管理
│   │   ├── device/            # 设备管理
│   │   ├── alertRule/         # 预警规则
│   │   ├── alertData/         # 预警数据
│   │   └── smartBed/          # 智能床位
│   └── components/            # 入住管理子组件
│       ├── ApplyForm.vue
│       ├── TransactForm.vue
│       ├── ConfigurationForm.vue
│       └── Family.vue
│   ├── dashboard/             # 工作台
│   └── ...
├── router/                 # 路由配置
│   ├── index.js            # 路由主配置
│   └── nursingHiddenRoutes.js  # 养老护理隐藏路由（详情页）
├── layout/                 # 布局组件
├── components/             # 公共组件
├── store/                  # 状态管理
│   └── modules/
│       └── nursing.js      # 护理字典集中管理（13种）
└── utils/                  # 工具函数
    ├── nursingDict.js      # 字典工具函数
    └── validate.js         # 表单校验（含身份证校验）
```

## 开发阶段记录

### 第一阶段（2026-06-26）— 基础搭建与客户入住

**目标**: 实现基础功能模块，包括工作台、老人档案、入住管理、预约管理

**完成内容**:

1. **工作台模块** (`dashboard/`)
   - 数据概览面板
   - 入住趋势图表
   - 服务排名列表

2. **老人档案模块** (`nursing/elder/`)
   - 老人档案列表页（`index.vue`）
   - 老人详情页（`details.vue`）
   - 增删改查功能
   - 状态标签（el-tag + 颜色编码）

3. **入住管理模块** (`nursing/checkIn/`)
   - 入住管理列表页（`index.vue`）
   - 入住详情页（`details.vue`）
   - 子组件：申请表单、办理表单、配置表单、家属信息
   - 入住申请、审核、办理流程

4. **预约管理模块** (`nursing/reservation/`)
   - 预约管理列表页（`index.vue`）
   - 预约查询、处理功能

5. **菜单与路由配置**
   - 初始化菜单 SQL 脚本（`sql/nursing_menu.sql`）
   - 动态路由（通过后端 `getRouters` 接口加载）
   - 隐藏路由配置（详情页通过 `nursingHiddenRoutes.js` 配置）
   - 统一详情页命名为 `details.vue`

6. **代码规范遵循**
   - 参考 codeRef 项目的模块结构和代码风格
   - 常量抽离、合理注释
   - 组件化拆分（复杂页面拆分为 components 子目录）

7. **基础设施**
   - Pinia Store 字典管理（13种护理字典）
   - 字典工具函数（`nursingDict.js`）
   - 表单校验工具（`validate.js`，含身份证校验）

**已删除的废弃文件**:
- `views/enterQuit/` - 旧入退住模块（已被 `nursing/checkIn` 替代）
- `views/client/` - 旧客户管理模块（已被 `nursing/elder` 替代）
- `views/appointment/` - 旧预约模块（已被 `nursing/reservation` 替代）
- `views/index.vue` - 旧首页（已被 `dashboard` 替代）
- `views/nursing/nursingprojectplan/` - 多余页面
- `views/nursing/plan/` - 多余页面（应在 serve 模块下）
- `views/nursing/level/` - 多余页面（应在 serve 模块下）
- `views/nursing/project/` - 多余页面（应在 serve 模块下）
- 对应的 API 文件

**路由配置说明**:

| 页面 | 路由路径 | 配置位置 |
|------|----------|----------|
| 工作台 | `/index` | 数据库 sys_menu |
| 老人档案列表 | `/nursing/elder/elderList` | 数据库 sys_menu |
| 老人详情页 | `/nursing/elder/details` | nursingHiddenRoutes.js |
| 入住管理列表 | `/nursing/elder/checkIn` | 数据库 sys_menu |
| 入住详情页 | `/nursing/checkIn/details` | nursingHiddenRoutes.js |
| 预约管理 | `/nursing/elder/reservation` | 数据库 sys_menu |

**注意事项**:
- 详情页等隐藏路由通过前端 `nursingHiddenRoutes.js` 配置（后端 `getRouters` 过滤了 `visible='1'` 的菜单）
- 隐藏路由使用独立路径，避免与菜单路由冲突
- 所有动态路由需配置 `permissions` 属性，与后端权限标识保持一致

---

### 第二阶段（2026-06-29）— 护理核心模块

**目标**: 完善楼层床位管理、护理排班、健康评估体系

**完成内容**:

1. **房型管理** (`nursing/roomType/`)
   - 房型列表页（`index.vue`）
   - 房型 CRUD（名称、状态、描述）
   - API: `src/api/nursing/roomType.js`

2. **楼层管理** (`nursing/floor/`)
   - 可视化楼层页面（`index.vue`）— 只读浏览模式
   - 楼层 Tab 切换 + 房间网格展示 + 床位状态可视化
   - 楼层 CRUD 弹窗（`components/AddFloor.vue`）
   - API: `src/api/nursing/floor.js`（分离了房间/床位 API）
   - 数据格式对齐：后端 `roomNo`/`bedNo`/`bedList` 嵌套结构适配
   - 床位状态补全：新增状态 3（预订/reserved）

3. **房间管理** (`nursing/room/`)
   - 房间列表页（`index.vue`）
   - 房间 CRUD（房间号、房型关联、状态、价格）
   - 床位查看弹窗
   - API: `src/api/nursing/room.js`

4. **床位管理** (`nursing/bed/`)
   - 床位列表页（`index.vue`）
   - 床位 CRUD（床位号、房间关联、状态管理）
   - 编辑/删除保护：已入住和维修中状态不可编辑删除
   - API: `src/api/nursing/bed.js`

5. **护理排班** (`nursing/arrange/`)
   - 排班列表（`index.vue`）— 待执行/已执行/已取消 Tab 切换
   - 排班详情页（`details.vue`）— 基本信息、执行项目、执行记录
   - 执行弹窗（`components/ExecuteDialog.vue`）— 执行时间 + 图片上传 + 备注
   - 取消弹窗（`components/CancelDialog.vue`）— 取消原因
   - 改时弹窗（`components/TimeDialog.vue`）— 重新选择执行时间
   - API: `src/api/nursing/arrange.js`（列表/详情/取消/执行/改时）

6. **健康评估** (`nursing/healthAssessment/`)
   - 评估列表（`index.vue`）— PDF 上传 + AI 分析报告
   - 评估详情（`details.vue`）— 基本信息、评估摘要、疾病风险、异常指标
   - 年龄分布图表（`components/AgeDistribution.vue`）— ECharts 堆叠柱状图
   - 系统分布图表（`components/SystemDistribution.vue`）— ECharts 雷达图
   - API: `src/api/nursing/healthAssessment.js`（含文件上传）

7. **架构决策**
   - 房间/床位采用「独立 CRUD 页面 + 楼层可视化并存」方案
   - 删除楼层模块下无用的 AddRoom.vue 和 AddBed.vue 组件
   - 后端 API 字段统一：`roomNo`/`bedNo`/`bedList`，移除前端对不存在字段的引用

**新增隐藏路由**:
| 页面 | 路由路径 | 配置位置 |
|------|----------|----------|
| 排班详情 | `/nursing/arrange/details` | nursingHiddenRoutes.js |
| 健康评估详情 | `/nursing/healthAssessment/details` | nursingHiddenRoutes.js |

---

### 第三阶段（2026-06-29）— 服务管理与合同

**目标**: 构建服务管理体系和合同管理

**完成内容**:

1. **服务等级管理** (`nursing/level/`)
   - 服务等级列表页（`index.vue`）
   - 服务等级 CRUD（等级名称、等级代码、描述、排序、状态）
   - 启用/禁用开关（el-switch）
   - API: `src/api/nursing/level.js`

2. **服务项目管理** (`nursing/project/`)
   - 服务项目列表页（`index.vue`）
   - 服务项目 CRUD（项目名称、服务类型、描述、服务时长、单价）
   - 服务类型：生活护理/医疗护理/康复护理/心理护理/其他服务
   - API: `src/api/nursing/project.js`

3. **服务计划管理** (`nursing/plan/`)
   - 服务计划列表页（`index.vue`）
   - 服务计划 CRUD（计划名称、描述、关联服务等级、排序、状态）
   - 启用/禁用开关（el-switch）
   - API: `src/api/nursing/plan.js`

4. **服务老人管理** (`nursing/serveOldPeople/`)
   - 服务老人列表页（`index.vue`）
   - 服务配置（老人、服务等级、服务计划、服务周期）
   - API: `src/api/nursing/serveOldPeople.js`

5. **临时服务排班** (`nursing/serveArrange/`)
   - 临时服务排班列表页（`index.vue`）
   - 手动安排临时性、计划外的服务任务
   - 状态流转：待执行→进行中→已完成，支持暂停/恢复
   - API: `src/api/nursing/serveArrange.js`

6. **合同管理** (`nursing/contract/`)
   - 合同列表页（`index.vue`）
   - 合同 CRUD（合同编号、合同名称、老人、服务等级、金额、起止日期）
   - 合同详情弹窗
   - 合同续签功能（仅已生效状态可续签）
   - API: `src/api/nursing/contract.js`

7. **职责区分**
   - **护理排班**：护理计划自动生成的任务执行跟踪（已有模块）
   - **临时服务排班**：手动安排临时性、计划外的服务任务（新增模块）

8. **字典扩展**
   - 新增字典类型：合同状态(`nursing_contract_status`)、服务类型(`nursing_serve_type`)、服务状态(`nursing_serve_status`)
   - 更新 `src/utils/nursingDict.js` 添加字典映射

9. **菜单与权限**
   - 更新 `sql/nursing_menu.sql`，添加服务管理二级目录及子菜单
   - 服务管理菜单包含：服务等级、服务项目、服务计划、服务老人、临时服务排班
   - 添加合同管理菜单到护理管理模块

**修复的问题**:
- 修复状态切换接口不存在导致的 "Request method 'PUT' not supported" 错误
- 修复 el-switch 状态类型不匹配导致的无限弹窗循环问题

---

### 第四阶段（2026-06-29）— 智能监测与优化

**目标**: 接入物联网设备、完善预警体系、智能床位监测

**完成内容**:

1. **设备管理** (`nursing/device/`)
   - 设备列表页（`index.vue`）
   - 设备 CRUD（设备名称、编号、类型、绑定状态、在线状态）
   - 设备详情弹窗
   - API: `src/api/nursing/device.js`

2. **预警规则** (`nursing/alertRule/`)
   - 预警规则列表页（`index.vue`）
   - 规则 CRUD（规则名称、编码、设备类型、监测指标、阈值条件、预警级别）
   - 启用/禁用开关
   - API: `src/api/nursing/alertRule.js`

3. **预警数据** (`nursing/alertData/`)
   - 预警数据列表页（`index.vue`）
   - 预警统计卡片（未处理、高危、今日、本周）
   - 预警处理弹窗（已处理/忽略）
   - 批量处理和批量忽略功能
   - API: `src/api/nursing/alertData.js`

4. **智能床位** (`nursing/smartBed/`)
   - 智能床位监测页（`index.vue`）
   - 床位状态统计（在床、离床、异常、设备在线数）
   - 卡片视图和列表视图切换
   - 床位详情弹窗（实时数据展示）
   - API: `src/api/nursing/smartBed.js`

5. **菜单与权限**
   - 更新 `sql/nursing_menu.sql`，添加智能监测模块菜单
   - 设备管理、预警规则、预警数据、智能床位四个子菜单

**新增 API 文件**:
| 文件 | 说明 |
|------|------|
| device.js | 设备管理接口 |
| alertRule.js | 预警规则接口 |
| alertData.js | 预警数据接口 |
| smartBed.js | 智能床位接口 |

---

### 第五阶段（2026-06-29）— 系统优化

**目标**: 性能优化、安全加固、数据大屏

**完成内容**:

1. **性能优化**
   - 手动分包：`vite.config.js` 添加 `manualChunks`，将 vue/vue-router/pinia、element-plus/icons、echarts 拆分为独立 chunk
   - 缓存淘汰：`tagsView.js` 添加 `MAX_CACHED_VIEWS=30` / `MAX_VISITED_VIEWS=50` 上限，FIFO 淘汰策略
   - Map 查找：`nursing.js` 字典 store 增加 `dictMaps`（Map 缓存），`getDictLabel`/`getDictTagType` 从 O(n) 降为 O(1)
   - 请求取消：`request.js` 增加 `AbortController` 管理器，同 URL 新请求自动取消旧请求，避免竞态覆盖
   - 路由加载优化：`permission.js` 的 `loadView` 从 O(n) 遍历改为预构建 `viewMap` 对象，O(1) 查找

2. **安全加固**
   - iframe 沙箱：`InnerLink/index.vue` 添加 `sandbox="allow-scripts allow-same-origin allow-forms allow-popups"`
   - PII 脱敏：`validate.js` 新增 `maskIdCard`、`maskPhone`、`maskName` 工具函数
   - 协议白名单：`isExternal` 收紧为仅允许 `http/https`
   - XSS 清洗：`permission.js` 路由守卫增加 `sanitizeTitle`
   - 数据脱敏应用：入住列表/详情、健康评估列表/详情、预约列表等关键页面

3. **数据大屏** (`dataScreen/`)
   - 全屏深色主题大屏页面，三栏布局
   - 6 大可视化模块：月度入退住趋势、护理等级分布、楼层入住率、实时动态流、预警趋势、服务类型占比、年龄分布
   - 数字滚动动画 + 全屏模式切换 + 实时时钟
   - 路由：`/data-screen`

**新增文件**:
| 文件 | 说明 |
|------|------|
| `src/views/dataScreen/index.vue` | 数据大屏主页面 |
| `src/views/dataScreen/constants.js` | 大屏模拟数据 |
| `src/views/dataScreen/chartUtils.js` | ECharts 图表配置 |

---

### 第六阶段（2026-06-30）— P0级数据一致性修复

**目标**: 修复业务分析报告中识别的P0级数据一致性问题，统一字典映射、状态体系和前后端数据格式

**完成内容**:

1. **P0-1: plan_status 字典映射错误**
   - 问题：`plan_status` 错误映射到 `sys_normal_disable`（启用/禁用），显示"正常/停用"而非业务状态
   - 修复：新增 `nursing_plan_status` 字典（待执行/进行中/已完成/已暂停）
   - 影响：护理计划、服务计划

2. **P0-2: 家属关系字典值不匹配**
   - 问题：SQL 字典值为中文，前端使用数字 0-4，字典查找失败
   - 修复：统一 `nursing_family_relation` 字典值为数字编码（0-子女、1-配偶、2-父母、3-兄弟姐妹、4-其他）
   - 影响：老人档案-家属信息、入住管理-家属信息

3. **P0-3: 护理等级字典值偏移**
   - 问题：SQL 字典值为 1-4，前端使用 0-3，等级显示错位
   - 修复：统一 `nursing_level` 字典值为 0-3（0-自理、1-半自理、2-失能、3-特护）
   - 影响：老人档案、入住管理、护理计划

4. **P0-4: 智能床位状态语义冲突**
   - 问题：智能床位 bedStatus 与 bed_status 字典语义冲突（0=在床 vs 0=空闲）
   - 修复：新增 `nursing_bed_monitor_status` 字典（0-在床、1-离床、2-异常、3-空闲）
   - 影响：智能床位

5. **P0-5: 告警级别标签不一致**
   - 问题：前端硬编码「低/中/高」，数据库字典为「一般/重要/紧急」，标签不统一
   - 修复：统一使用 `alert_level` 字典，新增 `nursing_alert_handle_status` 字典管理处理状态
   - 影响：预警规则、预警数据

6. **P0-6: 护理排班和服务排班状态体系统一**
   - 问题：护理排班硬编码状态，服务排班使用字典，两套体系不统一
   - 修复：新增 `nursing_arrange_status` 字典统一护理排班状态（0-待执行、1-进行中、2-已完成、3-已取消）
   - 影响：护理排班、临时服务排班

**新增字典类型**:
- `nursing_plan_status` - 计划状态
- `nursing_bed_monitor_status` - 床位监测状态
- `nursing_alert_handle_status` - 预警处理状态
- `nursing_arrange_status` - 护理排班状态

---

### 第七阶段（2026-06-30）— 功能补齐与联动

**目标**: 实现设备-床位双向绑定、入住-床位状态联动、预约状态自动流转、健康评估-入住联动、老人详情真实数据、统一排班状态体系、清理冗余代码

**已完成内容**:

1. **设备-床位绑定功能** ✅
   - **床位管理** (`bed/index.vue`)：新增"绑定设备"按钮和弹窗，支持绑定/更换设备操作
   - **设备管理** (`device/index.vue`)：新增"绑定床位"和"解绑"按钮，实现设备与床位的双向关联
   - API: `bindDeviceBed`（绑定）、`unbindDevice`（解绑）

2. **入住-床位状态联动** ✅
   - **入住管理** (`checkIn/index.vue`)：退住操作时同步更新床位状态为空闲
   - 使用 `Promise.all` 同时执行入住状态更新和床位状态更新
   - 确保数据一致性：退住成功时床位自动恢复为空闲状态

3. **合同生命周期管理完善** ✅
   - **合同管理** (`contract/index.vue`)：新增"签署"和"终止"操作按钮
   - 状态流转：待签署(0) → 已生效(1) → 已终止(3)
   - 使用 `nursing_contract_status` 字典统一管理合同状态

4. **清理冗余代码** ✅
   - **菜单SQL清理**：删除护理项目计划（nursingprojectplan）相关菜单配置
   - **快捷入口修复**：修复 dashboard 中的废弃路径，更新为当前有效路径，新增智能床位入口

5. **预约状态自动流转** ✅
   - **预约管理** (`reservation/index.vue`)：实现前端定时检查机制（每分钟轮询），对超过预约时间30分钟的待报道预约自动标记为"已过期"
   - 状态流转：待报道(0) → 已完成(1) / 已取消(2) / 已过期(3)

6. **健康评估→入住联动** ✅
   - **入住管理**：列表中新增"评估建议"列，显示健康评估的"建议入住"标记（0=建议入住，1=不建议）
   - **健康评估**：已有"建议入住"字段（`suggestionForAdmission`），评估结果中自动生成建议
   - 入住办理时可参考健康评估结果，实现评估与入住的业务联动

7. **老人详情页真实数据** ✅
   - **老人详情** (`elder/details.vue`)：familyList 和 checkInRecordList 对接真实API，从 `getElder` 接口获取嵌套数据
   - 删除注释中的"模拟数据"标记，确保家属信息列表和入住记录列表从后端接口获取真实数据

8. **统一排班状态体系** ✅
   - **护理排班**：使用 `nursing_arrange_status` 字典管理状态
   - **临时服务排班**：使用 `nursing_serve_status` 字典管理状态，移除硬编码的 statusTypes/statusLabels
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

### 第八阶段（2026-07-01）— 数据真实性改造

**目标**: 实现工作台和数据大屏从模拟数据到真实API对接，包括智能床位实时数据接入、设备状态更新及预警联动

**完成内容**:

1. **工作台聚合数据API**
   - 新增 `src/api/nursing/dashboard.js`，提供 7 个聚合统计接口
   - TopPanel/MiddleChart/RankList 全部对接真实API
   - 支持时间维度切换（今日/本周）
   - 数据降级处理：API失败时使用默认模拟数据

2. **数据大屏API对接**
   - 新增 `src/api/nursing/dataScreen.js`，提供 8 个大屏统计接口
   - 30秒定时刷新机制
   - Promise.all 并行加载，提高加载效率

3. **智能床位实时数据**
   - 接入 getBedRealtimeData 和 getBedHistoryData API
   - 5秒定时刷新实时监测数据
   - 新增历史数据图表（心率/呼吸趋势）

4. **设备实时状态更新**
   - 10秒定时刷新设备在线状态
   - 仅更新状态字段，避免全量重渲染

---

### 第九阶段（2026-07-01）— 架构优化

**目标**: 解决结构性问题，提升可维护性，完善代码规范

**完成内容**:

1. **菜单结构重组**
   - "护理服务" 重命名为 "护理配置"
   - "服务管理" 重命名为 "增值服务"
   - 新增 "智能监测" 二级目录（设备管理、智能床位）
   - 告警管理统一到 "告警管理"目录（告警数据、告警规则）

2. **字典系统统一**
   - 合同状态、预约状态使用字典替代硬编码
   - 新增设备绑定状态、设备在线状态字典
   - device/index.vue 全面使用字典管理状态显示

3. **isEmergency 类型修复**
   - Family.vue 和 details.vue 统一使用数字 0/1
   - 避免布尔值与数字混用导致的数据问题

4. **图片上传改造**
   - ExecuteDialog.vue 使用通用 ImageUpload 组件
   - 对接 /common/upload 接口，替换 base64 本地存储

---

### 第十阶段（2026-07-02）— 前后端字段对齐与Bug修复

**目标**: 参考 API_ALIGNMENT_REPORT.md 和 API_ALIGNMENT_PLAN.md，完成前端与后端的全面字段对齐和运行时Bug修复

**完成内容**:

1. **字段名称统一对齐**
   - 床位：bedNumber → bedNo
   - 预约：mobile → phone，type → reservationType
   - 合同：oldPeopleId → elderId，oldPeopleName → elderName，amount → totalAmount
   - 排班：nursingName → nurseName
   - 告警：alertLevel → level，handleStatus → status

2. **状态值与后端对齐**
   - 入住状态、排班状态、设备类型等状态值统一

3. **接口路径修正**
   - 仪表盘：stats → stat，checkInTrend → trend 等
   - 排班：/arrange → /nursingPlan
   - 告警：/alertData → /elderAlert

4. **下拉框数据源与字段修复**
   - 房型管理：从字典改为 listRoomTypeAll API
   - 房间/床位/楼层：房型下拉框字段 roomTypeName → name
   - 服务老人/合同/计划：等级下拉框 levelName → name
   - 服务排班：项目下拉框 projectName → name

5. **管理页面字段全面对齐**
   - 护理等级：levelName → name，新增 fee，status 修正
   - 护理项目：projectName → name，sortOrder → orderNo，新增 unit，status 修正

6. **运行时Bug修复**
   - Family.vue 语法错误（括号不匹配
   - roomTypeOptions / multiple 等未定义变量
   - Dashboard KeepAlive 生命周期问题
   - RankList 空数据报错
   - request.js CanceledError 未捕获错误

---

## 部署说明

### 环境要求

- Node.js >= 16
- pnpm 或 npm 或 yarn

### 安装依赖

```bash
pnpm install
```

### 开发模式

```bash
pnpm dev
```

### 生产构建

```bash
pnpm build:prod
```

### 数据库初始化

执行 `sql/nursing_menu.sql` 初始化养老护理模块的菜单和字典数据。

## 项目版本

- **版本**: v10.0
- **状态**: 十大阶段已全部完成
- **最后更新**: 2026-07-02