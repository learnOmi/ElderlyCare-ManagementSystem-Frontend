-- =============================================================
-- 中州养老管理平台 - 菜单初始化 SQL
-- 参考 codeRef/nursing_init.sql 菜单结构
-- 说明：
--   menu_type — M:目录 C:菜单 F:按钮
--   perms 格式：nursing:xxx:操作
--   visible — 0:显示 1:隐藏
-- 执行方式：MySQL / Navicat 直接执行
-- =============================================================

-- =============================================================
-- 一、首页菜单（affix固定在侧边栏）
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('首页', 0, 1, 'index', 'dashboard/index', 'C', '0', '0', '', 'dashboard', 'admin', NOW(), '', NULL, '首页菜单');

-- =============================================================
-- 二、养老护理一级菜单
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('养老护理', 0, 6, 'nursing', NULL, 'M', '0', '0', '', 'nursing', 'admin', NOW(), '', NULL, '养老护理目录');

SET @parentId_nursing = (SELECT menu_id FROM sys_menu WHERE menu_name = '养老护理' AND parent_id = 0);

-- =============================================================
-- 三、二级菜单：基础数据
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('基础数据', @parentId_nursing, 1, 'base', 'ParentView', 'M', '0', '0', '', 'tree', 'admin', NOW(), '', NULL, '基础数据目录');

SET @parentId_base = (SELECT menu_id FROM sys_menu WHERE menu_name = '基础数据' AND parent_id = @parentId_nursing);

-- 楼层管理
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('楼层管理', @parentId_base, 1, 'floor', 'nursing/floor/index', 'C', '0', '0', 'nursing:floor:list', 'build', 'admin', NOW(), '', NULL, '楼层管理菜单');
SET @menuFloor = (SELECT menu_id FROM sys_menu WHERE menu_name = '楼层管理' AND parent_id = @parentId_base);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('楼层查询', @menuFloor, 1, '', '', 'F', '0', '0', 'nursing:floor:query', '#', 'admin', NOW(), '', NULL, ''),
('楼层新增', @menuFloor, 2, '', '', 'F', '0', '0', 'nursing:floor:add', '#', 'admin', NOW(), '', NULL, ''),
('楼层修改', @menuFloor, 3, '', '', 'F', '0', '0', 'nursing:floor:edit', '#', 'admin', NOW(), '', NULL, ''),
('楼层删除', @menuFloor, 4, '', '', 'F', '0', '0', 'nursing:floor:remove', '#', 'admin', NOW(), '', NULL, '');

-- 房型管理
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('房型管理', @parentId_base, 2, 'roomType', 'nursing/roomType/index', 'C', '0', '0', 'nursing:roomType:list', 'table', 'admin', NOW(), '', NULL, '房型管理菜单');
SET @menuRoomType = (SELECT menu_id FROM sys_menu WHERE menu_name = '房型管理' AND parent_id = @parentId_base);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('房型查询', @menuRoomType, 1, '', '', 'F', '0', '0', 'nursing:roomType:query', '#', 'admin', NOW(), '', NULL, ''),
('房型新增', @menuRoomType, 2, '', '', 'F', '0', '0', 'nursing:roomType:add', '#', 'admin', NOW(), '', NULL, ''),
('房型修改', @menuRoomType, 3, '', '', 'F', '0', '0', 'nursing:roomType:edit', '#', 'admin', NOW(), '', NULL, ''),
('房型删除', @menuRoomType, 4, '', '', 'F', '0', '0', 'nursing:roomType:remove', '#', 'admin', NOW(), '', NULL, '');

-- 房间管理
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('房间管理', @parentId_base, 3, 'room', 'nursing/room/index', 'C', '0', '0', 'nursing:room:list', 'chart', 'admin', NOW(), '', NULL, '房间管理菜单');
SET @menuRoom = (SELECT menu_id FROM sys_menu WHERE menu_name = '房间管理' AND parent_id = @parentId_base);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('房间查询', @menuRoom, 1, '', '', 'F', '0', '0', 'nursing:room:query', '#', 'admin', NOW(), '', NULL, ''),
('房间新增', @menuRoom, 2, '', '', 'F', '0', '0', 'nursing:room:add', '#', 'admin', NOW(), '', NULL, ''),
('房间修改', @menuRoom, 3, '', '', 'F', '0', '0', 'nursing:room:edit', '#', 'admin', NOW(), '', NULL, ''),
('房间删除', @menuRoom, 4, '', '', 'F', '0', '0', 'nursing:room:remove', '#', 'admin', NOW(), '', NULL, '');

-- 床位管理
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('床位管理', @parentId_base, 4, 'bed', 'nursing/bed/index', 'C', '0', '0', 'nursing:bed:list', 'sleep', 'admin', NOW(), '', NULL, '床位管理菜单');
SET @menuBed = (SELECT menu_id FROM sys_menu WHERE menu_name = '床位管理' AND parent_id = @parentId_base);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('床位查询', @menuBed, 1, '', '', 'F', '0', '0', 'nursing:bed:query', '#', 'admin', NOW(), '', NULL, ''),
('床位新增', @menuBed, 2, '', '', 'F', '0', '0', 'nursing:bed:add', '#', 'admin', NOW(), '', NULL, ''),
('床位修改', @menuBed, 3, '', '', 'F', '0', '0', 'nursing:bed:edit', '#', 'admin', NOW(), '', NULL, ''),
('床位删除', @menuBed, 4, '', '', 'F', '0', '0', 'nursing:bed:remove', '#', 'admin', NOW(), '', NULL, '');

-- 设备管理
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('设备管理', @parentId_base, 5, 'device', 'nursing/device/index', 'C', '0', '0', 'nursing:device:list', 'server', 'admin', NOW(), '', NULL, '设备管理菜单');
SET @menuDevice = (SELECT menu_id FROM sys_menu WHERE menu_name = '设备管理' AND parent_id = @parentId_base);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('设备查询', @menuDevice, 1, '', '', 'F', '0', '0', 'nursing:device:query', '#', 'admin', NOW(), '', NULL, ''),
('设备新增', @menuDevice, 2, '', '', 'F', '0', '0', 'nursing:device:add', '#', 'admin', NOW(), '', NULL, ''),
('设备修改', @menuDevice, 3, '', '', 'F', '0', '0', 'nursing:device:edit', '#', 'admin', NOW(), '', NULL, ''),
('设备删除', @menuDevice, 4, '', '', 'F', '0', '0', 'nursing:device:remove', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 四、二级菜单：护理服务
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('护理服务', @parentId_nursing, 2, 'serve', 'ParentView', 'M', '0', '0', '', 'skill', 'admin', NOW(), '', NULL, '护理服务目录');

SET @parentId_serve = (SELECT menu_id FROM sys_menu WHERE menu_name = '护理服务' AND parent_id = @parentId_nursing);

-- 护理项目
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('护理项目', @parentId_serve, 1, 'project', 'nursing/project/index', 'C', '0', '0', 'nursing:project:list', 'example', 'admin', NOW(), '', NULL, '护理项目菜单');
SET @menuProject = (SELECT menu_id FROM sys_menu WHERE menu_name = '护理项目' AND parent_id = @parentId_serve);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('项目查询', @menuProject, 1, '', '', 'F', '0', '0', 'nursing:project:query', '#', 'admin', NOW(), '', NULL, ''),
('项目新增', @menuProject, 2, '', '', 'F', '0', '0', 'nursing:project:add', '#', 'admin', NOW(), '', NULL, ''),
('项目修改', @menuProject, 3, '', '', 'F', '0', '0', 'nursing:project:edit', '#', 'admin', NOW(), '', NULL, ''),
('项目删除', @menuProject, 4, '', '', 'F', '0', '0', 'nursing:project:remove', '#', 'admin', NOW(), '', NULL, '');

-- 护理计划
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('护理计划', @parentId_serve, 2, 'plan', 'nursing/plan/index', 'C', '0', '0', 'nursing:plan:list', 'form', 'admin', NOW(), '', NULL, '护理计划菜单');
SET @menuPlan = (SELECT menu_id FROM sys_menu WHERE menu_name = '护理计划' AND parent_id = @parentId_serve);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('计划查询', @menuPlan, 1, '', '', 'F', '0', '0', 'nursing:plan:query', '#', 'admin', NOW(), '', NULL, ''),
('计划新增', @menuPlan, 2, '', '', 'F', '0', '0', 'nursing:plan:add', '#', 'admin', NOW(), '', NULL, ''),
('计划修改', @menuPlan, 3, '', '', 'F', '0', '0', 'nursing:plan:edit', '#', 'admin', NOW(), '', NULL, ''),
('计划删除', @menuPlan, 4, '', '', 'F', '0', '0', 'nursing:plan:remove', '#', 'admin', NOW(), '', NULL, '');

-- 护理等级
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('护理等级', @parentId_serve, 3, 'level', 'nursing/level/index', 'C', '0', '0', 'nursing:level:list', 'chart', 'admin', NOW(), '', NULL, '护理等级菜单');
SET @menuLevel = (SELECT menu_id FROM sys_menu WHERE menu_name = '护理等级' AND parent_id = @parentId_serve);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('等级查询', @menuLevel, 1, '', '', 'F', '0', '0', 'nursing:level:query', '#', 'admin', NOW(), '', NULL, ''),
('等级新增', @menuLevel, 2, '', '', 'F', '0', '0', 'nursing:level:add', '#', 'admin', NOW(), '', NULL, ''),
('等级修改', @menuLevel, 3, '', '', 'F', '0', '0', 'nursing:level:edit', '#', 'admin', NOW(), '', NULL, ''),
('等级删除', @menuLevel, 4, '', '', 'F', '0', '0', 'nursing:level:remove', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 五、二级菜单：老人管理
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('老人管理', @parentId_nursing, 3, 'elder', 'ParentView', 'M', '0', '0', '', 'user', 'admin', NOW(), '', NULL, '老人管理目录');

SET @parentId_elder = (SELECT menu_id FROM sys_menu WHERE menu_name = '老人管理' AND parent_id = @parentId_nursing);

-- 老人档案
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('老人档案', @parentId_elder, 1, 'elderList', 'nursing/elder/index', 'C', '0', '0', 'nursing:elder:list', 'peoples', 'admin', NOW(), '', NULL, '老人档案菜单');
SET @menuElder = (SELECT menu_id FROM sys_menu WHERE menu_name = '老人档案' AND parent_id = @parentId_elder);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('老人查询', @menuElder, 1, '', '', 'F', '0', '0', 'nursing:elder:query', '#', 'admin', NOW(), '', NULL, ''),
('老人新增', @menuElder, 2, '', '', 'F', '0', '0', 'nursing:elder:add', '#', 'admin', NOW(), '', NULL, ''),
('老人修改', @menuElder, 3, '', '', 'F', '0', '0', 'nursing:elder:edit', '#', 'admin', NOW(), '', NULL, ''),
('老人删除', @menuElder, 4, '', '', 'F', '0', '0', 'nursing:elder:remove', '#', 'admin', NOW(), '', NULL, '');

-- 入住管理
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('入住管理', @parentId_elder, 2, 'checkIn', 'nursing/checkIn/index', 'C', '0', '0', 'nursing:checkIn:list', 'logininfor', 'admin', NOW(), '', NULL, '入住管理菜单');
SET @menuCheckIn = (SELECT menu_id FROM sys_menu WHERE menu_name = '入住管理' AND parent_id = @parentId_elder);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('入住查询', @menuCheckIn, 1, '', '', 'F', '0', '0', 'nursing:checkIn:query', '#', 'admin', NOW(), '', NULL, ''),
('入住申请', @menuCheckIn, 2, '', '', 'F', '0', '0', 'nursing:checkIn:add', '#', 'admin', NOW(), '', NULL, ''),
('入住审核', @menuCheckIn, 3, '', '', 'F', '0', '0', 'nursing:checkIn:audit', '#', 'admin', NOW(), '', NULL, ''),
('入住修改', @menuCheckIn, 4, '', '', 'F', '0', '0', 'nursing:checkIn:edit', '#', 'admin', NOW(), '', NULL, '');

-- 健康评估
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('健康评估', @parentId_elder, 3, 'healthAssessment', 'nursing/healthAssessment/index', 'C', '0', '0', 'nursing:healthAssessment:list', 'edit', 'admin', NOW(), '', NULL, '健康评估菜单');
SET @menuHealth = (SELECT menu_id FROM sys_menu WHERE menu_name = '健康评估' AND parent_id = @parentId_elder);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('评估查询', @menuHealth, 1, '', '', 'F', '0', '0', 'nursing:healthAssessment:query', '#', 'admin', NOW(), '', NULL, ''),
('评估新增', @menuHealth, 2, '', '', 'F', '0', '0', 'nursing:healthAssessment:add', '#', 'admin', NOW(), '', NULL, ''),
('评估修改', @menuHealth, 3, '', '', 'F', '0', '0', 'nursing:healthAssessment:edit', '#', 'admin', NOW(), '', NULL, ''),
('评估删除', @menuHealth, 4, '', '', 'F', '0', '0', 'nursing:healthAssessment:remove', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 六、二级菜单：护理排班（护理计划自动生成的任务执行跟踪）
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('护理排班', @parentId_nursing, 4, 'arrange', 'nursing/arrange/index', 'C', '0', '0', 'nursing:arrange:list', 'date', 'admin', NOW(), '', NULL, '护理排班：管理护理计划自动生成的任务执行跟踪');
SET @menuArrange = (SELECT menu_id FROM sys_menu WHERE menu_name = '护理排班' AND parent_id = @parentId_nursing);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('排班查询', @menuArrange, 1, '', '', 'F', '0', '0', 'nursing:arrange:query', '#', 'admin', NOW(), '', NULL, ''),
('排班新增', @menuArrange, 2, '', '', 'F', '0', '0', 'nursing:arrange:add', '#', 'admin', NOW(), '', NULL, ''),
('排班修改', @menuArrange, 3, '', '', 'F', '0', '0', 'nursing:arrange:edit', '#', 'admin', NOW(), '', NULL, ''),
('排班删除', @menuArrange, 4, '', '', 'F', '0', '0', 'nursing:arrange:remove', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 七、二级菜单：告警管理
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('告警管理', @parentId_nursing, 5, 'alert', 'ParentView', 'M', '0', '0', '', 'message', 'admin', NOW(), '', NULL, '告警管理目录');

SET @parentId_alert = (SELECT menu_id FROM sys_menu WHERE menu_name = '告警管理' AND parent_id = @parentId_nursing);

-- 告警数据
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('告警数据', @parentId_alert, 1, 'alertData', 'nursing/alertData/index', 'C', '0', '0', 'nursing:alertData:list', 'email', 'admin', NOW(), '', NULL, '告警数据菜单');
SET @menuAlertData = (SELECT menu_id FROM sys_menu WHERE menu_name = '告警数据' AND parent_id = @parentId_alert);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('告警查询', @menuAlertData, 1, '', '', 'F', '0', '0', 'nursing:alertData:query', '#', 'admin', NOW(), '', NULL, ''),
('告警处理', @menuAlertData, 2, '', '', 'F', '0', '0', 'nursing:alertData:handle', '#', 'admin', NOW(), '', NULL, '');

-- 告警规则
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('告警规则', @parentId_alert, 2, 'alertRule', 'nursing/alertRule/index', 'C', '0', '0', 'nursing:alertRule:list', 'monitor', 'admin', NOW(), '', NULL, '告警规则菜单');
SET @menuAlertRule = (SELECT menu_id FROM sys_menu WHERE menu_name = '告警规则' AND parent_id = @parentId_alert);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('规则查询', @menuAlertRule, 1, '', '', 'F', '0', '0', 'nursing:alertRule:query', '#', 'admin', NOW(), '', NULL, ''),
('规则新增', @menuAlertRule, 2, '', '', 'F', '0', '0', 'nursing:alertRule:add', '#', 'admin', NOW(), '', NULL, ''),
('规则修改', @menuAlertRule, 3, '', '', 'F', '0', '0', 'nursing:alertRule:edit', '#', 'admin', NOW(), '', NULL, ''),
('规则删除', @menuAlertRule, 4, '', '', 'F', '0', '0', 'nursing:alertRule:remove', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 八、二级菜单：服务管理
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('服务管理', @parentId_nursing, 6, 'serve', 'ParentView', 'M', '0', '0', '', 'skill', 'admin', NOW(), '', NULL, '服务管理目录');

SET @parentId_serveMgmt = (SELECT menu_id FROM sys_menu WHERE menu_name = '服务管理' AND parent_id = @parentId_nursing);

-- 服务等级
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('服务等级', @parentId_serveMgmt, 1, 'level', 'nursing/level/index', 'C', '0', '0', 'nursing:level:list', 'chart', 'admin', NOW(), '', NULL, '服务等级菜单');
SET @menuLevelMgmt = (SELECT menu_id FROM sys_menu WHERE menu_name = '服务等级' AND parent_id = @parentId_serveMgmt);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('等级查询', @menuLevelMgmt, 1, '', '', 'F', '0', '0', 'nursing:level:query', '#', 'admin', NOW(), '', NULL, ''),
('等级新增', @menuLevelMgmt, 2, '', '', 'F', '0', '0', 'nursing:level:add', '#', 'admin', NOW(), '', NULL, ''),
('等级修改', @menuLevelMgmt, 3, '', '', 'F', '0', '0', 'nursing:level:edit', '#', 'admin', NOW(), '', NULL, ''),
('等级删除', @menuLevelMgmt, 4, '', '', 'F', '0', '0', 'nursing:level:remove', '#', 'admin', NOW(), '', NULL, '');

-- 服务计划
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('服务计划', @parentId_serveMgmt, 2, 'plan', 'nursing/plan/index', 'C', '0', '0', 'nursing:plan:list', 'form', 'admin', NOW(), '', NULL, '服务计划菜单');
SET @menuPlanMgmt = (SELECT menu_id FROM sys_menu WHERE menu_name = '服务计划' AND parent_id = @parentId_serveMgmt);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('计划查询', @menuPlanMgmt, 1, '', '', 'F', '0', '0', 'nursing:plan:query', '#', 'admin', NOW(), '', NULL, ''),
('计划新增', @menuPlanMgmt, 2, '', '', 'F', '0', '0', 'nursing:plan:add', '#', 'admin', NOW(), '', NULL, ''),
('计划修改', @menuPlanMgmt, 3, '', '', 'F', '0', '0', 'nursing:plan:edit', '#', 'admin', NOW(), '', NULL, ''),
('计划删除', @menuPlanMgmt, 4, '', '', 'F', '0', '0', 'nursing:plan:remove', '#', 'admin', NOW(), '', NULL, '');

-- 服务项目
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('服务项目', @parentId_serveMgmt, 3, 'project', 'nursing/project/index', 'C', '0', '0', 'nursing:project:list', 'example', 'admin', NOW(), '', NULL, '服务项目菜单');
SET @menuProjectMgmt = (SELECT menu_id FROM sys_menu WHERE menu_name = '服务项目' AND parent_id = @parentId_serveMgmt);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('项目查询', @menuProjectMgmt, 1, '', '', 'F', '0', '0', 'nursing:project:query', '#', 'admin', NOW(), '', NULL, ''),
('项目新增', @menuProjectMgmt, 2, '', '', 'F', '0', '0', 'nursing:project:add', '#', 'admin', NOW(), '', NULL, ''),
('项目修改', @menuProjectMgmt, 3, '', '', 'F', '0', '0', 'nursing:project:edit', '#', 'admin', NOW(), '', NULL, ''),
('项目删除', @menuProjectMgmt, 4, '', '', 'F', '0', '0', 'nursing:project:remove', '#', 'admin', NOW(), '', NULL, '');

-- 服务老人
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('服务老人', @parentId_serveMgmt, 4, 'serveOldPeople', 'nursing/serveOldPeople/index', 'C', '0', '0', 'nursing:serveOldPeople:list', 'user', 'admin', NOW(), '', NULL, '服务老人菜单');
SET @menuServeOldPeople = (SELECT menu_id FROM sys_menu WHERE menu_name = '服务老人' AND parent_id = @parentId_serveMgmt);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('服务查询', @menuServeOldPeople, 1, '', '', 'F', '0', '0', 'nursing:serveOldPeople:query', '#', 'admin', NOW(), '', NULL, ''),
('服务新增', @menuServeOldPeople, 2, '', '', 'F', '0', '0', 'nursing:serveOldPeople:add', '#', 'admin', NOW(), '', NULL, ''),
('服务修改', @menuServeOldPeople, 3, '', '', 'F', '0', '0', 'nursing:serveOldPeople:edit', '#', 'admin', NOW(), '', NULL, ''),
('服务删除', @menuServeOldPeople, 4, '', '', 'F', '0', '0', 'nursing:serveOldPeople:remove', '#', 'admin', NOW(), '', NULL, '');

-- 临时服务排班（手动安排临时性、计划外的服务任务）
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('临时服务排班', @parentId_serveMgmt, 5, 'serveArrange', 'nursing/serveArrange/index', 'C', '0', '0', 'nursing:serveArrange:list', 'date', 'admin', NOW(), '', NULL, '临时服务排班：手动安排临时性、计划外的服务任务');
SET @menuServeArrange = (SELECT menu_id FROM sys_menu WHERE menu_name = '临时服务排班' AND parent_id = @parentId_serveMgmt);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('排班查询', @menuServeArrange, 1, '', '', 'F', '0', '0', 'nursing:serveArrange:query', '#', 'admin', NOW(), '', NULL, ''),
('排班新增', @menuServeArrange, 2, '', '', 'F', '0', '0', 'nursing:serveArrange:add', '#', 'admin', NOW(), '', NULL, ''),
('排班修改', @menuServeArrange, 3, '', '', 'F', '0', '0', 'nursing:serveArrange:edit', '#', 'admin', NOW(), '', NULL, ''),
('排班删除', @menuServeArrange, 4, '', '', 'F', '0', '0', 'nursing:serveArrange:remove', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 九、二级菜单：合同管理
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('合同管理', @parentId_nursing, 7, 'contract', 'nursing/contract/index', 'C', '0', '0', 'nursing:contract:list', 'documentation', 'admin', NOW(), '', NULL, '合同管理菜单');
SET @menuContract = (SELECT menu_id FROM sys_menu WHERE menu_name = '合同管理' AND parent_id = @parentId_nursing);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('合同查询', @menuContract, 1, '', '', 'F', '0', '0', 'nursing:contract:query', '#', 'admin', NOW(), '', NULL, ''),
('合同新增', @menuContract, 2, '', '', 'F', '0', '0', 'nursing:contract:add', '#', 'admin', NOW(), '', NULL, ''),
('合同修改', @menuContract, 3, '', '', 'F', '0', '0', 'nursing:contract:edit', '#', 'admin', NOW(), '', NULL, ''),
('合同删除', @menuContract, 4, '', '', 'F', '0', '0', 'nursing:contract:remove', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 九、二级菜单：预约管理
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('预约管理', @parentId_nursing, 7, 'reservation', 'nursing/reservation/index', 'C', '0', '0', 'nursing:reservation:list', 'form', 'admin', NOW(), '', NULL, '预约管理菜单');
SET @menuReservation = (SELECT menu_id FROM sys_menu WHERE menu_name = '预约管理' AND parent_id = @parentId_nursing);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('预约查询', @menuReservation, 1, '', '', 'F', '0', '0', 'nursing:reservation:query', '#', 'admin', NOW(), '', NULL, ''),
('预约新增', @menuReservation, 2, '', '', 'F', '0', '0', 'nursing:reservation:add', '#', 'admin', NOW(), '', NULL, ''),
('预约修改', @menuReservation, 3, '', '', 'F', '0', '0', 'nursing:reservation:edit', '#', 'admin', NOW(), '', NULL, ''),
('预约取消', @menuReservation, 4, '', '', 'F', '0', '0', 'nursing:reservation:cancel', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 十、智能监测模块
-- =============================================================

-- 设备管理
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('设备管理', @parentId_nursing, 8, 'device', 'nursing/device/index', 'C', '0', '0', 'nursing:device:list', 'monitor', 'admin', NOW(), '', NULL, '设备管理：管理智能监测设备台账');
SET @menuDevice = (SELECT menu_id FROM sys_menu WHERE menu_name = '设备管理' AND parent_id = @parentId_nursing);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('设备查询', @menuDevice, 1, '', '', 'F', '0', '0', 'nursing:device:query', '#', 'admin', NOW(), '', NULL, ''),
('设备新增', @menuDevice, 2, '', '', 'F', '0', '0', 'nursing:device:add', '#', 'admin', NOW(), '', NULL, ''),
('设备修改', @menuDevice, 3, '', '', 'F', '0', '0', 'nursing:device:edit', '#', 'admin', NOW(), '', NULL, ''),
('设备删除', @menuDevice, 4, '', '', 'F', '0', '0', 'nursing:device:remove', '#', 'admin', NOW(), '', NULL, '');

-- 预警规则
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('预警规则', @parentId_nursing, 9, 'alertRule', 'nursing/alertRule/index', 'C', '0', '0', 'nursing:alertRule:list', 'setting', 'admin', NOW(), '', NULL, '预警规则：配置智能设备监测预警规则');
SET @menuAlertRule = (SELECT menu_id FROM sys_menu WHERE menu_name = '预警规则' AND parent_id = @parentId_nursing);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('规则查询', @menuAlertRule, 1, '', '', 'F', '0', '0', 'nursing:alertRule:query', '#', 'admin', NOW(), '', NULL, ''),
('规则新增', @menuAlertRule, 2, '', '', 'F', '0', '0', 'nursing:alertRule:add', '#', 'admin', NOW(), '', NULL, ''),
('规则修改', @menuAlertRule, 3, '', '', 'F', '0', '0', 'nursing:alertRule:edit', '#', 'admin', NOW(), '', NULL, ''),
('规则删除', @menuAlertRule, 4, '', '', 'F', '0', '0', 'nursing:alertRule:remove', '#', 'admin', NOW(), '', NULL, '');

-- 预警数据
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('预警数据', @parentId_nursing, 10, 'alertData', 'nursing/alertData/index', 'C', '0', '0', 'nursing:alertData:list', 'warning', 'admin', NOW(), '', NULL, '预警数据：查看和处理设备监测预警信息');
SET @menuAlertData = (SELECT menu_id FROM sys_menu WHERE menu_name = '预警数据' AND parent_id = @parentId_nursing);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('预警查询', @menuAlertData, 1, '', '', 'F', '0', '0', 'nursing:alertData:query', '#', 'admin', NOW(), '', NULL, ''),
('预警处理', @menuAlertData, 2, '', '', 'F', '0', '0', 'nursing:alertData:handle', '#', 'admin', NOW(), '', NULL, '');

-- 智能床位
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('智能床位', @parentId_nursing, 11, 'smartBed', 'nursing/smartBed/index', 'C', '0', '0', 'nursing:smartBed:list', 'grid', 'admin', NOW(), '', NULL, '智能床位：实时监测床位状态和老人健康数据');
SET @menuSmartBed = (SELECT menu_id FROM sys_menu WHERE menu_name = '智能床位' AND parent_id = @parentId_nursing);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('床位查询', @menuSmartBed, 1, '', '', 'F', '0', '0', 'nursing:smartBed:query', '#', 'admin', NOW(), '', NULL, '');

-- =============================================================
-- 十一、字典数据（使用INSERT IGNORE确保幂等性）
-- =============================================================

-- 性别字典（RuoYi系统默认字典，此处确保存在）
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('用户性别', 'sys_user_sex', '0', 'admin', NOW(), '用户性别列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '男', '0', 'sys_user_sex', '', 'primary', 'Y', '0', 'admin', NOW(), ''),
(2, '女', '1', 'sys_user_sex', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '未知', '2', 'sys_user_sex', '', 'info', 'N', '0', 'admin', NOW(), '');

-- 床位状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('床位状态', 'nursing_bed_status', '0', 'admin', NOW(), '床位状态列表');

SET @dictBedStatus = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_bed_status');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '空闲', '0', 'nursing_bed_status', '', 'success', 'Y', '0', 'admin', NOW(), ''),
(2, '已入住', '1', 'nursing_bed_status', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '维修中', '2', 'nursing_bed_status', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(4, '预订', '3', 'nursing_bed_status', '', 'info', 'N', '0', 'admin', NOW(), '');

-- 老人在床状态字典（新增，用于智能床位监测）
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('在床状态', 'nursing_bed_monitor_status', '0', 'admin', NOW(), '老人在床状态监测列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '在床', '0', 'nursing_bed_monitor_status', '', 'success', 'Y', '0', 'admin', NOW(), ''),
(2, '离床', '1', 'nursing_bed_monitor_status', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(3, '异常', '2', 'nursing_bed_monitor_status', '', 'danger', 'N', '0', 'admin', NOW(), ''),
(4, '空闲', '3', 'nursing_bed_monitor_status', '', 'info', 'N', '0', 'admin', NOW(), '');

-- 入住状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('入住状态', 'nursing_check_in_status', '0', 'admin', NOW(), '入住状态列表');

SET @dictCheckInStatus = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_check_in_status');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '待审核', '0', 'nursing_check_in_status', '', 'warning', 'Y', '0', 'admin', NOW(), ''),
(2, '已审核', '1', 'nursing_check_in_status', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '已入住', '2', 'nursing_check_in_status', '', 'success', 'N', '0', 'admin', NOW(), ''),
(4, '已退住', '3', 'nursing_check_in_status', '', 'info', 'N', '0', 'admin', NOW(), ''),
(5, '已拒绝', '4', 'nursing_check_in_status', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 预约状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('预约状态', 'nursing_reservation_status', '0', 'admin', NOW(), '预约状态列表');

SET @dictReservationStatus = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_reservation_status');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '待报道', '0', 'nursing_reservation_status', '', 'warning', 'Y', '0', 'admin', NOW(), ''),
(2, '已完成', '1', 'nursing_reservation_status', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '已取消', '2', 'nursing_reservation_status', '', 'info', 'N', '0', 'admin', NOW(), ''),
(4, '已过期', '3', 'nursing_reservation_status', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 预约类型字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('预约类型', 'nursing_reservation_type', '0', 'admin', NOW(), '预约类型列表');

SET @dictReservationType = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_reservation_type');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '参观预约', '0', 'nursing_reservation_type', '', 'primary', 'Y', '0', 'admin', NOW(), ''),
(2, '探访预约', '1', 'nursing_reservation_type', '', 'success', 'N', '0', 'admin', NOW(), '');

-- 告警级别字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('告警级别', 'nursing_alert_level', '0', 'admin', NOW(), '告警级别列表');

SET @dictAlertLevel = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_alert_level');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '一般', '0', 'nursing_alert_level', '', 'info', 'Y', '0', 'admin', NOW(), ''),
(2, '重要', '1', 'nursing_alert_level', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(3, '紧急', '2', 'nursing_alert_level', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 预警处理状态字典（新增）
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('预警处理状态', 'nursing_alert_handle_status', '0', 'admin', NOW(), '预警处理状态列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '未处理', '0', 'nursing_alert_handle_status', '', 'danger', 'Y', '0', 'admin', NOW(), ''),
(2, '已处理', '1', 'nursing_alert_handle_status', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '已忽略', '2', 'nursing_alert_handle_status', '', 'info', 'N', '0', 'admin', NOW(), '');

-- 执行周期字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('执行周期', 'nursing_execute_cycle', '0', 'admin', NOW(), '护理执行周期');

SET @dictExecuteCycle = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_execute_cycle');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '天', '0', 'nursing_execute_cycle', '', 'primary', 'Y', '0', 'admin', NOW(), ''),
(2, '周', '1', 'nursing_execute_cycle', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '月', '2', 'nursing_execute_cycle', '', 'warning', 'N', '0', 'admin', NOW(), '');

-- 健康状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('健康状态', 'nursing_health_status', '0', 'admin', NOW(), '健康状态列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '健康', '0', 'nursing_health_status', '', 'success', 'Y', '0', 'admin', NOW(), ''),
(2, '良好', '1', 'nursing_health_status', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '较差', '2', 'nursing_health_status', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(4, '重病', '3', 'nursing_health_status', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 护理等级字典（值从0开始，与前端保持一致）
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('护理等级', 'nursing_level', '0', 'admin', NOW(), '护理等级列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '自理', '0', 'nursing_level', '', 'success', 'Y', '0', 'admin', NOW(), ''),
(2, '半自理', '1', 'nursing_level', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '全护理', '2', 'nursing_level', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(4, '特护', '3', 'nursing_level', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 计划状态字典（新增，用于护理计划、服务计划等业务状态）
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('计划状态', 'nursing_plan_status', '0', 'admin', NOW(), '计划状态列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '待执行', '0', 'nursing_plan_status', '', 'warning', 'Y', '0', 'admin', NOW(), ''),
(2, '进行中', '1', 'nursing_plan_status', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '已完成', '2', 'nursing_plan_status', '', 'success', 'N', '0', 'admin', NOW(), ''),
(4, '已暂停', '3', 'nursing_plan_status', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 家属关系字典（值改为数字，与前端保持一致）
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('家属关系', 'nursing_family_relation', '0', 'admin', NOW(), '家属关系列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '子女', '0', 'nursing_family_relation', '', '', 'Y', '0', 'admin', NOW(), ''),
(2, '配偶', '1', 'nursing_family_relation', '', '', 'N', '0', 'admin', NOW(), ''),
(3, '父母', '2', 'nursing_family_relation', '', '', 'N', '0', 'admin', NOW(), ''),
(4, '兄弟姐妹', '3', 'nursing_family_relation', '', '', 'N', '0', 'admin', NOW(), ''),
(5, '其他', '4', 'nursing_family_relation', '', 'info', 'N', '0', 'admin', NOW(), '');

-- 房间状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('房间状态', 'nursing_room_status', '0', 'admin', NOW(), '房间状态列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '空闲', '0', 'nursing_room_status', '', 'success', 'Y', '0', 'admin', NOW(), ''),
(2, '部分入住', '1', 'nursing_room_status', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '满员', '2', 'nursing_room_status', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 房型字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('房型', 'nursing_room_type', '0', 'admin', NOW(), '房型列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '单人间', '0', 'nursing_room_type', '', 'success', 'Y', '0', 'admin', NOW(), ''),
(2, '双人间', '1', 'nursing_room_type', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '三人间', '2', 'nursing_room_type', '', '', 'N', '0', 'admin', NOW(), ''),
(4, '四人间', '3', 'nursing_room_type', '', '', 'N', '0', 'admin', NOW(), ''),
(5, '套间', '4', 'nursing_room_type', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(6, 'VIP间', '5', 'nursing_room_type', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 合同状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('合同状态', 'nursing_contract_status', '0', 'admin', NOW(), '合同状态列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '待签署', '0', 'nursing_contract_status', '', 'warning', 'Y', '0', 'admin', NOW(), ''),
(2, '已生效', '1', 'nursing_contract_status', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '已到期', '2', 'nursing_contract_status', '', 'info', 'N', '0', 'admin', NOW(), ''),
(4, '已终止', '3', 'nursing_contract_status', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 服务类型字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('服务类型', 'nursing_serve_type', '0', 'admin', NOW(), '服务类型列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '生活护理', '0', 'nursing_serve_type', '', 'primary', 'Y', '0', 'admin', NOW(), ''),
(2, '医疗护理', '1', 'nursing_serve_type', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '康复护理', '2', 'nursing_serve_type', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(4, '心理护理', '3', 'nursing_serve_type', '', 'info', 'N', '0', 'admin', NOW(), ''),
(5, '其他服务', '4', 'nursing_serve_type', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 服务状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('服务状态', 'nursing_serve_status', '0', 'admin', NOW(), '服务状态列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '待执行', '0', 'nursing_serve_status', '', 'warning', 'Y', '0', 'admin', NOW(), ''),
(2, '进行中', '1', 'nursing_serve_status', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '已完成', '2', 'nursing_serve_status', '', 'success', 'N', '0', 'admin', NOW(), ''),
(4, '已取消', '3', 'nursing_serve_status', '', 'info', 'N', '0', 'admin', NOW(), ''),
(5, '已暂停', '4', 'nursing_serve_status', '', 'danger', 'N', '0', 'admin', NOW(), '');

-- 护理排班状态字典（新增，用于护理排班模块）
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('护理排班状态', 'nursing_arrange_status', '0', 'admin', NOW(), '护理排班状态列表');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '待执行', '1', 'nursing_arrange_status', '', 'warning', 'Y', '0', 'admin', NOW(), ''),
(2, '已执行', '2', 'nursing_arrange_status', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '已取消', '3', 'nursing_arrange_status', '', 'info', 'N', '0', 'admin', NOW(), '');

-- =============================================================
-- 十一、更新二级目录的component字段（修复INSERT IGNORE无法覆盖已有记录的问题）
-- =============================================================
SET @parentId_nursing_update = (SELECT menu_id FROM sys_menu WHERE menu_name = '养老护理' AND parent_id = 0);

UPDATE `sys_menu` SET `component` = 'ParentView', `update_time` = NOW()
WHERE `menu_name` = '基础数据' AND `parent_id` = @parentId_nursing_update AND `menu_type` = 'M';

UPDATE `sys_menu` SET `component` = 'ParentView', `update_time` = NOW()
WHERE `menu_name` = '护理服务' AND `parent_id` = @parentId_nursing_update AND `menu_type` = 'M';

UPDATE `sys_menu` SET `component` = 'ParentView', `update_time` = NOW()
WHERE `menu_name` = '老人管理' AND `parent_id` = @parentId_nursing_update AND `menu_type` = 'M';

UPDATE `sys_menu` SET `component` = 'ParentView', `update_time` = NOW()
WHERE `menu_name` = '告警管理' AND `parent_id` = @parentId_nursing_update AND `menu_type` = 'M';

-- 更新老人档案菜单的path（修复与老人管理目录path重复导致的Duplicate key问题）
SET @parentId_elder_update = (SELECT menu_id FROM sys_menu WHERE menu_name = '老人管理' AND parent_id = @parentId_nursing_update);
UPDATE `sys_menu` SET `path` = 'elderList', `update_time` = NOW()
WHERE `menu_name` = '老人档案' AND `parent_id` = @parentId_elder_update AND `menu_type` = 'C';

-- =============================================================
-- 脚本结束
-- =============================================================
