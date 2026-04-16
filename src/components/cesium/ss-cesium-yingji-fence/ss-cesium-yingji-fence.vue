<template>
    <div class="ss-cesium-yingji-fence">
        <!-- <div class="basic-toolbar">
            <button v-for="button in buttons" :key="button.key" :class="{'selected': button.key === selectedButton}" @click="handleAdd(button.key)">
                {{ button.label }}
            </button>
        </div> -->

        <!-- 滚动警告栏 -->
        <div v-if="show && warningMessage && warningVisible" class="warning-marquee">
            <div class="marquee-wrapper">
                <div class="marquee-content">{{ warningMessage }}</div>
            </div>
            <div class="marquee-close" @click="closeWarning">×</div>
        </div>

        <!-- 详情弹窗 -->
        <div v-if="popupVisible" class="fence-popup" :style="{ left: popupPosition.x + 'px', top: popupPosition.y + 'px' }">
            <div class="popup-header">
                <span>{{ popupData.site_name }}</span>
                <span class="close-btn" @click="closePopup">×</span>
            </div>
            <div class="popup-body">
                <div class="row">
                    <span class="label">等级：</span>
                    <span :style="{ color: popupData.relocation_level===1?'#FF0000':(popupData.relocation_level===2?'#FFFF00':'#00FF00') }">{{ popupData.relocation_level }}级</span>
                </div>
                <div class="row">
                    <span class="label">时间：</span>
                    <span>{{ popupData.relocation_time }}</span>
                </div>
                <div class="row">
                    <span class="label">描述：</span>
                    <span>{{ popupData.abnormal_record }}</span>
                </div>
            </div>
        </div>
    </div>
</template>
<script>
import UUID from 'uuid/v4';
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-ui.vue';
import axios from 'axios';

/**
 * 鼠标漫游组件
 */
export default {
    name: 'ss-cesium-yingji-fence',
    extends: Base,
    data () {
        let buttons = [
            { label: '清除标记', key: 'clear' },
            { label: '标记区域', key: 'polygon' }
        ];
        return {
            buttons,
            selectedButton: '',
            fenceData: null, // 围栏数据
            warningMessage: '', // 滚动警告信息
            warningVisible: true, // 滚动警告栏显示状态
            popupVisible: false, // 弹窗显示状态
            popupData: {}, // 弹窗数据
            popupPosition: { x: 0, y: 0 } // 弹窗位置
        };
    },
    props: {
        show: {
            type: Boolean,
            default: true
        },
        direction: {
            type: String,
            default: 'horizontal' // horizontal, vertical
        },
        bgImage: {
            type: String,
            default: ''
        },
        image: {
            type: String,
            default: ''
        },
        selectedImage: {
            type: String,
            default: ''
        },
        objectFit: {
            type: String,
            default: 'fill'
        }
    },
    watch: {
        show (val) {
            this.handleShowHide(val);
        }
    },
    async mounted () {
        await this.$nextTick();
        this.init();
    },
    beforeDestroy () {
        this.remove();
    },
    methods: {
        /**
         * 初始化
         */
        async init () {
            const response = await axios.get(
                '/ss-data-api/QPROXY?__name__=yingji_important_area'
            );
            this.fenceData = response.data.data;
            let dcViewer = await this.waitDcViewer();
            if (!dcViewer) throw new Error('未获取到DC地图对象');

            const DC = this.$dc;

            // 添加图层
            let layerId = UUID();
            let layer = new DC.VectorLayer(layerId);

            dcViewer.addLayer(layer);
            this.layerObject = layer;
            this.layerReady = true;

            // 渲染MockData数据
            this.renderFenceData();

            // 绑定图层点击事件
            layer.on(DC.MouseEventType.CLICK, this.handleLayerClick);

            // 初始状态处理
            if (this.show) {
                this.flyToTarget();
            }

            /**
             * @event ready 图层初始化完成事件
             */
            this.$emit('ready', layer);
        },

        async handleShowHide (show) {
            let layer = this.layerObject;
            if (!layer) return;

            layer.show = show;

            if (show) {
                // 显示时，定位到目标区域
                setTimeout(() => { // 防止和其它模块的定位有冲突
                    this.flyToTarget();
                }, 1000);
            } else {
                // 隐藏时，定位到南昌市
                this.flyToNanchang();
            }
        },

        flyToTarget () {
            let dcViewer = this.getDcViewer();
            if (!dcViewer) return;

            // 优先使用第一条数据的中心点
            let center;
            if (this.fenceData && this.fenceData.length > 0) {
                let firstItem = this.fenceData[0];
                /* eslint-disable camelcase */
                let { center_lng, center_lat } = firstItem;
                if (center_lng && center_lat) {
                    center = [Number(center_lng), Number(center_lat)];
                }
                /* eslint-enable camelcase */
            }

            // 如果没有数据，使用默认坐标 [115.86234572568046, 28.592847502771196]
            if (!center) {
                center = [115.86234572568046, 28.592847502771196];
            }

            // 估算合适的高度，比如 1500 米左右可以看清局部区域
            let height = 1500;

            // [lng, lat, alt, heading, pitch, roll]
            dcViewer.flyToPosition(
                [...center, height, 0, -90, 0],
                () => {}, // complete callback
                1 // duration
            );
        },

        flyToNanchang () {
            let dcViewer = this.getDcViewer();
            if (!dcViewer) return;
            // 南昌市大概坐标，这里使用一个通用的城市级视角
            // 假设南昌中心点 [115.857963, 28.683016]
            // 放大缩放级别意味着高度变高，比如 50000 米
            let center = [115.857963, 28.683016];
            let height = 50000;

            // [lng, lat, alt, heading, pitch, roll]
            dcViewer.flyToPosition(
                [...center, height, 0, -90, 0],
                () => {},
                1
            );
        },

        renderFenceData () {
            let { fenceData, layerObject: layer } = this;
            if (!fenceData || !layer) return;

            const DC = this.$dc;
            let warningMsgList = [];

            fenceData.forEach(item => {
                /* eslint-disable camelcase */
                let { polygon_points, relocation_level, site_name, abnormal_record } = item;

                // 数据容错：解析 polygon_points
                if (typeof polygon_points === 'string') {
                    try {
                        polygon_points = JSON.parse(polygon_points);
                    } catch (e) {
                        // console.error('解析 polygon_points 失败:', e, item);
                        return;
                    }
                }

                if (!polygon_points || polygon_points.length === 0) return;

                // 收集1级警情描述
                if (relocation_level === 1 && abnormal_record) {
                    warningMsgList.push(site_name+'：'+abnormal_record);
                }

                // 颜色映射：1级红色，2级黄色，3级绿色
                let colorMap = {
                    1: DC.Color.fromCssColorString('#FF0000'),
                    2: DC.Color.fromCssColorString('#FFFF00'),
                    3: DC.Color.fromCssColorString('#00FF00')
                };
                let baseColor = colorMap[relocation_level] || DC.Color.BLUE;

                // 构造多边形
                try {
                    let polygon = new DC.Polygon(polygon_points);
                    polygon.setStyle({
                        material: baseColor.withAlpha(0.4), // 填充颜色透明度
                        outline: true,
                        outlineColor: baseColor,
                        outlineWidth: 2,
                        clampToGround: true // 贴地
                    });

                    // 绑定属性
                    polygon.attr = item;

                    // 添加到图层
                    layer.addOverlay(polygon);
                } catch (e) {
                    // console.error('添加围栏失败:', e);
                }
                /* eslint-enable camelcase */
            });

            // 设置滚动警告信息
            if (warningMsgList.length > 0) {
                this.warningMessage = warningMsgList.join('   |   ');
            }
        },

        handleLayerClick (e) {
            if (!e || !e.overlay || !e.overlay.attr) return;
            let item = e.overlay.attr;

            // 更新弹窗数据
            this.popupData = item;

            // 计算弹窗位置（屏幕坐标）
            // e.windowPosition 是 Cesium 的 Cartesian2 屏幕坐标
            if (e.windowPosition) {
                this.popupPosition = {
                    x: e.windowPosition.x + 20, // 稍微偏移，避免遮挡点击点
                    y: e.windowPosition.y - 20
                };
                this.popupVisible = true;
            }
        },

        closePopup () {
            this.popupVisible = false;
        },

        closeWarning () {
            this.warningVisible = false;
        },

        /**
         * 移除图层
         */
        async remove () {
            let dcViewer = this.getDcViewer();

            // 移除图层对象
            if (this.layerObject) {
                if (dcViewer)dcViewer.removeLayer(this.layerObject);
                this.layerObject = null;
            }

            this.layerReady = false;
        },

        async handleAdd (type) {
            let dcViewer = await this.waitDcViewer();
            if (!dcViewer) throw new Error('未获取到DC地图对象');
            const DC = this.$dc;
            const layer = this.layerObject;
            if (!layer) return;

            // 清除
            if (type === 'clear') {
                this.measure.deactivate();
                layer.clear();

                /**
                 * @event clear 清除完成事件
                 */
                this.$emit('clear');
                return;
            }
            // 绘制
            let plot = new DC.Plot(dcViewer, {});
            plot.draw(type, overlay => {
                if (!overlay) return;
                layer.addOverlay(overlay);

                // 获取坐标集
                let positions = overlay.positions || [];
                // 转换坐标为 WGS84
                let wgs84Arr = positions.map(pos => [pos._lng, pos._lat]);
                // console.log('标绘完成，坐标集(WGS84):', wgs84Arr);

                overlay.on(DC.MouseEventType.RIGHT_CLICK, async e => {
                    // 延迟500毫秒，避免与click事件冲突
                    await new Promise(resolve => setTimeout(resolve, 200));
                    let properties = overlay.attr || {};
                    this.$contextmenu({
                        items: [
                            { label: properties.name || '标绘', disabled: true, divided: true },
                            { label: '编辑',
                                onClick: () => {
                                    plot.edit(overlay);
                                } },
                            { label: '删除',
                                onClick: () => {
                                    overlay.remove();
                                } }
                        ],
                        x: e.windowPosition.x,
                        y: e.windowPosition.y,
                        zIndex: 100,
                        minWidth: 120
                    });
                });
            });
        }
    }
};
</script>
<style>
    .ss-cesium-yingji-fence{
        position:fixed;
        bottom: 300px;
        left: 500px;
        z-index: 99999;
        pointer-events: none;
    }
    /* 根据子元素来决定当前图层是否需要清除事件响应,避免影响底层地图点击事件 */
    .ss-layer-cmeta-vue2:has(>.ss-layer-wrapper>.placeholder-ss-cesium-yingji-fence){
        pointer-events: none!important;
    }
    .basic-toolbar{
        pointer-events: auto;
    }

    /* 滚动警告栏样式 */
    .warning-marquee {
        position: fixed;
        top: 100px;
        left: 50%;
        transform: translateX(-50%);
        width: 30%; /* 缩短到原来的三分之一左右 (原80%) */
        height: 40px;
        line-height: 40px;
        background: rgba(255, 0, 0, 0.7);
        color: #fff;
        border-radius: 4px;
        z-index: 9999;
        pointer-events: auto;
        box-shadow: 0 0 10px rgba(255, 0, 0, 0.5);
        display: flex;
        align-items: center;
    }
    .marquee-wrapper {
        flex: 1;
        overflow: hidden;
        white-space: nowrap;
        height: 100%;
        position: relative;
    }
    .marquee-content {
        display: inline-block;
        padding-left: 100%;
        animation: marquee 25s linear infinite;
        font-weight: bold;
        font-size: 16px;
    }
    .marquee-close {
        width: 30px;
        text-align: center;
        cursor: pointer;
        font-size: 20px;
        font-weight: bold;
        border-left: 1px solid rgba(255, 255, 255, 0.3);
        background: rgba(0, 0, 0, 0.1);
    }
    .marquee-close:hover {
        background: rgba(0, 0, 0, 0.3);
    }
    @keyframes marquee {
        0% { transform: translateX(0); }
        100% { transform: translateX(-100%); }
    }

    /* 详情弹窗样式 */
    .fence-popup {
        position: fixed;
        width: 300px;
        background: rgba(0, 0, 0, 0.85);
        border: 1px solid #00bcff;
        border-radius: 4px;
        color: #fff;
        z-index: 10000;
        pointer-events: auto;
        box-shadow: 0 0 15px rgba(0, 188, 255, 0.3);
    }
    .popup-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 8px 12px;
        background: rgba(0, 188, 255, 0.2);
        border-bottom: 1px solid #00bcff;
        font-weight: bold;
    }
    .close-btn {
        cursor: pointer;
        font-size: 18px;
        color: #ccc;
    }
    .close-btn:hover {
        color: #fff;
    }
    .popup-body {
        padding: 12px;
    }
    .row {
        margin-bottom: 8px;
        line-height: 1.5;
        display: flex;
    }
    .row:last-child {
        margin-bottom: 0;
    }
    .label {
        color: #aaa;
        width: 50px;
        flex-shrink: 0;
    }
</style>
