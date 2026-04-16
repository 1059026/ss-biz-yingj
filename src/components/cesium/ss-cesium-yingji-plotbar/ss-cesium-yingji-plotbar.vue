<template>
    <div class="ss-cesium-yingji-plotbar" v-if="internalVisible">
        <!-- 推演过程（左侧时间线：路线 / 开始 / 抵达，耗时为高德预计而非动画墙钟） -->
        <div v-if="showSimProcessDock" class="arrival-dock sim-process-dock">
            <div class="arrival-dock-header">推演过程</div>
            <div ref="simProcessBody" class="arrival-dock-body">
                <div
                    v-for="row in simulationTimeline"
                    :key="row.id"
                    class="arrival-dock-item sim-timeline-item"
                    :class="'sim-timeline-' + row.kind"
                >
                    {{ row.text }}
                </div>
                <div v-if="!simulationTimeline.length && simulationRunning" class="arrival-dock-empty">
                    等待路线或推演动画…
                </div>
            </div>
        </div>
        <div class="basic-toolbar">
            <button v-for="button in filteredButtons" :key="button.key" :class="{'selected': button.key === selectedButton}" @click="handleAdd(button.key)">
                {{ button.label }}
            </button>
            <button v-if="isAreaSelected" key="cancel" @click="handleAdd('cancel')">退出区域处置</button>
        </div>
        <div v-if="isAreaSelected" class="simulation-toolbar">
            <span class="sim-label">推演调速</span>
            <el-slider
                v-model="simulationSpeedMultiplier"
                :min="0.2"
                :max="5"
                :step="0.1"
                :show-tooltip="true"
                class="sim-slider"
            />
            <span class="sim-hint">倍率 {{ simulationSpeedMultiplier.toFixed(1) }}（基准为规划速度的 {{ planSpeedFactor }} 倍）</span>
            <template v-if="simulationRunning">
                <el-button size="mini" type="primary" @click="toggleSimulationPause">{{ simulationPaused ? '继续' : '暂停' }}</el-button>
                <el-button size="mini" @click="stopSimulation">停止推演</el-button>
            </template>
        </div>
        <ss-cesium-yingji-plot-data-panel
            v-if="isSidebarVisible"
            :filter-case-data="filterCaseData"
            :filter-person-data="filterPersonData"
            :filter-vehicle-data="filterVehicleData"
            :filter-hub-data="filterHubData"
            :filter-team-data="filterTeamData"
            :filter-things-data="filterThingsData"
            :dict="dict"
            :active-case-data="activeCaseData"
            @close="isSidebarVisible = false"
            @exit-dispatch="handleAdd('cancel')"
            @dispatch-selection-change="onDispatchSelectionChange"
            @start-simulation="onStartSimulation"
        />
        <!-- 详情弹窗 -->
        <div v-if="popupVisible" class="plotbar-popup" :style="{ left: popupPosition.x + 'px', top: popupPosition.y + 'px' }">
            <!-- Case Details -->
            <div v-if="popupData.case_code">
                <div class="popup-header">
                    <span>事件详情</span>
                    <span class="close-btn-popup" @click="closePopup">×</span>
                </div>
                <div class="popup-body">
                    <p><strong>事件类型：</strong><span>{{ (dict.case_type && dict.case_type[popupData.case_type]) || popupData.case_type || '--' }}</span></p>
                    <p><strong>事件时间：</strong><span>{{ popupData.case_time || '--' }}</span></p>
                    <p><strong>管辖单位：</strong><span>{{ popupData.dept_name || '--' }}</span></p>
                    <p><strong>事件级别：</strong><span>{{ (dict.case_level && dict.case_level[popupData.case_level]) || popupData.case_level || '--' }}</span></p>
                    <p><strong>事件状态：</strong><span>{{ (dict.case_status && dict.case_status[popupData.case_status]) || popupData.case_status || '--' }}</span></p>
                    <p><strong>报告人：</strong><span>{{ popupData.reporter_name || '--' }}</span></p>
                    <p><strong>联系电话：</strong><span>{{ popupData.reporter_phone || '--' }}</span></p>
                    <p><strong>地址：</strong><span>{{ popupData.case_location || '--' }}</span></p>
                    <p><strong>报告内容：</strong><span>{{ popupData.case_detail || '--' }}</span></p>
                </div>
                <div class="popup-footer">
                    <button class="action-btn" @click="openSidebar">事件处置</button>
                </div>
            </div>
            <!-- Team Details -->
            <div v-else-if="popupData.team_code">
                <div class="popup-header">
                    <span>队伍详情</span>
                    <span class="close-btn-popup" @click="closePopup">×</span>
                </div>
                <div class="popup-body">
                    <p><strong>队伍名称：</strong><span>{{ popupData.team_name || '--' }}</span></p>
                    <p><strong>队伍类型：</strong><span>{{ popupData.team_type || '--' }}</span></p>
                    <p><strong>队伍人数：</strong><span>{{ popupData.team_people || '--' }}</span></p>
                    <p><strong>队伍状态：</strong><span>{{ popupData.team_status || '--' }}</span></p>
                    <p><strong>联系人：</strong><span>{{ popupData.team_captain || '--' }}</span></p>
                    <p><strong>联系电话：</strong><span>{{ popupData.team_tel || '--' }}</span></p>
                    <p><strong>携带物资：</strong><span>{{ popupData.material_list || '--' }}</span></p>
                </div>
            </div>
            <!-- Hub Details -->
            <div v-else-if="popupData.hub_id">
                <div class="popup-header">
                    <span>仓库详情</span>
                    <span class="close-btn-popup" @click="closePopup">×</span>
                </div>
                <div class="popup-body">
                    <p><strong>仓库名称：</strong><span>{{ popupData.hub_name || '--' }}</span></p>
                    <p><strong>仓库地址：</strong><span>{{ popupData.hub_address || '--' }}</span></p>
                    <p><strong>负责人：</strong><span>{{ popupData.hub_manager || '--' }}</span></p>
                    <p><strong>联系电话：</strong><span>{{ popupData.hub_phone || '--' }}</span></p>
                    <hr class="popup-divider">
                    <p><strong>物资明细：</strong></p>
                    <div v-if="isLoadingMaterials" class="loading-text">加载中...</div>
                    <div v-else-if="hubMaterials.length > 0" class="materials-table-container">
                        <table class="materials-table">
                            <thead>
                                <tr>
                                    <th>物资名称</th>
                                    <th>物资类型</th>
                                    <th>物资数量</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr v-for="(item, index) in hubMaterials" :key="index">
                                    <td>{{ item.things_name }}</td>
                                    <td>{{ item.things_type }}</td>
                                    <td>{{ item.things_num }}</td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                    <div v-else class="no-data-text">暂无物资信息</div>
                </div>
            </div>
            <!-- Person Details -->
            <div v-else-if="popupData.person_id">
                <div class="popup-header">
                    <span>人员详情</span>
                    <span class="close-btn-popup" @click="closePopup">×</span>
                </div>
                <div class="popup-body">
                    <p><strong>姓名：</strong><span>{{ popupData.person_name || '--' }}</span></p>
                    <p><strong>部门：</strong><span>{{ popupData.dept_name || '--' }}</span></p>
                    <p><strong>职位：</strong><span>{{ popupData.position || '--' }}</span></p>
                    <p><strong>电话：</strong><span>{{ popupData.phone || '--' }}</span></p>
                    <div class="detail-section-header">生命体征</div>
                    <div class="grid-row">
                        <p class="detail-item"><strong>电量：</strong><span>{{ popupData.battery != null ? popupData.battery + '%' : '--' }}</span></p>
                        <p class="detail-item"><strong>心率：</strong><span>{{ popupData.heart_rate || '--' }}</span></p>
                    </div>
                    <div class="grid-row">
                        <p class="detail-item"><strong>睡眠：</strong><span>{{ popupData.sleep_score || '--' }}</span></p>
                        <p class="detail-item"><strong>血氧：</strong><span>{{ popupData.blood_oxygen || '--' }}</span></p>
                    </div>
                    <div class="grid-row">
                        <p class="detail-item"><strong>步数：</strong><span>{{ popupData.step_count || '--' }}</span></p>
                    </div>
                </div>
            </div>
            <!-- Vehicle Details -->
            <div v-else-if="popupData.vehicle_code">
                <div class="popup-header">
                    <span>车辆详情</span>
                    <span class="close-btn-popup" @click="closePopup">×</span>
                </div>
                <div class="popup-body">
                    <p><strong>车辆名称：</strong><span>{{ popupData.vehicle_name || '--' }}</span></p>
                    <p><strong>车牌号：</strong><span>{{ popupData.plate_number || '--' }}</span></p>
                    <p><strong>所属部门：</strong><span>{{ popupData.belong_dept || '--' }}</span></p>
                    <p><strong>驾驶员：</strong><span>{{ popupData.driver_name || '--' }}</span></p>
                    <p><strong>电话：</strong><span>{{ popupData.driver_phone || '--' }}</span></p>
                    <p><strong>车辆类型：</strong><span>{{ popupData.dict_name || '--' }}</span></p>
                </div>
            </div>
        </div>
    </div>
</template>
<script>
import UUID from 'uuid/v4';
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-ui.vue';
import SsCesiumYingjiPlotDataPanel from './ss-cesium-yingji-plot-data-panel.vue';
import axios from 'axios';
import {
    fetchAmapDriving,
    parsePathDataToPoints,
    PLAN_SPEED_FACTOR
} from './amapRouteSimulation.js';

/**
 * 区域内过滤点位、推演轨迹上的图标统一像素尺寸，避免不同 PNG 尺寸导致视觉大小不一
 * （与同目录其它 yingji 图层中 Billboard 常用 32 对齐）
 */
const PLOTBAR_POINT_ICON_SIZE = Object.freeze([32, 32]);

/**
 * 鼠标漫游组件
 */
export default {
    name: 'ss-cesium-yingji-plotbar',
    components: { SsCesiumYingjiPlotDataPanel },
    extends: Base,
    data () {
        let buttons = [
            { label: '标记区域', key: 'polygon' },
            { label: '点位测距', key: 'distance' },
            { label: '清除测距', key: 'clear_distance' },
            { label: '放大比例', key: 'zoomIn' },
            { label: '缩小比例', key: 'zoomOut' }
        ];
        return {
            buttons,
            selectedButton: '',
            measure: null,
            internalVisible: false,
            plot: null,
            isAreaSelected: false,
            filterCaseData: [],
            filterPersonData: [],
            filterHubData: [],
            filterTeamData: [],
            filterVehicleData: [],
            filterThingsData: [],
            thingsAllData: [],
            dict: {},
            popupVisible: false,
            popupData: {},
            popupPosition: { x: 0, y: 0 },
            hubMaterials: [],
            isLoadingMaterials: false,
            isSidebarVisible: false,
            activeCaseData: null,
            measureLayer: null,
            /** 右侧调度面板选中项，用于地图点位实化/虚化 */
            _dispatchSelection: {
                selectedPersons: [],
                selectedThings: [],
                selectedVehicles: []
            },
            simulationSpeedMultiplier: 5,
            simulationRunning: false,
            simulationPaused: false,
            _simTrackController: null,
            _simHiddenOverlays: [],
            _simTotalTracks: 0,
            _simFinishedCount: 0,
            /** 高德路径规划缓存：key=origin|dest|strategy */
            _amapDrivingCache: new Map(),
            planSpeedFactor: PLAN_SPEED_FACTOR,
            /** 推演：左侧过程时间线 { id, kind, text } */
            simulationTimeline: [],
            _simTimelineSeq: 0,
            /** 推演动画开始时刻（用于「预计抵达时刻」= 此刻 + 高德路径 duration） */
            _simScenarioEpochMs: 0,
            /** tc.play() 时刻，用于计算耗时（秒） */
            _simPlayStartedAt: 0,
            /** 推演抵达：定时器兜底（避免 Track 回调 isLast 在多轨下只触发一次） */
            _simArrivalTimers: []
        };
    },
    props: {
        show: {
            type: [Boolean, String],
            default: true
        },
        caseAllData: {
            type: Array,
            default: () => []
        },
        personAllData: {
            type: Array,
            default: () => []
        },
        hubAllData: {
            type: Array,
            default: () => []
        },
        teamAllData: {
            type: Array,
            default: () => []
        },
        vehicleAllData: {
            type: Array,
            default: () => []
        }
    },
    watch: {
        show: {
            handler (val) {
                this.internalVisible = (val === true || val === 'true');
            },
            immediate: true
        },
        internalVisible (val) {
            this.$emit('update:show', val);
        },
        isSidebarVisible (val) {
            this.$nextTick(() => {
                if (!val) {
                    this._dispatchSelection = {
                        selectedPersons: [],
                        selectedThings: [],
                        selectedVehicles: []
                    };
                }
                this.applyDispatchBillboardStyles();
            });
        }
    },
    computed: {
        filteredButtons () {
            if (this.isAreaSelected) {
                return this.buttons.filter(b => b.key !== 'polygon');
            }
            return this.buttons;
        },
        showSimProcessDock () {
            return this.simulationRunning || (this.simulationTimeline && this.simulationTimeline.length > 0);
        }
    },
    created () {
        this._simArrivedKeys = new Set();
    },
    async mounted () {
        await this.$nextTick();
        this.fetchDict();
        this.fetchThingsAllData();
        this.init();
    },
    beforeDestroy () {
        this.remove();
    },
    methods: {
        _sleep (ms) {
            return new Promise(resolve => setTimeout(resolve, ms));
        },

        _makeAmapCacheKey (origin, dest, strategy) {
            return `${origin[0]},${origin[1]}|${dest[0]},${dest[1]}|${strategy || '0'}`;
        },

        _clearSimArrivalTimers () {
            (this._simArrivalTimers || []).forEach(id => {
                clearTimeout(id);
            });
            this._simArrivalTimers = [];
        },

        _formatArrivalClock (date) {
            const d = date instanceof Date ? date : new Date(date);
            const pad = n => String(n).padStart(2, '0');
            return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
        },

        /**
         * 推演任务在界面/事件中的展示名（仓库：物资A，B，C；其它：原 label）
         */
        _simTaskSummaryText (task) {
            if (task && task.thingsNames && task.thingsNames.length) {
                return `物资${task.thingsNames.join('，')}`;
            }
            return (task && task.label) ? task.label : '资源';
        },

        /** 高德路径 duration（秒）的展示，用于「实际处置可能的路径耗时」 */
        _formatHumanDuration (sec) {
            const s = Math.max(0, Number(sec) || 0);
            if (s < 60) return `${Math.round(s)}秒`;
            const m = Math.floor(s / 60);
            const r = Math.round(s % 60);
            return r ? `${m}分${r}秒` : `${m}分`;
        },

        _pushSimTimeline (kind, text) {
            this._simTimelineSeq += 1;
            this.simulationTimeline.push({
                id: `sim-${this._simTimelineSeq}-${Date.now()}`,
                kind,
                text
            });
            this.$nextTick(() => {
                const el = this.$refs.simProcessBody;
                if (el && typeof el.scrollTop === 'number') {
                    el.scrollTop = el.scrollHeight;
                }
            });
        },

        /**
         * 初始化
         */
        async init () {
            let dcViewer = await this.waitDcViewer();
            if (!dcViewer) throw new Error('未获取到DC地图对象');

            const DC = this.$dc;

            // 添加图层
            let layerId = UUID();
            let layer = new DC.VectorLayer(layerId);

            dcViewer.addLayer(layer);
            this.layerObject = layer;
            this.layerReady = true;

            // 绑定图层点击事件
            layer.on(DC.MouseEventType.CLICK, this.handleLayerClick);

            /**
             * @event ready 图层初始化完成事件
             */
            this.$emit('ready', layer);
        },
        /**
         * 移除图层
         */
        async remove () {
            let dcViewer = this.getDcViewer();

            this.stopSimulation();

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

            if (type === 'cancel') {
                if (this.measure) this.measure.deactivate();
                this.stopSimulation();
                layer.clear(); // 恢复清除图层的操作
                this.isAreaSelected = false;
                this.isSidebarVisible = false;
                this._dispatchSelection = {
                    selectedPersons: [],
                    selectedThings: [],
                    selectedVehicles: []
                };
                this.restoreAllOverlays();
                /**
                 * @event cancel 退出事件
                 */
                this.$emit('cancel');
                return;
            }

            if (type === 'clear_distance') {
                if (this.measure) {
                    this.measure.deactivate();
                }
                if (this.measureLayer) {
                    this.measureLayer.clear();
                }
                return;
            }

            // 点位测距
            if (type === 'distance') {
                const Cesium = window.Cesium || DC.Cesium || (dcViewer.Cesium) || (window.DC && window.DC.Cesium);
                this.measure = new DC.Measure(dcViewer);
                this.measure.distance({
                    style: {
                        label: {
                            font: '18px sans-serif',
                            fillColor: DC.Color.YELLOW,
                            style: Cesium ? Cesium.LabelStyle.FILL_AND_OUTLINE : 2,
                            outlineWidth: 2,
                            verticalOrigin: Cesium ? Cesium.VerticalOrigin.BOTTOM : 1,
                            pixelOffset: Cesium ? new Cesium.Cartesian2(0, -9) : { x: 0, y: -9 }
                        },
                        clampToGround: true
                    },
                    onDrawStop: (layer) => {
                        this.measureLayer = layer;
                    }
                });
                return;
            }
            // 放大比例
            if (type === 'zoomIn') {
                const viewer = dcViewer.delegate || dcViewer.viewer || dcViewer;
                if (viewer && viewer.camera) {
                    // 获取当前相机高度，动态调整缩放步长，体验更平滑
                    const height = viewer.camera.positionCartographic.height;
                    viewer.camera.zoomIn(height * 0.3);
                }
                return;
            }

            // 缩小比例
            if (type === 'zoomOut') {
                const viewer = dcViewer.delegate || dcViewer.viewer || dcViewer;
                if (viewer && viewer.camera) {
                    const height = viewer.camera.positionCartographic.height;
                    viewer.camera.zoomOut(height * 0.3);
                }
                return;
            }

            // 绘制
            this.plot = new DC.Plot(dcViewer, {});
            this.plot.draw(type, overlay => {
                if (!overlay) return;
                layer.addOverlay(overlay);
                this.isAreaSelected = true;
                /**
                 * @event finish 标记区域完成事件
                 */
                const positions = overlay.positions.map(p => [p.lng, p.lat]);
                const rings = [[...positions, positions[0]]]; // 闭合环
                this.$emit('finish', { rings, overlay });

                // Base path for icons, assuming they are in public/ss-biz-yingji/icons/
                const iconBasePath = '/ss-biz-yingji/icons/';

                this._filterAndDrawPoints(this.caseAllData, iconBasePath + 'focus.png', 'filtered-case-points', 'filterCaseData', rings, layer, null);
                this._filterAndDrawPoints(this.personAllData, iconBasePath + 'person.png', 'filtered-person-points', 'filterPersonData', rings, layer, 'person');
                this._filterAndDrawPoints(this.hubAllData, iconBasePath + 'things.png', 'filtered-hub-points', 'filterHubData', rings, layer, 'hub');
                // this._filterAndDrawPoints(this.teamAllData, iconBasePath + 'team.png', 'filtered-team-points', 'filterTeamData', rings, layer, 'team');
                this._filterAndDrawPoints(this.thingsAllData, iconBasePath + 'things.png', 'filtered-things-points', 'filterThingsData', rings, layer, null);
                this._filterAndDrawPoints(this.vehicleAllData, iconBasePath + 'vehicle.png', 'filtered-vehicle-points', 'filterVehicleData', rings, layer, 'vehicle');
                /** 框选内仅 1 个应急事件时直接打开右侧处置列表（多事件仍通过点选 +「事件处置」） */
                if (this.filterCaseData && this.filterCaseData.length === 1) {
                    this._openDispatchSidebar(this.filterCaseData[0]);
                }
                overlay.on(DC.MouseEventType.RIGHT_CLICK, async e => {
                    // 延迟500毫秒，避免与click事件冲突
                    await new Promise(resolve => setTimeout(resolve, 200));
                    let properties = overlay.attr || {};
                    this.$contextmenu({
                        items: [
                            { label: properties.name || '标绘', disabled: true, divided: true },
                            { label: '编辑',
                                onClick: () => {
                                    this.plot.edit(overlay);
                                } },
                            { label: '删除',
                                onClick: () => {
                                    overlay.remove();
                                    this.isAreaSelected = false;
                                } }
                        ],
                        x: e.windowPosition.x,
                        y: e.windowPosition.y,
                        zIndex: 100,
                        minWidth: 120
                    });
                });
            });
        },
        _filterAndDrawPoints (data, iconPath, eventName, dataPropName, rings, layer, dispatchKind) {
            const DC = this.$dc;
            const filteredPoints = data.filter(point => {
                if (!point.lng || !point.lat) return false;
                return this._isPointInPolygon([point.lng, point.lat], rings[0]);
            });

            if (dataPropName) {
                this[dataPropName] = filteredPoints;
            }

            this.$emit(eventName, filteredPoints);
            if (dataPropName !== 'filterThingsData') {
                filteredPoints.forEach(point => {
                    const billboard = new DC.Billboard([point.lng, point.lat], iconPath);
                    const style = {
                        scale: 1,
                        disableDepthTestDistance: Number.POSITIVE_INFINITY
                    };
                    if (dispatchKind) {
                        let id;
                        if (dispatchKind === 'person') id = point.person_id;
                        else if (dispatchKind === 'hub') id = point.hub_id;
                        else if (dispatchKind === 'vehicle') id = point.vehicle_code;
                        if (id != null && id !== '') {
                            billboard._dispatchKey = `${dispatchKind}:${String(id)}`;
                        }
                    }
                    billboard.setStyle(style);
                    billboard.size = [PLOTBAR_POINT_ICON_SIZE[0], PLOTBAR_POINT_ICON_SIZE[1]];
                    billboard.attr = point;
                    if (eventName === 'filtered-case-points') {
                        billboard.case_id = point.case_code;
                    }
                    layer.addOverlay(billboard);
                });
            }
        },

        _billboardColorWithAlpha (alpha) {
            const DC = this.$dc;
            if (DC.Color && DC.Color.WHITE && typeof DC.Color.WHITE.withAlpha === 'function') {
                return DC.Color.WHITE.withAlpha(alpha);
            }
            const Cesium = window.Cesium || (DC && DC.Cesium);
            if (Cesium && Cesium.Color && Cesium.Color.WHITE) {
                return Cesium.Color.WHITE.withAlpha(alpha);
            }
            return null;
        },

        /**
         * 事件处置侧栏打开时：未在表格中选中的调度类点位（人员/仓库/车辆）半透明；
         * 选中行对应地图点位恢复不透明。
         */
        applyDispatchBillboardStyles () {
            const dispatchMode = this.isSidebarVisible && this.activeCaseData;
            const DC = this.$dc;
            const faded = this._billboardColorWithAlpha(0.38);
            const solid = this._billboardColorWithAlpha(1);
            const selectedKeys = new Set();
            if (dispatchMode && this._dispatchSelection) {
                const s = this._dispatchSelection;
                (s.selectedPersons || []).forEach(p => {
                    if (p && p.person_id != null && p.person_id !== '') {
                        selectedKeys.add(`person:${String(p.person_id)}`);
                    }
                });
                (s.selectedThings || []).forEach(t => {
                    if (t && t.hub_id != null && t.hub_id !== '') {
                        selectedKeys.add(`hub:${String(t.hub_id)}`);
                    }
                });
                (s.selectedVehicles || []).forEach(v => {
                    if (v && v.vehicle_code != null && v.vehicle_code !== '') {
                        selectedKeys.add(`vehicle:${String(v.vehicle_code)}`);
                    }
                });
            }
            if (!this.layerObject) return;
            this.layerObject.eachOverlay(overlay => {
                if (!overlay._dispatchKey) return;
                const useFade = dispatchMode && !selectedKeys.has(overlay._dispatchKey);
                const color = useFade ? faded : solid;
                const base = {
                    scale: 1,
                    disableDepthTestDistance: Number.POSITIVE_INFINITY
                };
                if (color) {
                    base.color = color;
                }
                overlay.setStyle(base);
                overlay.size = [PLOTBAR_POINT_ICON_SIZE[0], PLOTBAR_POINT_ICON_SIZE[1]];
            });
        },

        onDispatchSelectionChange (payload) {
            this._dispatchSelection = payload || {
                selectedPersons: [],
                selectedThings: [],
                selectedVehicles: []
            };
            this.applyDispatchBillboardStyles();
        },

        _isPointInPolygon (point, vs) {
            // ray-casting algorithm based on
            // https://wrf.ecse.rpi.edu/Research/Short_Notes/pnpoly.html
            const x = point[0];
            const y = point[1];

            let inside = false;
            for (let i = 0, j = vs.length - 1; i < vs.length; j = i++) {
                const xi = vs[i][0];
                const yi = vs[i][1];
                const xj = vs[j][0];
                const yj = vs[j][1];

                const intersect = ((yi > y) !== (yj > y)) &&
                    (x < (xj - xi) * (y - yi) / (yj - yi) + xi);
                if (intersect) {
                    inside = !inside;
                }
            }
            return inside;
        },
        _getCasePopupContent (attr) {
            const getDictValue = (type, code) => {
                return (this.dict[type] && this.dict[type][code]) || code || '--';
            };
            return `
                <div style="width: 300px; font-size: 14px;">
                    <p><strong>事件类型：</strong><span>${getDictValue('case_type', attr.case_type)}</span></p>
                    <p><strong>事件时间：</strong><span>${attr.case_time || '--'}</span></p>
                    <p><strong>管辖单位：</strong><span>${attr.dept_name || '--'}</span></p>
                    <p><strong>事件级别：</strong><span>${getDictValue('case_level', attr.case_level)}</span></p>
                    <p><strong>事件状态：</strong><span>${getDictValue('case_status', attr.case_status)}</span></p>
                    <p><strong>报告人：</strong><span>${attr.reporter_name || '--'}</span></p>
                    <p><strong>联系电话：</strong><span>${attr.reporter_phone || '--'}</span></p>
                    <p><strong>地址：</strong><span>${attr.case_location || '--'}</span></p>
                    <p><strong>报告内容：</strong><span>${attr.case_detail || '--'}</span></p>
                </div>
            `;
        },
        handleLayerClick (e) {
            if (!e || !e.overlay || !e.overlay.attr) {
                this.closePopup();
                return;
            }
            const attr = e.overlay.attr;
            if (attr._simulationMarker) {
                this.closePopup();
                return;
            }
            // Check if it's a case, team, hub or person point and show popup accordingly
            if (attr.case_code || attr.team_code || attr.hub_id || attr.person_id || attr.vehicle_code) {
                this.popupData = attr;
                this.popupPosition = {
                    x: e.windowPosition.x + 20,
                    y: e.windowPosition.y - 120 // Adjust y-offset for better visibility
                };
                this.popupVisible = true;

                // If it's a hub, fetch its materials
                if (attr.hub_id) {
                    this.fetchHubMaterials(attr.hub_id);
                }
            } else {
                this.closePopup();
            }
        },
        closePopup () {
            this.popupVisible = false;
            this.popupData = {};
            this.hubMaterials = []; // Close and clear materials
        },
        /**
         * 打开右侧事件处置面板（可来自弹窗点「事件处置」，或框选后仅单事件自动进入）
         * @param {Object} caseRecord 事件点位数据，须含 case_code 等与弹窗 popupData 一致字段
         */
        async _openDispatchSidebar (caseRecord) {
            if (!caseRecord) return;
            if (caseRecord.case_code == null || caseRecord.case_code === '') return;
            this.activeCaseData = { ...caseRecord };
            this._dispatchSelection = {
                selectedPersons: [],
                selectedThings: [],
                selectedVehicles: []
            };
            this.isSidebarVisible = true;
            this.toggleOtherCaseOverlays(false);
            this.closePopup();
            await this.$nextTick();
            this.applyDispatchBillboardStyles();
        },

        async openSidebar () {
            await this._openDispatchSidebar(this.popupData);
        },
        async fetchHubMaterials (hubId) {
            if (!hubId) return;
            this.isLoadingMaterials = true;
            this.hubMaterials = [];
            try {
                const response = await axios.get(`/ss-data-api/QPROXY?__name__=yingji_hub_material&hub_id=${hubId}`);
                if (response.data && response.data.err === 0 && Array.isArray(response.data.data)) {
                    this.hubMaterials = response.data.data;
                } else {
                    console.error('Failed to fetch hub materials:', response.data.msg);
                }
            } catch (error) {
                console.error('Error fetching hub materials:', error);
            } finally {
                this.isLoadingMaterials = false;
            }
        },
        async fetchThingsAllData () {
            try {
                const response = await axios.get('/ss-data-api/QPROXY?__name__=yingji_get_all_things');
                if (response.data && response.data.err === 0 && Array.isArray(response.data.data)) {
                    this.thingsAllData = response.data.data;
                } else {
                    console.error('Failed to fetch all things:', response.data.msg);
                }
            } catch (error) {
                console.error('Error fetching all things:', error);
            }
        },
        async fetchDict () {
            try {
                const response = await axios.get('/ss-data-api/QPROXY?__name__=yingji_base_dict_all');
                if (response.data && response.data.err === 0 && Array.isArray(response.data.data)) {
                    const processedDict = {};
                    for (const item of response.data.data) {
                        if (!processedDict[item.dict_type]) {
                            processedDict[item.dict_type] = {};
                        }
                        processedDict[item.dict_type][item.dict_code] = item.dict_name;
                    }
                    this.dict = processedDict;
                } else {
                    console.error('Failed to fetch or process data dictionary:', response.data.msg);
                }
            } catch (error) {
                console.error('Error fetching data dictionary:', error);
            }
        },
        toggleOtherCaseOverlays (show) {
            if (!this.layerObject || !this.activeCaseData) return;
            const activeCaseId = this.activeCaseData.case_code;
            this.layerObject.eachOverlay(overlay => {
                if (overlay.case_id && overlay.case_id !== activeCaseId) {
                    overlay.show = show;
                }
            });
        },
        restoreAllOverlays () {
            if (!this.layerObject) return;
            this.layerObject.eachOverlay(overlay => {
                if (overlay.case_id) {
                    overlay.show = true;
                }
            });
        },

        onStartSimulation (payload) {
            this.runRouteSimulation(payload);
        },

        _buildSimulationTasks (payload) {
            const tasks = [];
            const destLng = Number(payload.activeCaseData.lng);
            const destLat = Number(payload.activeCaseData.lat);
            const dest = [destLng, destLat];
            const iconBase = '/ss-biz-yingji/icons/';

            (payload.selectedPersons || []).forEach(p => {
                if (!p || p.person_id == null) return;
                const olng = Number(p.lng);
                const olat = Number(p.lat);
                if (!olng || !olat) return;
                tasks.push({
                    dispatchKey: `person:${String(p.person_id)}`,
                    label: p.person_name || '人员',
                    origin: [olng, olat],
                    dest,
                    icon: iconBase + 'person.png'
                });
            });

            const hubOrder = [];
            const hubMap = new Map();
            (payload.selectedThings || []).forEach(t => {
                if (!t || t.hub_id == null) return;
                const hid = String(t.hub_id);
                const nm = (t.things_name && String(t.things_name).trim()) || '物资';
                if (!hubMap.has(hid)) {
                    hubMap.set(hid, { lng: t.lng, lat: t.lat, names: [] });
                    hubOrder.push(hid);
                }
                const g = hubMap.get(hid);
                if (!g.names.includes(nm)) {
                    g.names.push(nm);
                }
            });
            hubOrder.forEach(hid => {
                const g = hubMap.get(hid);
                const olng = Number(g.lng);
                const olat = Number(g.lat);
                if (!olng || !olat) return;
                tasks.push({
                    dispatchKey: `hub:${hid}`,
                    label: g.names[0] || '物资',
                    thingsNames: g.names.slice(),
                    origin: [olng, olat],
                    dest,
                    icon: iconBase + 'things.png'
                });
            });

            (payload.selectedVehicles || []).forEach(v => {
                if (!v || v.vehicle_code == null) return;
                const olng = Number(v.lng);
                const olat = Number(v.lat);
                if (!olng || !olat) return;
                tasks.push({
                    dispatchKey: `vehicle:${String(v.vehicle_code)}`,
                    label: v.vehicle_name || '车辆',
                    origin: [olng, olat],
                    dest,
                    icon: iconBase + 'vehicle.png'
                });
            });

            return { tasks, dest };
        },

        _hideStaticForSimulation (dispatchKeys) {
            this._simHiddenOverlays = [];
            if (!this.layerObject || !dispatchKeys || !dispatchKeys.size) return;
            this.layerObject.eachOverlay(overlay => {
                if (overlay._dispatchKey && dispatchKeys.has(overlay._dispatchKey)) {
                    overlay.show = false;
                    this._simHiddenOverlays.push(overlay);
                }
            });
        },

        _restoreStaticAfterSimulation () {
            (this._simHiddenOverlays || []).forEach(o => {
                if (o) o.show = true;
            });
            this._simHiddenOverlays = [];
        },

        toggleSimulationPause () {
            if (!this.simulationRunning || !this._simTrackController) return;
            if (!this.simulationPaused) {
                this.simulationPaused = true;
                this._simTrackController.pause();
            } else {
                this.simulationPaused = false;
                this._simTrackController.restore();
            }
        },

        stopSimulation () {
            this._clearSimArrivalTimers();
            if (this._simArrivedKeys) {
                this._simArrivedKeys.clear();
            }
            if (this._simTrackController) {
                try { this._simTrackController.clear(); } catch (e) { /* ignore */ }
                this._simTrackController = null;
            }
            this.simulationRunning = false;
            this.simulationPaused = false;
            this._simTotalTracks = 0;
            this._simFinishedCount = 0;
            this.simulationTimeline = [];
            this._simTimelineSeq = 0;
            this._simScenarioEpochMs = 0;
            this._simPlayStartedAt = 0;
            this._restoreStaticAfterSimulation();
        },

        /**
         * Track 途经点回调：仅终点 isLast 为 true 时记一次抵达（与定时器兜底二选一，Set 去重）
         */
        _onResourceTrackArrived (task, position, isLast) {
            if (!isLast) return;
            this._recordResourceArrival(task, position, 'track-callback');
        },

        /**
         * 按本条轨迹的推演时长兜底：避免 DC 多轨下 isLast 只触发一次导致后续资源无回调
         */
        _onSimArrivalFallback (task, source) {
            this._recordResourceArrival(task, null, source);
        },

        _recordResourceArrival (task, position, source) {
            const key = task && task.dispatchKey;
            if (!key || !this._simArrivedKeys || this._simArrivedKeys.has(key)) return;
            this._simArrivedKeys.add(key);

            const summary = this._simTaskSummaryText(task);
            const planSec = Math.max(0, Number(task && task.apiDurationSeconds) || 0);
            const durText = this._formatHumanDuration(planSec);
            const t0 = this._simScenarioEpochMs || Date.now();
            const eta = new Date(t0 + planSec * 1000);
            const etaStr = this._formatArrivalClock(eta);
            const line = `${summary} 已抵达事件点。路径耗时 ${durText}（高德导航）；以推演开始为基准的抵达时刻 ${etaStr}`;

            this._pushSimTimeline('arrival', line);

            const payload = {
                label: summary,
                task,
                position,
                /** 展示用「预计抵达时刻」：推演开始时刻 + 高德路径 duration */
                arrivalTime: etaStr,
                /** 高德驾车路径预计耗时（秒），与推演调速倍率无关 */
                elapsedSeconds: planSec,
                line,
                source
            };
            this.$emit('simulation-resource-arrived', payload);

            this._simFinishedCount++;

            if (this._simFinishedCount >= this._simTotalTracks) {
                this._pushSimTimeline('done', '推演结束：全部资源已抵达，等待现场处置人员反馈事件处置情况（耗时与时刻均依据高德路径预计，动画倍率仅影响演示速度）。');
                this.$nextTick(() => {
                    this.simulationRunning = false;
                    if (this.$message) {
                        this.$message.success('推演已结束，资源已抵达事件点');
                    }
                });
            }
        },

        async runRouteSimulation (payload) {
            if (!payload || !payload.activeCaseData) {
                if (this.$message) this.$message.warning('缺少事件数据');
                return;
            }
            const destLng = Number(payload.activeCaseData.lng);
            const destLat = Number(payload.activeCaseData.lat);
            if (!destLng || !destLat) {
                if (this.$message) this.$message.warning('事件坐标无效');
                return;
            }

            const { tasks } = this._buildSimulationTasks(payload);
            if (!tasks.length) {
                if (this.$message) this.$message.warning('没有可用的起点坐标');
                return;
            }

            const MAX = 20;
            const slice = tasks.slice(0, MAX);
            if (tasks.length > MAX && this.$message) {
                this.$message.warning(`最多同时推演 ${MAX} 条路线，已截取前 ${MAX} 条`);
            }

            const dcViewer = await this.waitDcViewer();
            const DC = this.$dc;
            if (!DC || !dcViewer) {
                if (this.$message) this.$message.error('地图未就绪');
                return;
            }

            this.stopSimulation();

            const loading = this.$loading ? this.$loading({
                lock: true,
                text: '正在请求高德路线…',
                spinner: 'el-icon-loading',
                background: 'rgba(0,0,0,0.35)'
            }) : null;

            const dispatchKeys = new Set(slice.map(t => t.dispatchKey));
            this._hideStaticForSimulation(dispatchKeys);

            const errors = [];
            let trackCount = 0;
            /** 在 tc.play() 之后再注册定时器，避免早于推演基准时刻触发且与动画不同步 */
            const pendingArrivalTimers = [];

            try {
                const tc = new DC.TrackController(dcViewer);
                this._pushSimTimeline('info', '正在从高德获取路线并生成轨迹…');
                const k = Math.max(0.05, Number(this.simulationSpeedMultiplier) || 1);
                const strategy = '0';
                const requestIntervalMs = 500;
                const concurrency = 2;

                // QPS 限流处理：每 500ms 并发 2 个请求（批处理）
                for (let start = 0; start < slice.length; start += concurrency) {
                    const batch = slice.slice(start, start + concurrency);

                    const batchResults = await Promise.all(batch.map(async (t) => {
                        try {
                            const cacheKey = this._makeAmapCacheKey(t.origin, t.dest, strategy);
                            if (this._amapDrivingCache && this._amapDrivingCache.has(cacheKey)) {
                                return { t, res: this._amapDrivingCache.get(cacheKey) };
                            }
                            const res = await fetchAmapDriving(axios, t.origin, t.dest, strategy);
                            if (this._amapDrivingCache) {
                                this._amapDrivingCache.set(cacheKey, res);
                            }
                            return { t, res };
                        } catch (e) {
                            return { t, res: { ok: false, info: e.message || '请求异常' } };
                        }
                    }));

                    for (const { t, res } of batchResults) {
                        try {
                            if (!res.ok || !res.pathData) {
                                errors.push(`${this._simTaskSummaryText(t)}: ${res.info || '路线失败'}`);
                                continue;
                            }
                            const pathData = res.pathData;
                            const points = parsePathDataToPoints(pathData);
                            if (points.length < 2) {
                                errors.push(`${this._simTaskSummaryText(t)}: 路线点过少`);
                                continue;
                            }

                            const positionsStr = pathData.steps.map(step => step.polyline).join(';');
                            const apiDuration = Number(pathData.duration) || 60;
                            t.apiDurationSeconds = Math.max(0, apiDuration);
                            const simDuration = Math.max(apiDuration / (PLAN_SPEED_FACTOR * k), 2);

                            this._pushSimTimeline(
                                'route',
                                `${this._simTaskSummaryText(t)} 路线已就绪，预计路径耗时 ${this._formatHumanDuration(t.apiDurationSeconds)}（高德导航）`
                            );

                            const track = new DC.Track(positionsStr, simDuration, (position, isLast) => {
                                this._onResourceTrackArrived(t, position, isLast);
                            }, {
                                clampToGround: true,
                                interpolationType: 'Linear',
                                interpolationDegree: 1
                            });

                            track.setBillboard(t.icon, {
                                scale: 1,
                                size: [PLOTBAR_POINT_ICON_SIZE[0], PLOTBAR_POINT_ICON_SIZE[1]],
                                disableDepthTestDistance: Number.POSITIVE_INFINITY
                            });

                            let lineColor;
                            if (DC.Color && DC.Color.fromCssColorString) {
                                lineColor = DC.Color.fromCssColorString('#FFAA00').withAlpha(0.88);
                            }
                            track.setPath(true, {
                                width: 4,
                                material: lineColor || undefined,
                                clampToGround: true
                            });

                            tc.addTrack(track);
                            trackCount++;
                            pendingArrivalTimers.push({ t, simDuration });
                        } catch (itemErr) {
                            console.error(itemErr);
                            errors.push(`${this._simTaskSummaryText(t)}: ${itemErr.message || '创建轨迹失败'}`);
                        }
                    }

                    // 批间隔：最后一批不必等待
                    if (start + concurrency < slice.length) {
                        await this._sleep(requestIntervalMs);
                    }
                }

                if (!trackCount) {
                    this._restoreStaticAfterSimulation();
                    this.simulationTimeline = [];
                    this._simTimelineSeq = 0;
                    this._pushSimTimeline('error', errors.length ? errors.join('；') : '未获取到有效路线');
                    if (this.$message) {
                        this.$message.error(errors.length ? errors.join('；') : '未获取到有效路线');
                    }
                    return;
                }
                if (errors.length && this.$message) {
                    this.$message.warning(`部分路线失败：${errors.join('；')}`);
                }

                this._simTrackController = tc;
                this._simTotalTracks = trackCount;
                this._simFinishedCount = 0;
                this.simulationPaused = false;
                this.simulationRunning = true;
                this._simScenarioEpochMs = Date.now();
                this._simPlayStartedAt = performance.now();
                this._pushSimTimeline(
                    'start',
                    `推演动画开始（${trackCount} 条路线）。「预计路径耗时」为高德导航；调速 ${k.toFixed(1)}× 与基准×${this.planSpeedFactor} 仅影响演示快慢。`
                );
                tc.play();
                pendingArrivalTimers.forEach(({ t, simDuration }) => {
                    const delayMs = Math.max(simDuration * 1000 + 400, 800);
                    this._simArrivalTimers.push(
                        window.setTimeout(() => {
                            this._onSimArrivalFallback(t, 'duration-timer');
                        }, delayMs)
                    );
                });
            } catch (e) {
                console.error(e);
                this.stopSimulation();
                if (this.$message) this.$message.error(e.message || '推演启动失败');
            } finally {
                if (loading) loading.close();
            }
        }
    }
};
</script>
<style>
    .ss-cesium-yingji-plotbar{
        position:fixed;
        bottom: 225px;
        left: 475px;
        z-index: 99999;
        pointer-events: none;
    }
    /* 根据子元素来决定当前图层是否需要清除事件响应,避免影响底层地图点击事件 */
    .ss-layer-cmeta-vue2:has(>.ss-layer-wrapper>.placeholder-ss-cesium-yingji-plotbar){
        pointer-events: none!important;
    }
    .simulation-toolbar {
        pointer-events: auto;
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        gap: 8px;
        margin-top: 8px;
        background: rgba(13, 33, 62, 0.85);
        padding: 8px 12px;
        border-radius: 4px;
        border: 1px solid rgba(0, 161, 255, 0.35);
        max-width: 520px;
    }
    .simulation-toolbar .sim-label {
        color: #00ffff;
        font-size: 13px;
        white-space: nowrap;
    }
    .simulation-toolbar .sim-slider {
        width: 180px;
        margin: 0 4px;
    }
    .simulation-toolbar .sim-hint {
        color: rgba(255, 255, 255, 0.75);
        font-size: 12px;
        max-width: 220px;
        line-height: 1.3;
    }
    .basic-toolbar{
        pointer-events: auto;
        display: flex;
        background: rgba(13, 33, 62, 0.8);
        padding: 10px;
        border-radius: 4px;
        border: 1px solid rgba(0, 161, 255, 0.3);
        box-shadow: 0 0 15px rgba(0, 161, 255, 0.2);
    }
    .basic-toolbar button {
        background: transparent;
        border: 1px solid rgba(0, 161, 255, 0.5);
        color: #fff;
        padding: 6px 12px;
        margin-right: 8px;
        cursor: pointer;
        font-size: 14px;
        border-radius: 2px;
        transition: all 0.3s;
        outline: none;
    }
    .basic-toolbar button:last-child {
        margin-right: 0;
    }
    .basic-toolbar button:hover {
        background: rgba(0, 161, 255, 0.2);
        box-shadow: 0 0 8px rgba(0, 161, 255, 0.4);
        border-color: #00ffff;
        color: #00ffff;
    }
    .basic-toolbar button.selected {
        background: rgba(0, 161, 255, 0.4);
        border-color: #00ffff;
        color: #00ffff;
        box-shadow: 0 0 10px rgba(0, 161, 255, 0.5);
    }
    .basic-toolbar .close-btn {
        margin-left: 8px;
        margin-right: 0;
        border-color: rgba(255, 73, 73, 0.5);
        color: rgba(255, 255, 255, 0.8);
        font-size: 18px;
        font-weight: bold;
        line-height: 1;
        padding: 4px 10px;
    }
    .basic-toolbar .close-btn:hover {
        background: rgba(255, 73, 73, 0.2);
        border-color: #ff4949;
        color: #ff4949;
        box-shadow: 0 0 8px rgba(255, 73, 73, 0.4);
    }

    .plotbar-popup {
        position: fixed;
        width: 320px;
        background: rgba(13, 33, 62, 0.9);
        border: 1px solid #00bcff;
        border-radius: 4px;
        color: #fff;
        z-index: 10001;
        pointer-events: auto;
        box-shadow: 0 0 15px rgba(0, 188, 255, 0.3);
        font-size: 14px;
    }
    .plotbar-popup .popup-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 8px 12px;
        background: rgba(0, 188, 255, 0.2);
        border-bottom: 1px solid #00bcff;
        font-weight: bold;
    }
    .plotbar-popup .close-btn-popup {
        cursor: pointer;
        font-size: 18px;
        color: #ccc;
    }
    .plotbar-popup .close-btn-popup:hover {
        color: #fff;
    }
    .plotbar-popup .popup-body {
        padding: 12px;
    }
    .plotbar-popup .popup-body p {
        margin: 0 0 8px 0;
        line-height: 1.6;
        display: flex;
        align-items: flex-start;
    }
    .plotbar-popup .popup-body p:last-child {
        margin-bottom: 0;
    }
    .plotbar-popup .popup-body strong {
        color: #00bcff;
        margin-right: 5px;
        width: 80px;
        text-align: right;
        flex-shrink: 0;
    }
    .plotbar-popup .popup-body span {
        flex-grow: 1;
        text-align: left;
        word-break: break-all;
    }
    .popup-footer {
        padding: 10px 12px;
        border-top: 1px solid rgba(0, 188, 255, 0.2);
        text-align: center;
    }
    .action-btn {
        background: #007bff;
        color: white;
        border: none;
        padding: 8px 15px;
        border-radius: 3px;
        cursor: pointer;
        transition: background 0.3s;
    }
    .action-btn:hover {
        background: #0056b3;
    }
    .detail-section-header {
        background-color: rgba(0, 188, 255, 0.1);
        color: #00bcff;
        padding: 4px 8px;
        margin: 12px 0 8px 0;
        border-left: 3px solid #00bcff;
        font-size: 14px;
    }
    .grid-row {
        display: flex;
        width: 100%;
    }
    .detail-item {
        flex: 1 1 50%; /* Each item takes up 50% of the row */
        display: flex;
        align-items: flex-start;
        padding-right: 10px; /* Add some space between items */
    }
    .detail-item strong {
        width: 50px; /* Shorter width for grid items */
        text-align: right;
        flex-shrink: 0;
        color: #00bcff;
        margin-right: 5px;
    }
    .detail-item span {
        flex-grow: 1;
        text-align: left;
        word-break: break-all;
    }
    .popup-divider {
        border: none;
        border-top: 1px solid rgba(0, 188, 255, 0.2);
        margin: 12px 0;
    }
    .loading-text, .no-data-text {
        text-align: center;
        color: #888;
        padding: 10px 0;
    }
    .materials-table-container {
        max-height: 150px;
        overflow-y: auto;
        margin-top: 8px;
    }
    .materials-table {
        width: 100%;
        border-collapse: collapse;
        text-align: center;
    }
    .materials-table th, .materials-table td {
        border: 1px solid rgba(0, 188, 255, 0.2);
        padding: 6px;
    }
    .materials-table th {
        background: rgba(0, 188, 255, 0.1);
        font-weight: normal;
    }
    /* 滚动条样式 */
    .materials-table-container::-webkit-scrollbar {
        width: 6px;
    }
    .materials-table-container::-webkit-scrollbar-thumb {
        background: rgba(0, 188, 255, 0.4);
        border-radius: 3px;
    }
    .materials-table-container::-webkit-scrollbar-track {
        background: transparent;
    }

    .sim-timeline-item.sim-timeline-info {
        color: rgba(255, 255, 255, 0.55);
        font-size: 12px;
    }
    .sim-timeline-item.sim-timeline-route {
        color: rgba(180, 235, 255, 0.95);
    }
    .sim-timeline-item.sim-timeline-start {
        color: #7dffcf;
        font-weight: 600;
    }
    .sim-timeline-item.sim-timeline-arrival {
        color: rgba(255, 255, 255, 0.95);
        border-left: 2px solid rgba(0, 255, 200, 0.55);
        padding-left: 8px;
        margin-left: 2px;
    }
    .sim-timeline-item.sim-timeline-done {
        color: rgba(200, 255, 220, 0.85);
        font-size: 12px;
    }
    .sim-timeline-item.sim-timeline-error {
        color: #ff8a8a;
    }

    /* 推演过程：左侧时间线（避让低代码平台左上菜单：顶距加大） */
    .arrival-dock {
        position: fixed;
        top: 380px;
        left: 25px;
        width: 355px;
        max-height: min(420px, calc(100vh - 400px));
        z-index: 100001;
        pointer-events: auto;
        display: flex;
        flex-direction: column;
        background: rgba(13, 33, 62, 0.94);
        border: 1px solid rgba(0, 188, 255, 0.5);
        border-radius: 4px;
        box-shadow: 0 4px 18px rgba(0, 0, 0, 0.35);
    }
    .arrival-dock-header {
        padding: 8px 12px;
        font-size: 14px;
        font-weight: bold;
        color: #00ffff;
        border-bottom: 1px solid rgba(0, 188, 255, 0.3);
        flex-shrink: 0;
    }
    .arrival-dock-body {
        padding: 8px 10px 10px;
        overflow-y: auto;
        flex: 1;
        font-size: 13px;
        line-height: 1.55;
        color: rgba(255, 255, 255, 0.92);
    }
    .arrival-dock-item {
        padding: 6px 4px;
        border-bottom: 1px solid rgba(0, 188, 255, 0.12);
        word-break: break-all;
    }
    .arrival-dock-item:last-child {
        border-bottom: none;
    }
    .arrival-dock-empty {
        color: rgba(255, 255, 255, 0.45);
        font-size: 12px;
        padding: 8px 4px;
    }
    .arrival-dock-body::-webkit-scrollbar {
        width: 6px;
    }
    .arrival-dock-body::-webkit-scrollbar-thumb {
        background: rgba(0, 188, 255, 0.35);
        border-radius: 3px;
    }
</style>
