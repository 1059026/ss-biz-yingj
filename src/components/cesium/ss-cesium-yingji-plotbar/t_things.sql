/*
 Navicat Premium Dump SQL

 Source Server         : 公司服务器
 Source Server Type    : MySQL
 Source Server Version : 80405 (8.4.5)
 Source Host           : 192.168.0.35:3333
 Source Schema         : nc_yingji

 Target Server Type    : MySQL
 Target Server Version : 80405 (8.4.5)
 File Encoding         : 65001

 Date: 06/03/2026 09:48:42
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for t_things
-- ----------------------------
DROP TABLE IF EXISTS `t_things`;
CREATE TABLE `t_things`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `things_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '物资编号',
  `things_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '物资名称',
  `things_type` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '物资类型(应急食品/医疗用品/救援设备等)',
  `things_num` int NULL DEFAULT NULL COMMENT '物资数量',
  `max_num` int NULL DEFAULT NULL COMMENT '安全库存（最低保有量，当前库存通常低于此值）',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '单位(件/箱/套/个)',
  `hub_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '所属仓库编号',
  `expire_time` date NULL DEFAULT NULL COMMENT '有效期(食品/药品)',
  `update_time` datetime(6) NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP(6) COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 151 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '仓库表子表-仓库内的物资信息' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of t_things
-- ----------------------------
INSERT INTO `t_things` VALUES (1, 'TS0001', '消防水带', '1', 56, 80, '条', 'HUB001', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (2, 'TS0002', '高压水枪', '1', 50, 80, '把', 'HUB001', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (3, 'TS0003', '医用外科口罩', '2', 3, 3000, '个', 'HUB002', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (4, 'TS0004', '医用防护服', '2', 65, 500, '套', 'HUB002', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (5, 'TS0005', '矿泉水', '3', 1937, 3000, '瓶', 'HUB003', '2027-06-30', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (6, 'TS0006', '方便面', '3', 2521, 3000, '箱', 'HUB003', '2027-12-31', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (7, 'TS0007', '应急手电筒', '1', 21, 80, '个', 'HUB004', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (8, 'TS0008', '充电式探照灯', '1', 48, 60, '台', 'HUB004', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (9, 'TS0009', '碘伏消毒液', '2', 177, 800, '瓶', 'HUB005', '2028-03-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (10, 'TS0010', '医用纱布', '2', 557, 800, '卷', 'HUB005', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (11, 'TS0011', '压缩饼干', '3', 2464, 3000, '盒', 'HUB006', '2028-08-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (12, 'TS0012', '火腿肠', '3', 24, 1500, '根', 'HUB006', '2027-09-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (13, 'TS0013', '破拆斧', '1', 37, 60, '把', 'HUB007', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (14, 'TS0014', '液压剪扩器', '1', 2, 60, '台', 'HUB007', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (15, 'TS0015', 'N95口罩', '2', 825, 3000, '个', 'HUB008', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (16, 'TS0016', '护目镜', '2', 152, 500, '副', 'HUB008', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (17, 'TS0017', '桶装水', '3', 69, 100, '桶', 'HUB009', '2027-07-25', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (18, 'TS0018', '面包', '3', 843, 1500, '袋', 'HUB009', '2027-04-30', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (19, 'TS0019', '应急帐篷', '1', 43, 60, '顶', 'HUB010', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (20, 'TS0020', '折叠床', '1', 56, 60, '张', 'HUB010', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (21, 'TS0021', '医用酒精', '2', 444, 800, '瓶', 'HUB011', '2028-01-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (22, 'TS0022', '创可贴', '2', 748, 800, '片', 'HUB011', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (23, 'TS0023', '八宝粥', '3', 14, 1500, '罐', 'HUB012', '2027-11-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (24, 'TS0024', '饼干', '3', 362, 1500, '包', 'HUB012', '2028-02-28', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (25, 'TS0025', '救生衣', '1', 11, 60, '件', 'HUB013', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (26, 'TS0026', '救生圈', '1', 10, 60, '个', 'HUB013', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (27, 'TS0027', '一次性手套', '2', 834, 3000, '双', 'HUB014', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (28, 'TS0028', '医用帽', '2', 723, 800, '个', 'HUB014', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (29, 'TS0029', '功能饮料', '3', 1030, 1500, '瓶', 'HUB015', '2027-08-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (30, 'TS0030', '巧克力', '3', 1083, 1500, '盒', 'HUB015', '2028-05-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (31, 'TS0031', '消防灭火器', '1', 33, 60, '具', 'HUB016', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (32, 'TS0032', '灭火毯', '1', 35, 60, '张', 'HUB016', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (33, 'TS0033', '退烧贴', '2', 201, 800, '片', 'HUB017', '2027-10-30', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (34, 'TS0034', '晕车药', '2', 414, 800, '盒', 'HUB017', '2028-04-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (35, 'TS0035', '大米', '3', 83, 100, '袋', 'HUB018', '2028-09-01', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (36, 'TS0036', '食用油', '3', 62, 100, '桶', 'HUB018', '2028-07-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (37, 'TS0037', '应急镐', '1', 36, 60, '把', 'HUB019', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (38, 'TS0038', '铁锨', '1', 7, 60, '把', 'HUB019', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (39, 'TS0039', '医用棉签', '2', 633, 800, '包', 'HUB020', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (40, 'TS0040', '消毒液泡腾片', '2', 488, 800, '瓶', 'HUB020', '2028-06-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (41, 'TS0041', '罐头', '3', 1013, 1500, '罐', 'HUB021', '2028-11-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (42, 'TS0042', '花生牛奶', '3', 823, 1500, '盒', 'HUB021', '2027-05-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (43, 'TS0043', '救援绳索', '1', 43, 60, '卷', 'HUB022', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (44, 'TS0044', '安全绳', '1', 56, 60, '卷', 'HUB022', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (45, 'TS0045', '医用胶带', '2', 420, 800, '卷', 'HUB023', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (46, 'TS0046', '纱布绷带', '2', 659, 800, '卷', 'HUB023', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (47, 'TS0047', '方便面', '3', 1624, 3000, '箱', 'HUB024', '2027-12-01', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (48, 'TS0048', '矿泉水', '3', 706, 3000, '瓶', 'HUB024', '2027-08-30', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (49, 'TS0049', '应急照明灯', '1', 33, 60, '台', 'HUB025', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (50, 'TS0050', '警示灯', '1', 4, 60, '个', 'HUB025', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (51, 'TS0051', '一次性防护服', '2', 500, 800, '套', 'HUB026', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (52, 'TS0052', '隔离面罩', '2', 478, 500, '个', 'HUB026', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (53, 'TS0053', '压缩干粮', '3', 1362, 1500, '盒', 'HUB027', '2028-12-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (54, 'TS0054', '能量棒', '3', 1005, 1500, '根', 'HUB027', '2028-03-25', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (55, 'TS0055', '消防栓扳手', '1', 37, 60, '把', 'HUB028', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (56, 'TS0056', '水带接口', '1', 7, 60, '个', 'HUB028', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (57, 'TS0057', '感冒药', '2', 571, 800, '盒', 'HUB029', '2028-05-01', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (58, 'TS0058', '消炎药', '2', 171, 800, '盒', 'HUB029', '2028-02-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (59, 'TS0059', '牛奶', '3', 1392, 1500, '盒', 'HUB030', '2027-04-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (60, 'TS0060', '酸奶', '3', 2, 1500, '盒', 'HUB030', '2027-03-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (61, 'TS0061', '破拆锤', '1', 13, 60, '把', 'HUB031', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (62, 'TS0062', '救援撬棍', '1', 6, 60, '根', 'HUB031', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (63, 'TS0063', '医用手套', '2', 660, 800, '双', 'HUB032', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (64, 'TS0064', '防护面屏', '2', 666, 800, '个', 'HUB032', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (65, 'TS0065', '面包', '3', 1035, 1500, '袋', 'HUB033', '2027-06-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (66, 'TS0066', '蛋糕', '3', 1427, 1500, '盒', 'HUB033', '2027-05-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (67, 'TS0067', '应急睡袋', '1', 41, 60, '个', 'HUB034', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (68, 'TS0068', '防潮垫', '1', 35, 60, '张', 'HUB034', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (69, 'TS0069', '酒精湿巾', '2', 701, 800, '包', 'HUB035', '2027-09-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (70, 'TS0070', '消毒凝胶', '2', 493, 800, '瓶', 'HUB035', '2028-01-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (71, 'TS0071', '八宝粥', '3', 683, 1500, '罐', 'HUB036', '2027-12-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (72, 'TS0072', '沙琪玛', '3', 638, 1500, '包', 'HUB036', '2028-04-01', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (73, 'TS0073', '水上救援板', '1', 45, 60, '块', 'HUB037', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (74, 'TS0074', '冲锋舟', '1', 10, 20, '艘', 'HUB037', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (75, 'TS0075', '儿童口罩', '2', 275, 800, '个', 'HUB038', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (76, 'TS0076', '医用防护服儿童款', '2', 116, 800, '套', 'HUB038', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (77, 'TS0077', '苏打水', '3', 1035, 1500, '瓶', 'HUB039', '2027-07-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (78, 'TS0078', '运动饮料', '3', 28, 1500, '瓶', 'HUB039', '2027-08-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (79, 'TS0079', '干粉灭火器', '1', 2, 60, '具', 'HUB040', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (80, 'TS0080', '二氧化碳灭火器', '1', 3, 60, '具', 'HUB040', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (81, 'TS0081', '止泻药', '2', 137, 800, '盒', 'HUB041', '2028-06-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (82, 'TS0082', '止痛药', '2', 571, 800, '盒', 'HUB041', '2028-03-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (83, 'TS0083', '面粉', '3', 85, 1500, '袋', 'HUB042', '2028-10-01', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (84, 'TS0084', '挂面', '3', 214, 1500, '把', 'HUB042', '2028-09-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (85, 'TS0085', '工兵铲', '1', 33, 60, '把', 'HUB043', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (86, 'TS0086', '救援斧', '1', 17, 60, '把', 'HUB043', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (87, 'TS0087', '医用棉球', '2', 639, 800, '包', 'HUB044', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (88, 'TS0088', '碘伏棉签', '2', 112, 800, '盒', 'HUB044', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (89, 'TS0089', '火腿肠', '3', 450, 1500, '根', 'HUB045', '2027-10-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (90, 'TS0090', '鱼罐头', '3', 122, 1500, '罐', 'HUB045', '2028-11-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (91, 'TS0091', '应急广播', '1', 30, 60, '台', 'HUB046', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (92, 'TS0092', '对讲机', '1', 17, 60, '台', 'HUB046', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (93, 'TS0093', '防护口罩', '2', 732, 800, '个', 'HUB047', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (94, 'TS0094', '防尘口罩', '2', 575, 800, '个', 'HUB047', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (95, 'TS0095', '纯净水', '3', 1267, 1500, '瓶', 'HUB048', '2027-09-30', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (96, 'TS0096', '果汁', '3', 106, 1500, '盒', 'HUB048', '2027-08-25', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (97, 'TS0097', '救援担架', '1', 49, 60, '副', 'HUB049', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (98, 'TS0098', '简易担架', '1', 52, 60, '副', 'HUB049', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (99, 'TS0099', '输液贴', '2', 734, 800, '片', 'HUB050', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (100, 'TS0100', '医用胶布', '2', 775, 800, '卷', 'HUB050', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (101, 'TS0101', '饼干礼盒', '3', 139, 1500, '盒', 'HUB051', '2028-02-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (102, 'TS0102', '坚果礼盒', '3', 830, 1500, '盒', 'HUB051', '2028-01-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (103, 'TS0103', '消防水炮', '1', 10, 20, '台', 'HUB052', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (104, 'TS0104', '消防水带接头', '1', 47, 60, '个', 'HUB052', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (105, 'TS0105', '抗过敏药', '2', 399, 800, '盒', 'HUB053', '2028-04-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (106, 'TS0106', '晕车贴', '2', 90, 800, '片', 'HUB053', '2027-11-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (107, 'TS0107', '大米', '3', 7, 100, '袋', 'HUB054', '2028-10-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (108, 'TS0108', '小米', '3', 1466, 1500, '袋', 'HUB054', '2028-11-01', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (109, 'TS0109', '应急梯子', '1', 42, 60, '架', 'HUB055', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (110, 'TS0110', '登高板', '1', 34, 60, '副', 'HUB055', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (111, 'TS0111', '一次性口罩', '2', 577, 800, '个', 'HUB056', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (112, 'TS0112', '无纺布口罩', '2', 731, 800, '个', 'HUB056', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (113, 'TS0113', '压缩饼干', '3', 1226, 3000, '盒', 'HUB057', '2028-07-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (114, 'TS0114', '军用干粮', '3', 449, 1500, '盒', 'HUB057', '2028-08-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (115, 'TS0115', '救生筏', '1', 16, 60, '个', 'HUB058', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (116, 'TS0116', '水上救生绳', '1', 27, 60, '卷', 'HUB058', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (117, 'TS0117', '医用消毒液', '2', 376, 800, '瓶', 'HUB059', '2028-05-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (118, 'TS0118', '消毒喷雾', '2', 785, 800, '瓶', 'HUB059', '2027-12-25', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (119, 'TS0119', '饮料', '3', 751, 1500, '瓶', 'HUB060', '2027-07-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (120, 'TS0120', '零食大礼包', '3', 836, 1500, '包', 'HUB060', '2028-03-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (121, 'TS0121', '消防斧', '1', 17, 60, '把', 'HUB061', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (122, 'TS0122', '消防钩', '1', 44, 60, '把', 'HUB061', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (123, 'TS0123', '医用绷带', '2', 695, 800, '卷', 'HUB062', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (124, 'TS0124', '弹性绷带', '2', 92, 800, '卷', 'HUB062', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (125, 'TS0125', '食用油', '3', 96, 100, '桶', 'HUB063', '2028-08-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (126, 'TS0126', '酱油', '3', 733, 1500, '瓶', 'HUB063', '2028-09-05', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (127, 'TS0127', '救援绳索套装', '1', 33, 60, '套', 'HUB064', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (128, 'TS0128', '安全腰带', '1', 15, 60, '条', 'HUB064', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (129, 'TS0129', '护膝', '2', 509, 800, '副', 'HUB065', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (130, 'TS0130', '护肘', '2', 338, 800, '副', 'HUB065', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (131, 'TS0131', '方便面', '3', 608, 3000, '箱', 'HUB066', '2027-11-30', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (132, 'TS0132', '面包', '3', 1116, 1500, '袋', 'HUB066', '2027-10-25', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (133, 'TS0133', '应急发电机', '1', 3, 20, '台', 'HUB067', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (134, 'TS0134', '应急电源', '1', 21, 60, '台', 'HUB067', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (135, 'TS0135', '医用口罩', '2', 293, 800, '个', 'HUB068', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (136, 'TS0136', '防护面罩', '2', 644, 800, '个', 'HUB068', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (137, 'TS0137', '矿泉水', '3', 2789, 3000, '瓶', 'HUB069', '2027-08-15', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (138, 'TS0138', '功能饮料', '3', 347, 1500, '瓶', 'HUB069', '2027-09-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (139, 'TS0139', '消防灭火器', '1', 22, 60, '具', 'HUB070', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (140, 'TS0140', '灭火弹', '1', 9, 60, '枚', 'HUB070', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (141, 'TS0141', '感冒药颗粒', '2', 489, 800, '盒', 'HUB071', '2028-02-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (142, 'TS0142', '止咳药', '2', 503, 800, '盒', 'HUB071', '2028-01-25', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (143, 'TS0143', '压缩干粮', '3', 467, 1500, '盒', 'HUB080', '2028-12-20', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (144, 'TS0144', '能量饼干', '3', 1004, 1500, '盒', 'HUB090', '2028-04-10', '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (145, 'TS0145', '应急帐篷', '1', 25, 60, '顶', 'HUB100', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (146, 'TS0146', '折叠桌椅', '1', 4, 60, '套', 'HUB075', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (147, 'TS0147', '一次性餐具', '3', 106, 1500, '套', 'HUB085', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (148, 'TS0148', '垃圾袋', '3', 247, 1500, '卷', 'HUB095', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (149, 'TS0149', '医用垃圾桶', '2', 489, 800, '个', 'HUB078', NULL, '2026-03-02 14:54:38.467138');
INSERT INTO `t_things` VALUES (150, 'TS0150', '消毒桶', '2', 450, 800, '个', 'HUB088', NULL, '2026-03-02 14:54:38.467138');

SET FOREIGN_KEY_CHECKS = 1;
