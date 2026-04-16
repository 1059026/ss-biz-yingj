<template>
    <div class="ss-cesium-yingji-line">
        <el-dialog
            title="路径规划结果"
            :visible.sync="dialogVisible"
            width="450px"
            :close-on-click-modal="false"
            :modal="false"
            :modal-append-to-body="false"
            custom-class="ss-cesium-yingji-line-dialog"
            @close="handleClose"
        >
            <el-tabs v-model="activeStrategy" @tab-click="handleStrategyChange">
                <el-tab-pane label="最快路线" name="0"></el-tab-pane>
                <el-tab-pane label="最短路线" name="1"></el-tab-pane>
                <el-tab-pane label="躲避拥堵" name="10"></el-tab-pane>
            </el-tabs>
            <div class="route-info" v-if="currentRouteInfo">
                <el-form :model="currentRouteInfo" label-width="80px">
                    <el-form-item label="总距离">
                        <span>{{formatDistance(currentRouteInfo.distance)}}</span>
                    </el-form-item>
                    <el-form-item label="红绿灯">
                        <span>{{currentRouteInfo.traffic_lights || 0}} 个</span>
                    </el-form-item>
                    <el-form-item label="预计时间">
                        <span>{{formatDuration(currentRouteInfo.duration)}}</span>
                    </el-form-item>
                    <el-form-item label="路线说明">
                        <div class="steps">
                            <div v-for="(step, index) in currentRouteInfo.steps" :key="index" class="step-item">
                                <div class="step-index">{{index + 1}}</div>
                                <div class="step-content">
                                    <div class="step-action">{{(Array.isArray(step.action) && step.action.length === 0) || !step.action ? '抵达' : step.action}}</div>
                                    <div class="step-road">{{step.instruction}}</div>
                                    <div class="step-distance">{{step.distance}} 米</div>
                                </div>
                            </div>
                        </div>
                    </el-form-item>
                </el-form>
            </div>
            <div v-else class="no-route">
                请先设置起点和终点坐标
            </div>
        </el-dialog>
    </div>
</template>
<script>
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-features.vue';
import axios from 'axios';
import gcj02ToWgs84 from '@/utils/index.js';
// 1. 核心配置（替换为你的高德Web服务Key）
const AMAP_KEY = '3e822c613593e5cc02db6c634a8ccf10'; // 务必替换成自己的Key

export default {
    name: 'ss-cesium-yingji-line',
    extends: Base,
    props: {
        dataAll: {
            type: Array,
            default: () => []
        },
        config: {
            type: Object,
            default: () => ({
                origin: '', // 起点坐标（经度,纬度）
                destination: '', // 终点坐标
                output: 'json'
            })
        }
    },
    watch: {
        dialogVisible (val) {
            if (!val) {
                // 当弹窗关闭时，清除地图上的路线
                this.clearMapRoute();
            }
        },
        config: {
            handler (newVal, oldVal) {
                // 判断起点是否发生变化
                const originChanged = newVal.origin !== this.lastOrigin;
                const hasValues = newVal.origin && newVal.destination;
                
                if (originChanged) {
                    const wasEmpty = !this.lastOrigin;
                    this.lastOrigin = newVal.origin;
                    
                    // 如果起点发生了更新（且不是初始化时的空值），则关闭弹窗并清除路线
                    if (!wasEmpty) {
                        this.dialogVisible = false;
                        this.routeResults = {};
                        // 注意：dialogVisible变为false会触发watcher调用clearMapRoute
                        return;
                    }
                }

                if (hasValues) {
                    // 当起点或终点变化时，清空之前缓存的路线结果
                    // 注意：如果是单纯的终点变化，或者初始化，会走到这里
                    this.routeResults = {};
                    this._internal_init(this.layerObject, this.activeStrategy);
                }
            },
            deep: true
        }
    },
    data () {
        return {
            mapInstance: null, // 保存地图实例
            polyline: null, // 保存绘制的路线
            dialogVisible: false, // 弹窗可见性
            activeStrategy: '0', // 当前选中的驾车策略
            currentRouteInfo: null, // 当前路线信息
            routeResults: {}, // 保存不同策略的路线结果
            lastOrigin: '' // 上一次的起点坐标
        };
    },
    async mounted () {
        await this.$nextTick();
        this.init();
    },
    methods: {
        // 清除地图路线
        clearMapRoute () {
            const currentLayer = this.layerObject;
            if (currentLayer) {
                currentLayer.clear();
            }
            this.polyline = null;
        },
        // 绘制路线的方法
        drawRoute (routePath) {
            const DC = this.$dc;
            const currentLayer = this.layerObject;
            if (!currentLayer) return;

            // 清除已渲染的路线
            currentLayer.clear();

            if (!routePath || !routePath.steps) return;

            // 拼接整条路径的坐标串
            const polylineStr = routePath.steps.map(step => step.polyline).join(';');

            // 构造 DC.Polyline 并设置样式
            let polyline = new DC.Polyline(polylineStr);
            polyline.setStyle({
                'width': 5, // 线宽
                'material': DC.Color.fromCssColorString('#00FFFF').withAlpha(0.9), // 颜色：高亮青
                'clampToGround': true // 贴地渲染（跟随地形）
            });
            currentLayer.addOverlay(polyline);
        },
        // 2. Axios 调用高德路径规划API
        async _internal_init (layer, strategy = '0') {
            const DC = this.$dc;
            // 使用传入的layer参数或this.layerObject
            const currentLayer = layer || this.layerObject;
            if (!currentLayer) {
                console.error('图层对象不存在，无法初始化路线');
                return;
            }
            if (!this.config.origin || !this.config.destination) {
                console.error('起点或终点坐标不存在，无法初始化路线');
                return;
            }
            try {
                // 拼接请求参数
                const params = {
                    origin: this.config.origin,
                    destination: this.config.destination,
                    strategy: strategy,
                    output: this.config.output || 'json',
                    key: AMAP_KEY
                };
                console.log('params:', params);
                // 发送GET请求（驾车路径规划接口）
                const response = await axios.get(
                    'https://restapi.amap.com/v3/direction/driving',
                    { params } // Axios 自动拼接参数到URL
                );
                const res = response.data;
                if (res.status === '1') {
                    console.log('路径规划结果：', res);
                    
                    // 获取路径数据
                    const pathData = res.route && res.route.paths && res.route.paths[0] ? res.route.paths[0] : null;
                    
                    if (pathData) {
                        // 绘制路线
                        this.drawRoute(pathData);
                        
                        // 拼接coordinates需要的二维数组（保留日志逻辑）
                        const polylineStr = pathData.steps.map(step => step.polyline).join(';');
                        let gcjPoints = polylineStr.split(';').map(item => {
                            let [lng, lat] = item.split(',');
                            return [Number(lng), Number(lat)];
                        });
                        // 遍历转换为WGS84
                        const wgs84Points = gcjPoints.map(([lng, lat]) => {
                            const [wgsLng, wgsLat] = gcj02ToWgs84(lng, lat);
                            return [wgsLng, wgsLat]; // 转换后的WGS84坐标
                        });
                        console.log('coordinates:', wgs84Points);
                    }

                    // 更新路径规划结果到视图
                    console.log('画线:', res);
                    this.polyline = res;
                    // 保存当前策略的路线结果
                    this.routeResults[strategy] = pathData;
                    // 更新当前路线信息
                    this.currentRouteInfo = this.routeResults[strategy];
                    // 显示弹窗
                    this.dialogVisible = true;
                } else {
                    console.log(`路径规划失败：${res.info}（错误码：${res.infocode}）`);
                }
            } catch (error) {
                // 捕获网络/请求错误
                console.error('请求异常：', error);
                alert(`请求失败：${error.message || '网络异常'}`);
            }
        },
        // 处理策略切换
        async handleStrategyChange (tab) {
            const strategy = tab.paneName;
            this.activeStrategy = strategy;

            // 如果已经有该策略的结果，直接使用
            if (this.routeResults[strategy]) {
                this.currentRouteInfo = this.routeResults[strategy];
                // 重新绘制缓存的路线
                this.drawRoute(this.routeResults[strategy]);
            } else {
                // 否则重新请求
                await this._internal_init(this.layerObject, strategy);
            }
        },
        formatDuration (seconds) {
            if (!seconds) return '0秒';
            const m = Math.floor(seconds / 60);
            const s = seconds % 60;
            if (m === 0) return `${s}秒`;
            return `${m}分${s}秒`;
        },
        formatDistance (meters) {
            if (!meters) return '0.00公里';
            return (meters / 1000).toFixed(2) + '公里';
        }
    }
};
</script>
<style>
    .ss-cesium-yingji-line{
        position:fixed;
        top: 200px;
        right: 700px;
        z-index: 99999;
        pointer-events: none;
    }
    /* 根据子元素来决定当前图层是否需要清除事件响应,避免影响底层地图点击事件 */
    .ss-layer-cmeta-vue2:has(>.ss-layer-wrapper>.placeholder-ss-cesium-yingji-line){
        pointer-events: none!important;
    }
    
    /* Ensure wrapper does not block clicks and mask is hidden */
    .ss-cesium-yingji-line .el-dialog__wrapper {
        pointer-events: none !important;
        background: none !important;
    }
    
    .ss-cesium-yingji-line .v-modal {
        display: none !important;
    }

    /* Dark Theme Dialog Styles */
    .ss-cesium-yingji-line-dialog {
        pointer-events: auto !important;
        position: fixed !important;
        top: 100px;
        right: 400px;
        z-index: 9999999;
        margin: 0 !important;
        transform: none !important;
        background: rgba(13, 33, 62, 0.9) !important;
        border: 1px solid #00a1ff;
        box-shadow: 0 0 15px rgba(0, 161, 255, 0.4);
    }

    .ss-cesium-yingji-line-dialog .el-dialog__header {
        border-bottom: 1px solid rgba(0, 161, 255, 0.3);
        padding: 15px 20px;
    }

    .ss-cesium-yingji-line-dialog .el-dialog__title {
        color: #00ffff;
        font-weight: bold;
        font-size: 20px; /* 18+2 */
    }

    .ss-cesium-yingji-line-dialog .el-dialog__close {
        color: #00ffff !important;
        font-size: 18px; /* default 16+2? usually icon size */
    }

    .ss-cesium-yingji-line-dialog .el-dialog__body {
        color: #fff;
        padding: 20px;
        font-size: 16px; /* 14+2 */
    }

    /* Tabs Styles */
    .ss-cesium-yingji-line-dialog .el-tabs__item {
        color: rgba(255, 255, 255, 0.7);
        font-size: 16px; /* 14+2 */
    }
    
    .ss-cesium-yingji-line-dialog .el-tabs__item.is-active {
        color: #00ffff;
    }

    .ss-cesium-yingji-line-dialog .el-tabs__nav-wrap::after {
        background-color: rgba(0, 161, 255, 0.3);
    }

    /* Form Styles */
    .ss-cesium-yingji-line-dialog .el-form-item__label {
        color: rgba(255, 255, 255, 0.9);
        font-size: 16px; /* 14+2 */
    }
    
    .ss-cesium-yingji-line-dialog .el-form-item__content {
        color: #fff;
        font-size: 16px; /* 14+2 */
    }

    /* Steps Styles */
    .route-info {
        margin-top: 20px;
    }
    
    .steps {
        max-height: 300px;
        overflow-y: auto;
        border: 1px solid rgba(0, 161, 255, 0.3);
        border-radius: 4px;
        padding: 10px;
        background: rgba(0, 0, 0, 0.2);
    }
    
    /* Scrollbar styling for steps */
    .steps::-webkit-scrollbar {
        width: 6px;
    }
    .steps::-webkit-scrollbar-thumb {
        background: rgba(0, 161, 255, 0.5);
        border-radius: 3px;
    }
    .steps::-webkit-scrollbar-track {
        background: rgba(0, 0, 0, 0.1);
    }

    .step-item {
        display: flex;
        margin-bottom: 8px;
        position: relative;
    }
    
    .step-item:not(:last-child)::after {
        content: '';
        position: absolute;
        left: 14px;
        top: 25px;
        bottom: -10px;
        width: 2px;
        background-color: rgba(0, 161, 255, 0.3);
    }
    
    .step-index {
        width: 30px;
        height: 30px;
        border-radius: 50%;
        background-color: rgba(0, 161, 255, 0.2);
        border: 1px solid #00a1ff;
        color: #00ffff;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        margin-right: 10px;
        flex-shrink: 0;
        box-shadow: 0 0 5px rgba(0, 161, 255, 0.5);
        font-size: 14px; /* 12+2 */
    }
    
    .step-content {
        flex: 1;
        display: flex;
        flex-direction: column;
        justify-content: center;
        text-align: left;
    }
    
    .step-action {
        font-weight: bold;
        margin-bottom: 2px;
        color: #fff;
        font-size: 16px; /* 14+2 */
    }
    
    .step-road {
        color: rgba(255, 255, 255, 0.7);
        margin-bottom: 2px;
        font-size: 14px; /* 12+2 */
    }
    
    .step-distance {
        color: rgba(0, 255, 255, 0.7);
        font-size: 14px; /* 12+2 */
    }
    
    .no-route {
        text-align: center;
        padding: 40px 0;
        color: rgba(255, 255, 255, 0.5);
    }
</style>
