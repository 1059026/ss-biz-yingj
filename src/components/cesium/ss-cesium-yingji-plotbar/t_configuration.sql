/*
 Navicat Premium Dump SQL

 Source Server         : 公司服务器
 Source Server Type    : MySQL
 Source Server Version : 80405 (8.4.5)
 Source Host           : 192.168.0.102:3333
 Source Schema         : nc_yingji

 Target Server Type    : MySQL
 Target Server Version : 80405 (8.4.5)
 File Encoding         : 65001

 Date: 13/04/2026 15:52:17
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for t_configuration
-- ----------------------------
DROP TABLE IF EXISTS `t_configuration`;
CREATE TABLE `t_configuration`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `config_code` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '方案编码',
  `adapted_case` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '适配事件类型（关联case_type字典编码）',
  `config_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '方案名称',
  `dept_codes` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '匹配部门编码（多个用逗号分隔）',
  `dept_names` varchar(1024) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '匹配部门名称（多个用逗号分隔）',
  `things_types` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '匹配物资类型（1/2/3，多个用逗号分隔）',
  `things_type_names` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '匹配物资类型名称（多个用逗号分隔）',
  `team_type` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '队伍类型（总指挥部/工程抢险/消防救援/医疗救护）',
  `emergency_suggestion` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '应急处置建议',
  `sort` int NULL DEFAULT 0 COMMENT '排序值',
  `remark` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime(6) NULL DEFAULT CURRENT_TIMESTAMP(6) COMMENT '创建时间',
  `update_time` datetime(6) NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '更新时间',
  `flag_del` int NULL DEFAULT 0 COMMENT '删除标记（0=未删除，1=已删除）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `idx_config_code`(`config_code` ASC) USING BTREE,
  INDEX `idx_config_name`(`config_name` ASC) USING BTREE,
  INDEX `idx_adapted_case`(`adapted_case` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应急方案配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of t_configuration
-- ----------------------------
INSERT INTO `t_configuration` VALUES (1, 'CONF001', '001', '山体滑坡事故预案', '36010001,36010002,36010004', '应急总指挥部,市自然资源和规划局,市交通运输局', '1,3', '应急救援类,生活保障类', '工程抢险', '1. 立即启动地质灾害应急响应，组织人员撤离至安全区域；2. 调派工程抢险队伍对滑坡区域进行警戒和围挡；3. 消防救援队伍搜救被困人员，医疗救护队伍做好伤员救治；4. 调配应急救援类物资（破拆工具、救援绳索等）、医疗防护类物资（急救用品）、生活保障类物资（帐篷、食品）；5. 自然资源部门监测山体稳定性，交通部门抢修受损道路；6. 总指挥部统一调度，后续做好隐患排查和加固处理。', 10, '适用于南昌市范围内山体滑坡事故应急处置', '2026-03-02 15:00:00.000000', '2026-03-02 15:43:56.036389', 0);
INSERT INTO `t_configuration` VALUES (2, 'CONF002', '002', '交通事故预案', '36010004,36010005', '市交通运输局,市公安局交管支队', '1,2', '应急救援类,医疗防护类', '总指挥部', '1. 接报后立即调度交管支队赶赴现场，设置警戒区域，疏导交通；2. 医疗救护队伍第一时间救治伤员，调配医疗防护类物资；3. 消防救援队伍处置车辆起火、破拆救援等情况；4. 交通部门抢修受损道路设施，调配应急救援类物资（拖车、警示设备）；5. 总指挥部统筹协调各部门，生活保障类物资保障现场人员基本需求；6. 事故处理完毕后，做好现场清理和交通恢复工作。', 20, '适用于南昌市重大交通事故应急处置', '2026-03-02 15:00:00.000000', '2026-03-02 15:45:25.908560', 0);
INSERT INTO `t_configuration` VALUES (3, 'CONF003', '004', '消防事故预案', '36010008,36010006', '市消防救援支队,市卫生健康委员会', '1,2', '应急救援类,医疗防护类', '消防救援', '1. 消防救援支队立即出动，开展火灾扑救和人员疏散救援；2. 医疗救护队伍在现场设立临时医疗点，救治受伤人员；3. 安全生产监督管理局排查火灾原因，防止次生灾害；4. 调配应急救援类物资（灭火器、破拆工具、防护装备）、医疗防护类物资（急救药品、防护服）；5. 总指挥部统一指挥，做好现场警戒和后勤保障；6. 火灾扑灭后，做好现场清理和安全隐患排查。', 30, '适用于南昌市各类火灾事故应急处置', '2026-03-02 15:00:00.000000', '2026-03-02 15:45:34.004614', 0);
INSERT INTO `t_configuration` VALUES (4, 'CONF004', '003', '安全生产事故预案', '36010007,36010006', '市安全生产监督管理局,市卫生健康委员会', '1,2', '应急救援类,医疗防护类', '医疗救护', '1. 立即停止事故现场相关生产作业，设置警戒区域；2. 安全生产监督管理局组织专家排查事故原因，防止事故扩大；3. 消防救援队伍处置易燃易爆、有毒有害等危险情况；4. 医疗救护队伍救治受伤人员，调配充足医疗防护类物资；5. 调配应急救援类物资（防护装备、检测设备）、生活保障类物资保障现场人员；6. 总指挥部统筹善后处理，做好事故调查和整改落实。', 40, '适用于南昌市工矿商贸等安全生产事故应急处置', '2026-03-02 15:00:00.000000', '2026-03-02 15:45:47.018433', 0);

SET FOREIGN_KEY_CHECKS = 1;
