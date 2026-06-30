# 中州养老管理平台 — 业务模块完整性分析报告

> **分析范围**: 19 个业务模块 + 3 个子系统（工作台/数据大屏/字典）
> **分析日期**: 2026-06-29
> **项目版本**: v7.0（五大阶段全部完成）

---

## 一、模块全景图

```
养老护理 (nursing)
│
├── 基础数据 (ParentView)
│   ├── 楼层管理 (floor)          — 楼层 CRUD + 可视化只读浏览
│   ├── 房型管理 (roomType)       — 房型 CRUD
│   ├── 房间管理 (room)           — 房间 CRUD → 关联房型 + 楼层
│   └── 床位管理 (bed)            — 床位 CRUD → 关联房间 + 状态
│
├── 老人管理 (ParentView)
│   ├── 老人档案 (elder)          — 老人 CRUD + 家属 + 健康档案
│   ├── 入住管理 (checkIn)        — 申请→审核→办理→配置 4步流程
│   └── 健康评估 (healthAssessment)— PDF上传 + AI分析 + 图表
│
├── 护理服务 (ParentView)
│   ├── 护理项目 (project)        — 服务项目 CRUD（类型/时长/单价）
│   ├── 护理计划 (plan)           — 服务计划 CRUD（关联等级）
│   ├── 护理等级 (level)          — 等级 CRUD（排序/状态）
│   └── 项目计划 (nursingprojectplan) — ⚠️ 页面已删除但SQL仍残留
│
├── 护理排班 (arrange)            — 计划自动生成任务 → 执行/取消/改时
│
├── 服务管理 (ParentView)
│   ├── 服务等级 (level)          — ⚠️ 与护理等级同名不同模块
│   ├── 服务计划 (plan)           — ⚠️ 与护理计划同名不同模块
│   ├── 服务项目 (project)        — ⚠️ 与护理项目同名不同模块
│   ├── 服务老人 (serveOldPeople) — 老人+等级+计划+周期 配置
│   └── 临时服务排班 (serveArrange)— 手动安排临时服务
│
├── 合同管理 (contract)           — 合同 CRUD + 续签
│
├── 预约管理 (reservation)        — 参观/探访预约
│
├── 告警管理 (ParentView)
│   ├── 告警数据 (alertData)      — 预警列表 + 处理/忽略 + 批量
│   └── 告警规则 (alertRule)      — 规则 CRUD + 阈值
│
└── 智能监测
    ├── 设备管理 (device)         — 设备 CRUD + 绑定状态
    └── 智能床位 (smartBed)       — 实时监测 + 生命体征
```

---

## 二、业务关系与数据流向

### 2.1 核心业务流程图

```
                    ┌─────────────┐
                    │  预约管理    │
                    │ (参观/探访)  │
                    └──────┬──────┘
                           │ 意向转化
                           ▼
┌──────────┐   创建   ┌──────────┐   4步流程   ┌──────────┐
│ 老人档案  │────────▶│ 入住管理  │──────────▶ │ 床位分配  │
│ (elder)  │         │ (checkIn)│            │ (bed)    │
└──────────┘         └────┬─────┘            └────┬─────┘
                          │                       │
                          │  关联                │ 绑定
                          ▼                       ▼
                   ┌──────────┐            ┌──────────┐
                   │ 健康评估  │            │ 房间管理  │
                   │(healthAssess)          │ (room)    │
                   └──────────┘            └───────────┘
                          │
                          │ 决定护理等级
                          ▼
                   ┌──────────┐     自动生成     ┌──────────┐
                   │ 护理等级  │────────────────▶│ 护理排班  │
                   │ (level)  │                 │ (arrange)│
                   └──────────┘                 └────┬─────┘
                                                     │
                          ┌──────────────────────────┤
                          │                          │
                          ▼                          ▼
                   ┌──────────┐              ┌──────────┐
                   │ 服务老人  │              │ 服务排班  │
                   │(serveOld│              │(serveArr) │
                   │ People) │              └───────────┘
                   └────┬────┘
                        │
                        ▼
                   ┌──────────┐     签订     ┌──────────┐
                   │ 合同管理  │───────────▶ │ 服务执行  │
                   │(contract)│              │ (线下)    │
                   └──────────┘              └──────────┘

  ┌─────────────────────────────────────────────────────┐
  │                  智能监测闭环                         │
  │                                                     │
  │  床位 ──绑定──▶ 设备 ──监测──▶ 预警规则               │
  │    │                                    │           │
  │    │ 实时数据                            │ 触发       │
  │    ▼                                    ▼           │
  │  智能床位 ◄──────────────────── 预警数据 ◄──────────┘
  └─────────────────────────────────────────────────────┘
```

### 2.2 模块间引用关系矩阵

| 源模块 | 引用模块 | 引用方式 | 字段 |
|--------|---------|---------|------|
| elder | checkIn | 老人ID | elderId |
| elder | healthAssessment | 老人ID | elderId |
| elder | serveOldPeople | 老人ID | elderId |
| checkIn | bed | 床位ID | bedNo |
| checkIn | level | 护理等级 | nursingLevel |
| checkIn | room | 房间号 | roomNo |
| checkIn | plan | 服务计划 | planId |
| room | bed | 房间ID | roomId |
| room | roomType | 房型ID | roomTypeId |
| floor | room | 楼层ID | floorId |
| bed | device | 床位ID | bedId |
| bed | smartBed | 床位ID | bedId |
| level | plan | 等级ID | levelId |
| plan | project | 项目ID | projectId |
| plan | serveOldPeople | 计划ID | planId |
| project | serveArrange | 项目ID | projectId |
| arrange | bed | 床位ID | bedId |
| arrange | elder | 老人ID | elderId |
| serveArrange | serveOldPeople | 服务ID | serveId |
| serveArrange | project | 项目ID | projectId |
| contract | elder | 老人ID | elderId |
| contract | level | 等级ID | levelId |
| alertRule | device | 设备类型 | deviceType |
| alertData | alertRule | 规则ID | ruleId |
| alertData | device | 设备ID | deviceId |
| alertData | smartBed | 床位ID | bedId |
| smartBed | bed | 床位ID | bedId |
| smartBed | floor | 楼层ID | floorId |

---

## 三、状态机分析

### 3.1 入住状态 (check_in_status) — 最复杂的业务流程

```
数据库字典: nursing_check_in_status
  0: 待审核 (warning)
  1: 已审核 (primary)
  2: 已入住 (success)
  3: 已退住 (info)
  4: 已拒绝 (danger)

期望状态流转:
  待审核 ──审核──▶ 已审核 ──办理──▶ 已入住 ──退住──▶ 已退住
    │                  │
    │  ──拒绝──▶ 已拒绝
    │
    └───撤回──▶ (无对应状态)

⚠️ 问题:
  - checkIn/details.vue 的4步流程是"申请→家属→配置→办理"
  - 但没有看到"审核"和"拒绝"的前端页面
  - 数据库有5个状态，前端只有1个列表页(index.vue)
  - 缺少审核/拒绝的操作按钮和弹窗
```

### 3.2 预约状态 (reservation_status)

```
数据库字典: nursing_reservation_status
  0: 待报道 (warning)
  1: 已完成 (success)
  2: 已取消 (info)
  3: 已过期 (danger)

状态流转:
  待报道 ──完成──▶ 已完成
    │
    ├───取消──▶ 已取消
    │
    └───超时──▶ 已过期 (需定时任务)

⚠️ 问题:
  - "已过期"需要定时任务自动更新，前端无此机制
  - reservation/index.vue 有"处理"按钮，但未明确处理逻辑
```

### 3.3 床位状态 (bed_status)

```
数据库字典: nursing_bed_status
  0: 空闲 (success)
  1: 已入住 (primary)
  2: 维修中 (warning)
  3: 预订 (info)

状态流转:
  空闲 ◄──退住── 已入住
    │              │
    │──维修中──▶ 维修中
    │              │
    │◀─完成─ 维修中
    │
    └──预订──▶ 预订 ──入住──▶ 已入住

⚠️ 问题:
  - bed/index.vue 有状态切换功能
  - 但入住后床位状态不会自动变为"已入住"(需checkIn联动)
  - 退住后床位状态不会自动恢复为"空闲"(需checkIn联动)
```

### 3.4 排班状态 (arrange status)

```
硬编码状态 (非字典):
  1: 待执行 (warning)
  2: 已执行 (success)
  3: 已取消 (danger)

状态流转:
  待执行 ──执行──▶ 已执行
    │
    └───取消──▶ 已取消

⚠️ 问题:
  - 状态硬编码在 arrange/details.vue 中，未使用字典
  - 数据库无对应的 nursing_arrange_status 字典
  - 缺少"进行中"状态（与 serveArrange 的"进行中"不一致）
```

### 3.5 服务状态 (serve_status)

```
数据库字典: nursing_serve_status
  0: 待执行 (warning)
  1: 进行中 (primary)
  2: 已完成 (success)
  3: 已取消 (info)
  4: 已暂停 (danger)

状态流转:
  待执行 ──开始──▶ 进行中 ──完成──▶ 已完成
    │                  │
    ├───暂停──▶ 已暂停 ◀──┤
    │                  │
    └───取消──▶ 已取消

✅ 状态完整，有对应的状态机
```

### 3.6 合同状态 (contract_status)

```
数据库字典: nursing_contract_status
  0: 待签署 (warning)
  1: 已生效 (success)
  2: 已到期 (info)
  3: 已终止 (danger)

状态流转:
  待签署 ──签署──▶ 已生效
    │                  │
    │                  ├──到期──▶ 已到期
    │                  │       │
    │                  │       └──续签──▶ 已生效 (循环)
    │                  │
    │                  └──终止──▶ 已终止
    │
    └───取消──▶ (无对应状态，应为"已终止"或新增)

⚠️ 问题:
  - 合同列表页只有"续签"操作，缺少"签署"/"终止"按钮
  - 合同详情中未展示状态流转历史
```

### 3.7 预警处理状态 (handle_status)

```
硬编码状态 (非字典):
  0: 未处理
  1: 已处理
  2: 已忽略

⚠️ 问题:
  - alertData/index.vue 完全硬编码，未使用数据库字典
  - 数据库有 nursing_alert_level 字典但未被使用
  - 缺少"处理中"中间状态
```

---

## 四、严重问题清单

### 🔴 P0 — 数据一致性与业务逻辑错误

| # | 模块 | 问题描述 | 影响 |
|---|------|---------|------|
| 1 | **字典系统** | `nursingDict.js` 的 `plan_status` 映射到 `sys_normal_disable`（启用/禁用），但护理计划/服务计划/项目计划需要的是业务状态（已完成/执行中/已暂停）。**3个计划模块的状态字典完全用错了**。 | 所有计划模块的状态显示和筛选都是错的 |
| 2 | **家属关系** | `nursing_menu.sql` 中 `nursing_family_relation` 字典的 `dict_value` 是中文（'子女','配偶'），但 `Family.vue` 硬编码的值是 '0','1','2','3'。**值完全不匹配**。 | 家属关系选择后保存/回显都会出错 |
| 3 | **护理等级** | `nursing_menu.sql` 中 `nursing_level` 字典值为 `'1','2','3','4'`（字符串），但 `ConfigurationForm.vue` 硬编码值为 `'0','1','2','3'`。**值偏移且不一致**。 | 入住配置中选择护理等级会保存错误的值 |
| 4 | **床位状态语义** | `bed_status` 字典中 `'0'=空闲, '1'=已入住`，但 `smartBed/index.vue` 硬编码 `'0'=在床, '1'=离床, '2'=异常, '3'=空闲`。**两套完全不同的语义**。 | 智能床位的床位状态显示全部错误 |
| 5 | **告警级别** | `alertData/index.vue` 硬编码 `'0'=低危, '1'=中级, '2'=高危`，而数据库字典 `nursing_alert_level` 是 `'0'=一般, '1'=重要, '2'=紧急`。**标签和含义都不一致**。 | 告警级别显示错误，可能误导工作人员 |
| 6 | **排班状态** | `arrange/details.vue` 硬编码 `{1:'待执行', 2:'已执行', 3:'已取消'}`，但数据库中无对应字典。`serveArrange` 使用 `nursing_serve_status`（0-4共5个状态）。**两个排班的状态体系不一致**。 | 护理排班和服务排班的状态无法统一管理和展示 |

### 🟠 P1 — 缺失功能与不完整实现

| # | 模块 | 问题描述 | 影响 |
|---|------|---------|------|
| 7 | **入住审核/拒绝** | 数据库有5个入住状态（含已审核/已拒绝），但前端 `checkIn/index.vue` 没有审核/拒绝按钮和弹窗。4步流程只是"申请→配置"的单向流程。 | 入住管理的审核流程形同虚设 |
| 8 | **退住流程** | 入住状态有"已退住"，但没有任何页面提供退住操作。checkIn/index.vue 只有"查看"按钮，没有"退住"操作。 | 老人无法办理退住 |
| 9 | **合同签署/终止** | 合同状态有4种，但列表页只有"续签"按钮。缺少"签署"、"终止"操作入口。 | 合同生命周期管理不完整 |
| 10 | **预约处理** | reservation/index.vue 有"处理"按钮，但未明确处理逻辑（完成/取消/过期）。缺少过期的定时任务机制。 | 预约状态无法自动流转 |
| 11 | **项目计划页面** | `sql/nursing_menu.sql` 中仍有 `nursingprojectplan` 菜单和按钮权限，但 `src/views/nursing/nursingprojectplan/` 目录已被删除。 | 菜单点击404 |
| 12 | **设备-床位绑定** | 设备管理有绑定状态字段，但无绑定/解绑操作界面。bed/index.vue 也无设备绑定入口。 | 设备无法实际绑定到床位 |
| 13 | **预警规则-设备联动** | alertRule 定义了设备类型和阈值，但 alertData 的预警数据是硬编码模拟的，没有真实的设备数据接入和预警触发机制。 | 预警系统无实际数据 |
| 14 | **智能床位实时数据** | smartBed/index.vue 的 `getBedRealtimeData` 和 `getBedHistoryData` 已导入但未使用。实时生命体征数据无来源。 | 智能床位页面显示静态模拟数据 |
| 15 | **工作台数据** | dashboard 的 `constants.js` 100% 是硬编码模拟数据，无任何API调用。 | 工作台数据与业务无关 |
| 16 | **数据大屏数据** | dataScreen 的 `constants.js` 100% 是硬编码模拟数据，无API对接。 | 大屏数据不真实 |

### 🟡 P2 — 代码质量与维护性问题

| # | 模块 | 问题描述 | 影响 |
|---|------|---------|------|
| 17 | **字典未使用** | 至少 8 个页面硬编码了本应使用字典的值（gender, nursingLevel, relation, bedStatus, alertLevel, handleStatus, admitStatus 等）。 | 维护成本高，改字典要改多处 |
| 18 | **isEmergency 类型不一致** | Family.vue 存储 `true/false` 布尔值，details.vue 编辑时映射 `=== 1` 为布尔，提交时又发布尔。后端可能期望 `0/1` 数字。 | 可能导致保存失败或类型错误 |
| 19 | **图片上传无服务器** | ExecuteDialog.vue 的 `<el-upload action="">` 无服务器地址，图片转为 base64 存本地。如果后端期望文件上传则无效。 | 执行记录的图片无法保存 |
| 20 | **冗余导入** | alertData 导入了 `getAlertData` 和 `getUnhandleCount` 但未使用；smartBed 导入了 `getSmartBed`, `getBedRealtimeData`, `getBedHistoryData`, `getBedStatusOverview` 但未使用。 | 代码冗余，增加打包体积 |
| 21 | **批量处理参数不一致** | 单条处理发送 `{id, handleStatus, handleResult}` 对象，批量处理发送 `(ids, handleResult)` 两个参数。API 签名不一致。 | 批量处理可能调用失败 |
| 22 | **日期格式化冗余** | TimeDialog.vue 对已是 `YYYY-MM-DD HH:mm:ss` 格式的日期再次调用 `dayjs().format()`。 | 轻微性能浪费 |
| 23 | **魔法数字** | smartBed 的生命体征阈值（心率50-120, 呼吸8-30）硬编码在组件中，未接入 alertRule 配置。 | 阈值修改需改代码 |
| 24 | **快捷入口路径过时** | dashboard 的 `QUICK_ENTRIES` 中有 `/appointment/comeVisit` 和 `/enterQuit/enter` 等已废弃路径。 | 快捷入口点击404 |

### 🔵 P3 — 架构与设计问题

| # | 模块 | 问题描述 | 影响 |
|---|------|---------|------|
| 25 | **服务管理 vs 护理服务** | "护理服务"和"服务管理"两个 ParentView 下的子菜单名完全相同（level, plan, project），只是前缀不同（护理vs服务）。**菜单命名混乱，用户困惑**。 | UX问题，语义不清 |
| 26 | **设备管理重复** | `sql/nursing_menu.sql` 中设备管理出现了两次：一次在"基础数据"下（line 74），一次在"智能监测"下（line 294）。**两个菜单指向同一个组件**。 | 菜单重复 |
| 27 | **告警管理 vs 预警规则** | "告警管理" ParentView 下有 alertData/alertRule，"智能监测"下又有 alertRule/alertData/smartBed。**预警模块被拆分到两个父菜单下**。 | 功能重复，结构混乱 |
| 28 | **预约管理路径** | `nursingHiddenRoutes.js` 中 checkIn 的 `activeMenu` 指向 `/nursing/elder/checkIn`，但实际路由是 `/nursing/checkIn`。 | 面包屑高亮错误 |
| 29 | **老人详情页嵌套数据** | elder/details.vue 的 familyList 和 checkInRecordList 注释写着"模拟数据"，暗示后端接口未返回这些嵌套数据。 | 详情展示不完整 |
| 30 | **数据大屏与工作台功能重叠** | dataScreen 和 dashboard 都有入退住趋势、护理等级分布等图表。**两套独立的模拟数据和配置**。 | 维护重复 |

---

## 五、模块完整性评分

| 模块 | CRUD | 详情 | 状态机 | 跨模块 | 字典一致性 | 完整性 |
|------|------|------|--------|--------|-----------|--------|
| 老人档案 | ✅ | ✅ | ✅ | ✅ | ✅ | 95% |
| 入住管理 | ✅ | ✅ | ❌ | ✅ | ⚠️ | 70% |
| 预约管理 | ✅ | ❌ | ⚠️ | ⚠️ | ✅ | 65% |
| 健康评估 | ✅ | ✅ | ✅ | ✅ | ⚠️ | 80% |
| 楼层管理 | ✅ | ❌ | ✅ | ✅ | ✅ | 85% |
| 房型管理 | ✅ | ❌ | ✅ | ✅ | ✅ | 85% |
| 房间管理 | ✅ | ❌ | ✅ | ✅ | ✅ | 85% |
| 床位管理 | ✅ | ❌ | ✅ | ✅ | ⚠️ | 80% |
| 护理排班 | ✅ | ✅ | ❌ | ✅ | ❌ | 65% |
| 服务等级 | ✅ | ❌ | ✅ | ✅ | ✅ | 90% |
| 服务项目 | ✅ | ❌ | ✅ | ✅ | ✅ | 90% |
| 服务计划 | ✅ | ❌ | ❌ | ✅ | ❌ | 70% |
| 服务老人 | ✅ | ❌ | ✅ | ✅ | ✅ | 85% |
| 临时服务排班 | ✅ | ❌ | ✅ | ✅ | ✅ | 85% |
| 合同管理 | ✅ | ❌ | ❌ | ✅ | ✅ | 65% |
| 设备管理 | ✅ | ⚠️ | ✅ | ✅ | ✅ | 70% |
| 预警规则 | ✅ | ❌ | ✅ | ✅ | ❌ | 65% |
| 预警数据 | ✅ | ❌ | ❌ | ✅ | ❌ | 60% |
| 智能床位 | ✅ | ⚠️ | ✅ | ✅ | ❌ | 60% |
| 工作台 | ✅ | - | - | ❌ | - | 30% |
| 数据大屏 | ✅ | - | - | ❌ | - | 30% |

---

## 六、推荐开发路线图

### 第六阶段（P6）— 业务闭环修复（优先级最高）

**目标**: 修复所有 P0/P1 级别问题，确保核心业务流程完整可用

| 序号 | 任务 | 涉及模块 | 工作量 |
|------|------|---------|--------|
| 1 | **修复字典值不一致**：对齐 Family.vue 家属关系、ConfigurationForm.vue 护理等级、smartBed 床位状态、alertData 告警级别为数据库字典 | Family.vue, ConfigurationForm.vue, smartBed/index.vue, alertData/index.vue | 2天 |
| 2 | **修复 plan_status 字典映射**：新增 `nursing_plan_status` 字典（待执行/进行中/已完成/已暂停），替换 `sys_normal_disable` | nursingDict.js, sql/nursing_menu.sql, plan/index.vue, serveArrange/index.vue | 1天 |
| 3 | **完善入住审核流程**：在 checkIn/index.vue 添加审核/拒绝按钮和弹窗，实现待审核→已审核→已入住→已退住完整状态机 | checkIn/index.vue, checkIn API | 2天 |
| 4 | **实现退住功能**：checkIn/index.vue 添加退住操作，退住后自动更新床位状态为"空闲" | checkIn/index.vue, bed API | 1天 |
| 5 | **完善合同生命周期**：添加签署/终止按钮，合同到期自动提醒 | contract/index.vue | 1天 |
| 6 | **护理排班状态字典化**：新增 `nursing_arrange_status` 字典，替换硬编码 | nursingDict.js, sql/nursing_menu.sql, arrange/index.vue, arrange/details.vue | 1天 |
| 7 | **告警数据字典化**：alertData 使用 `nursing_alert_level` 和新建 `nursing_alert_handle_status` 字典 | alertData/index.vue, nursingDict.js | 1天 |

**预计工期**: 约 9 个工作日

---

### 第七阶段（P7）— 功能补齐与联动

**目标**: 补齐缺失功能，实现模块间数据联动

| 序号 | 任务 | 涉及模块 | 工作量 |
|------|------|---------|--------|
| 1 | **设备-床位绑定**：bed/index.vue 添加绑定设备入口，device/index.vue 添加绑定床位入口 | bed/index.vue, device/index.vue | 2天 |
| 2 | **入住→床位状态联动**：checkIn 办理成功后自动将床位状态改为"已入住"；退住后自动恢复"空闲" | checkIn API, bed API | 1天 |
| 3 | **预约状态自动流转**：实现超时自动过期逻辑（前端轮询+后端定时任务） | reservation API | 2天 |
| 4 | **健康评估→入住联动**：healthAssessment 的"建议入住"标记可在 checkIn 列表中可见 | healthAssessment, checkIn | 2天 |
| 5 | **老人详情页真实数据**：elder/details.vue 的 familyList 和 checkInRecordList 对接真实API | elder API | 1天 |
| 6 | **清理冗余代码**：删除 nursingprojectplan 菜单SQL残留、废弃快捷入口路径、未使用的导入 | sql/nursing_menu.sql, dashboard/constants.js, 各页面 | 1天 |
| 7 | **统一排班状态体系**：arrange 和 serveArrange 共用同一套状态字典 | arrange/, serveArrange/ | 1天 |

**预计工期**: 约 10 个工作日

---

### 第八阶段（P8）— 数据真实性改造

**目标**: 将工作台和数据大屏从模拟数据改造为真实API对接

| 序号 | 任务 | 涉及模块 | 工作量 |
|------|------|---------|--------|
| 1 | **工作台API对接**：为 TopPanel/MiddleChart/RankList 创建聚合API接口 | dashboard/, 新API | 3天 |
| 2 | **数据大屏API对接**：为 dataScreen 的7个图表创建聚合API | dataScreen/, 新API | 3天 |
| 3 | **智能床位实时数据**：接入 smartBed 的 getBedRealtimeData 和 getBedHistoryData | smartBed/index.vue | 2天 |
| 4 | **预警真实数据**：实现 alertRule 触发 alertData 的联动逻辑 | alertRule API, alertData API | 2天 |
| 5 | **设备实时状态**：device/index.vue 添加在线状态实时更新 | device/index.vue | 1天 |

**预计工期**: 约 11 个工作日

---

### 第九阶段（P9）— 架构优化

**目标**: 解决结构性问题，提升可维护性

| 序号 | 任务 | 涉及模块 | 工作量 |
|------|------|---------|--------|
| 1 | **菜单结构重组**：合并"告警管理"和"智能监测"下的预警模块；重命名"护理服务"和"服务管理"避免混淆 | sql/nursing_menu.sql, 路由 | 2天 |
| 2 | **字典系统统一**：将所有硬编码状态/类型替换为字典调用，建立字典使用规范 | 全量页面扫描 | 3天 |
| 3 | **isEmergency 类型修复**：统一为数字 0/1，避免布尔值与数字混用 | Family.vue, details.vue | 0.5天 |
| 4 | **图片上传改造**：ExecuteDialog.vue 对接真实文件上传API | arrange/components/ | 1天 |
| 5 | **服务管理 vs 护理服务统一**：明确两个模块的职责边界，考虑合并或重命名 | 菜单, 文档 | 1天 |

**预计工期**: 约 7.5 个工作日

---

## 七、总结

### 已完成 ✅
- 19 个业务模块的前端页面和 API 层基本搭建完成
- 字典系统架构（13种字典）已建立
- 性能优化和安全加固已完成
- 数据大屏可视化框架已完成
- 路由、权限、状态管理基础设施完善

### 主要风险 ⚠️
1. **字典值不一致**是最严重的系统性问题（P0 #2,#3,#4,#5），会导致运行时数据错乱
2. **核心业务流程不完整**（入住审核/退住缺失、合同签署缺失），影响实际业务使用
3. **工作台和数据大屏 100% 模拟数据**，无法反映真实业务状况
4. **菜单结构混乱**（设备管理重复、预警模块拆分、护理服务vs服务管理命名冲突）

### 建议
**立即执行 P6**（9天），修复所有 P0/P1 问题后再进入下一阶段。字典值不一致是阻塞性问题，必须在任何新功能开发之前修复。
