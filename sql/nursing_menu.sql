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

-- 护理项目计划（关联表）
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('项目计划', @parentId_serve, 4, 'nursingprojectplan', 'nursing/nursingprojectplan/index', 'C', '0', '0', 'nursing:nursingprojectplan:list', 'list', 'admin', NOW(), '', NULL, '护理项目计划菜单');
SET @menuNursingProjectPlan = (SELECT menu_id FROM sys_menu WHERE menu_name = '项目计划' AND parent_id = @parentId_serve);
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('项目计划查询', @menuNursingProjectPlan, 1, '', '', 'F', '0', '0', 'nursing:nursingprojectplan:query', '#', 'admin', NOW(), '', NULL, ''),
('项目计划新增', @menuNursingProjectPlan, 2, '', '', 'F', '0', '0', 'nursing:nursingprojectplan:add', '#', 'admin', NOW(), '', NULL, ''),
('项目计划修改', @menuNursingProjectPlan, 3, '', '', 'F', '0', '0', 'nursing:nursingprojectplan:edit', '#', 'admin', NOW(), '', NULL, ''),
('项目计划删除', @menuNursingProjectPlan, 4, '', '', 'F', '0', '0', 'nursing:nursingprojectplan:remove', '#', 'admin', NOW(), '', NULL, '');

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
-- 六、二级菜单：护理排班
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('护理排班', @parentId_nursing, 4, 'arrange', 'nursing/arrange/index', 'C', '0', '0', 'nursing:arrange:list', 'date', 'admin', NOW(), '', NULL, '护理排班菜单');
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
-- 八、二级菜单：合同管理
-- =============================================================
INSERT IGNORE INTO `sys_menu` (`menu_name`, `parent_id`, `order_num`, `path`, `component`, `menu_type`, `visible`, `status`, `perms`, `icon`, `create_by`, `create_time`, `update_by`, `update_time`, `remark`)
VALUES ('合同管理', @parentId_nursing, 6, 'contract', 'nursing/contract/index', 'C', '0', '0', 'nursing:contract:list', 'documentation', 'admin', NOW(), '', NULL, '合同管理菜单');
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
-- 十、字典数据（使用INSERT IGNORE确保幂等性）
-- =============================================================

-- 床位状态字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('床位状态', 'nursing_bed_status', '0', 'admin', NOW(), '床位状态列表');

SET @dictBedStatus = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_bed_status');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '空闲', '0', 'nursing_bed_status', '', 'success', 'Y', '0', 'admin', NOW(), ''),
(2, '已入住', '1', 'nursing_bed_status', '', 'primary', 'N', '0', 'admin', NOW(), ''),
(3, '维修中', '2', 'nursing_bed_status', '', 'warning', 'N', '0', 'admin', NOW(), ''),
(4, '预订', '3', 'nursing_bed_status', '', 'info', 'N', '0', 'admin', NOW(), '');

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

-- 执行周期字典
INSERT IGNORE INTO `sys_dict_type` (`dict_name`, `dict_type`, `status`, `create_by`, `create_time`, `remark`)
VALUES ('执行周期', 'nursing_execute_cycle', '0', 'admin', NOW(), '护理执行周期');

SET @dictExecuteCycle = (SELECT dict_id FROM sys_dict_type WHERE dict_type = 'nursing_execute_cycle');

INSERT IGNORE INTO `sys_dict_data` (`dict_sort`, `dict_label`, `dict_value`, `dict_type`, `css_class`, `list_class`, `is_default`, `status`, `create_by`, `create_time`, `remark`)
VALUES (1, '天', '0', 'nursing_execute_cycle', '', 'primary', 'Y', '0', 'admin', NOW(), ''),
(2, '周', '1', 'nursing_execute_cycle', '', 'success', 'N', '0', 'admin', NOW(), ''),
(3, '月', '2', 'nursing_execute_cycle', '', 'warning', 'N', '0', 'admin', NOW(), '');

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
