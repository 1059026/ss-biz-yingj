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

 Date: 02/03/2026 11:27:27
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for t_base_dept
-- ----------------------------
DROP TABLE IF EXISTS `t_base_dept`;
CREATE TABLE `t_base_dept`  (
  `id` int NOT NULL AUTO_INCREMENT COMMENT 'ID',
  `dept_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '部门编码',
  `dept_name` varchar(256) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '部门名称',
  `dept_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '部门类型',
  `area_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '区划编码',
  `are-name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '区划名称',
  `parent_id` int NULL DEFAULT NULL COMMENT '父级ID',
  `parent_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '父级编码',
  `sort` int NULL DEFAULT NULL COMMENT '排序值',
  `lng` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '经度（X）',
  `lat` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '纬度（Y）',
  `geom` point NULL COMMENT '地理坐标点',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '备注',
  `ext01` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ext02` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ext03` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ext04` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL,
  `ext05` json NULL,
  `flag_disabled` int NULL DEFAULT NULL COMMENT '禁用标记',
  `flag_del` int NULL DEFAULT NULL COMMENT '删除标记',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `idx_base_dept_code`(`dept_code` ASC) USING BTREE,
  INDEX `idx_base_dept_sort`(`parent_code` ASC, `sort` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '机构表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of t_base_dept
-- ----------------------------
INSERT INTO `t_base_dept` VALUES (1, '360100', '南昌市应急管理局', '03', '360100', '南昌市', NULL, '360000', NULL, '115.85622953614967', '28.70432402885116', ST_GeomFromText('POINT(115.85622953615 28.7043240288512)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (2, '360102', '东湖区应急管理局', '04', '360102', '东湖区', NULL, '360101', NULL, '115.888710971283', '28.720271008553752', ST_GeomFromText('POINT(115.888710971283 28.7202710085538)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (3, '360103', '西湖区应急管理局', '04', '360103', '西湖区', NULL, '360101', NULL, '115.86593501317076', '28.65339929378694', ST_GeomFromText('POINT(115.865935013171 28.6533992937869)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (4, '360104', '青云谱区应急管理局', '04', '360104', '青云谱区', NULL, '360101', NULL, '115.91903386993681', '28.62424899468517', ST_GeomFromText('POINT(115.919033869937 28.6242489946852)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (5, '360111', '青山湖区应急管理局', '04', '360111', '青山湖区', NULL, '360101', NULL, '115.95278279747923', '28.68609354410367', ST_GeomFromText('POINT(115.952782797479 28.6860935441037)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (6, '360112', '新建区应急管理局', '04', '360112', '新建区', NULL, '360101', NULL, '115.71140463792011', '28.70432402885116', ST_GeomFromText('POINT(115.71140463792 28.7043240288512)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (7, '360113', '红谷滩区应急管理局', '04', '360113', '红谷滩区', NULL, '360101', NULL, '115.8418333237412', '28.693037963629767', ST_GeomFromText('POINT(115.841833323741 28.6930379636298)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (8, '360121', '南昌县应急管理局', '04', '360121', '南昌县', NULL, '360101', NULL, '115.93578865885648', '28.553663083214182', ST_GeomFromText('POINT(115.935788658856 28.5536630832142)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (9, '360123', '安义县应急管理局', '04', '360123', '安义县', NULL, '360101', NULL, '115.538615006147', '28.849100433513065', ST_GeomFromText('POINT(115.538615006147 28.8491004335131)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (10, '360124', '进贤县应急管理局', '04', '360124', '进贤县', NULL, '360101', NULL, '116.23151881644539', '28.383888182599303', ST_GeomFromText('POINT(116.231518816445 28.3838881825993)'), NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);

-- ----------------------------
-- Records of new specialized departments
-- ----------------------------
INSERT INTO `t_base_dept` VALUES (11, '36010001', '应急总指挥部', '02', '360100', '南昌市', NULL, '360000', 1, '115.8600', '28.6800', ST_GeomFromText('POINT(115.8600 28.6800)'), '负责全市应急事件的统一指挥调度', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (12, '36010002', '市自然资源和规划局', '03', '360100', '南昌市', NULL, '360000', 2, '115.8712', '28.6955', ST_GeomFromText('POINT(115.8712 28.6955)'), '负责地质灾害（山体滑坡）监测与防治', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (13, '36010003', '市森林防火指挥部', '03', '360100', '南昌市', NULL, '360000', 3, '115.7580', '28.8801', ST_GeomFromText('POINT(115.7580 28.8801)'), '负责森林火灾的预防与扑救指挥', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (14, '36010004', '市交通运输局', '03', '360100', '南昌市', NULL, '360000', 4, '115.8950', '28.7123', ST_GeomFromText('POINT(115.8950 28.7123)'), '负责交通基础设施的抢修与恢复', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (15, '36010005', '市公安局交管支队', '03', '360100', '南昌市', NULL, '360000', 5, '115.9010', '28.7250', ST_GeomFromText('POINT(115.9010 28.7250)'), '负责交通事故现场处理与交通疏导', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (16, '36010006', '市卫生健康委员会', '03', '360100', '南昌市', NULL, '360000', 6, '115.9130', '28.6788', ST_GeomFromText('POINT(115.9130 28.6788)'), '负责医疗救护与公共卫生事件处置', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (17, '36010007', '市安全生产监督管理局', '03', '360100', '南昌市', NULL, '360000', 7, '115.9245', '28.6632', ST_GeomFromText('POINT(115.9245 28.6632)'), '负责生产安全事故的调查与处理', NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `t_base_dept` VALUES (18, '36010008', '市消防救援支队', '03', '360100', '南昌市', NULL, '360000', 8, '115.9311', '28.6599', ST_GeomFromText('POINT(115.9311 28.6599)'), '负责火灾扑救与综合性应急救援', NULL, NULL, NULL, NULL, NULL, NULL, NULL);

SET FOREIGN_KEY_CHECKS = 1;
