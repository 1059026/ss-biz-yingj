<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-features.vue';

const DEFAULT_ICON = '/ss-biz-yingji/icons/case.png';

export default {
    name: 'ss-cesium-yingji-case',
    extends: Base,
    data () {
        return { };
    },
    props: {
        dataAll: {
            type: Array,
            default: null
        },
        dataLatest: {
            type: Array,
            default: null
        },
        dictIconMap: {
            type: Object,
            default: null
        },
        dataFiltered: {
            type: Array,
            default: null
        }
    },
    watch: {
        dataAll: 'reset',
        dictIconMap: 'reset',
        popupTrigger: 'reset',
        popupWidget: 'reset',
        show: 'showhide',
        filterRing: 'updateFilterRing',
        filterAttrs: 'updateFilterAttrs',
        dataSelected: 'handleDataSelected',
        dataLatest: 'updateLatest'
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
        _internal_init (layer) {
            let { dataAll } = this;
            if (dataAll) {
                dataAll.forEach(item => {
                    this.eachItem(layer, item);
                });
            }

            // 监听过滤事件
            this.$on('update-filter', (detail) => {
                if (detail && detail.overlays) {
                    // 更新dataFiltered
                    let data = [];
                    detail.overlays.forEach(overlay => {
                        if (overlay && overlay.attr) {
                            data.push(overlay.attr);
                        }
                    });
                    this.$emit('update:dataFiltered', data);
                } else {
                    // 清空dataFiltered
                    this.$emit('update:dataFiltered', null);
                }
            });
        },

        /**
         * 遍历插入每个要素
         */
        eachItem (layer, item) {
            const DC = this.$dc;
            let { case_type_top, case_level, lng, lat } = item;

            // 图标
            let { dictIconMap } = this;
            dictIconMap = dictIconMap || {};
            let icon = dictIconMap[`${case_level || 'NULL'}`] || DEFAULT_ICON;

            // 位置
            if (!lng || !lat) lng = lat = 0; // 经纬度无效时，默认放置到原点位置
            let position = [lng, lat];

            // 样式
            let style = {
                scale: 1, // 比例
                rotation: 0, // 旋转角度
                disableDepthTestDistance: 0 // 深度检测距离，用于防止剪切地形，设置为零时，将始终应用深度测试。设置为Number.POSITIVE_INFINITY时，永远不会应用深度测试。
            };

            let overlay = new DC.Billboard(position, icon); // 创建标注
            overlay.setStyle(style); // 设置样式
            overlay.attr = item; // 绑定属性信息

            // 标注加入图层
            layer.addOverlay(overlay);

            // 添加闪烁圆圈效果
            let circle = new DC.Circle(position, 500); // 半径500米
            circle.setStyle({
                material: new DC.CircleWaveMaterialProperty({
                    color: DC.Color.RED,
                    count: 3, // 圆圈数量
                    speed: 10, // 速度
                    gradient: 0.1 // 渐变系数
                })
            });
            layer.addOverlay(circle);
            
            // 处理弹窗
            this.initOverlayEvents(overlay);

            let feature = { type: 'Feature', geometry: { type: 'Point', coordinates: position }, properties: item };
            /**
             * @event feature-add 图层要素添加完成事件
             * @property {Object} feature GeoJSON要素对象
             * @property {Object} layer 图层对象
             * @property {Object} overlay 图层要素对象
             */
            this.$emit('feature-added', { feature, layer, overlay });
        },
        /**
         * 更新最新数据
         */
        updateLatest () {
            let latest = this.dataLatest;
            if (!latest || latest.length <= 0) return;

            let layer = this.layerObject;
            if (!layer) return;

            latest.forEach(item => {
                this.eachItem(layer, item);
            });
        }
    }
};
</script>
