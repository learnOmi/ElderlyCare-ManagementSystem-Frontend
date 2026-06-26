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
│   ├── dashboard/          # 工作台接口
│   ├── system/             # 系统管理接口
│   └── ...
├── views/                  # 页面组件
│   ├── nursing/            # 养老护理模块
│   │   ├── elder/          # 老人档案
│   │   ├── checkIn/        # 入住管理
│   │   └── reservation/    # 预约管理
│   ├── dashboard/          # 工作台
│   └── ...
├── router/                 # 路由配置
│   ├── index.js            # 路由主配置
│   └── nursingHiddenRoutes.js  # 养老护理隐藏路由（详情页）
├── layout/                 # 布局组件
├── components/             # 公共组件
├── store/                  # 状态管理
└── utils/                  # 工具函数
```

## 开发阶段记录

### 第一阶段（2026-06-26）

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
