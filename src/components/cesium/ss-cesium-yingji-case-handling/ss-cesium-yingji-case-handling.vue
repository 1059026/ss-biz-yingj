<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-features.vue';

const DEFAULT_ICON = '/ss-biz-yingji/icons/case-handling.png';

export default {
    name: 'ss-cesium-yingji-case-handling',
    extends: Base,
    data () {
        return { };
    },
    props: {
        dataCaseHandling: {
            type: Object,
            default: null
        },
        dictIconMap: {
            type: Object,
            default: null
        },
        circleRadius: {
            type: String,
            default: '500,1000,2000'
        }
    },
    watch: {
        dataCaseHandling: 'reset',
        dictIconMap: 'reset',
        circleRadius: 'reset',
        circleStyleConfig: 'reset',
        show: 'showhide'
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
            let { dataCaseHandling, circleRadius } = this;

            // 添加警情标注
            if (dataCaseHandling) {
                this.handleCaseHandling(layer, dataCaseHandling);
            }

            // 添加防控圈动画
            if (dataCaseHandling && circleRadius) {
                this.handleControlCircle(layer, dataCaseHandling);
            }
        },

        handleCaseHandling (layer, item) {
            let { lng, lat } = item;
            if (!lng || !lat) return;

            const DC = this.$dc;
            const dcViewer = this.getDcViewer();

            let icon = DEFAULT_ICON;
            let position = [+lng, +lat];
            let style = {
                scale: 2, // 比例
                rotation: 0, // 旋转角度
                disableDepthTestDistance: 0 // 深度检测距离，用于防止剪切地形，设置为零时，将始终应用深度测试。设置为Number.POSITIVE_INFINITY时，永远不会应用深度测试。
            };

            let overlay = new DC.Billboard(position, icon); // 创建标注
            overlay.setStyle(style); // 设置样式
            overlay.attr = item; // 绑定属性信息

            // 标注加入图层
            layer.addOverlay(overlay);

            let feature = { type: 'Feature', geometry: { type: 'Point', coordinates: position }, properties: item };
            /**
             * @event feature-add 图层要素添加完成事件
             * @property {Object} feature GeoJSON要素对象
             * @property {Object} layer 图层对象
             * @property {Object} overlay 图层要素对象
             */
            this.$emit('feature-added', { feature, layer, overlay });

            this.$nextTick(() => {
                let position = [overlay.position.lng, overlay.position.lat, 10000, 0, -90, 0];
                dcViewer.flyToPosition(position, null, 1); // 飞行到选中位置
            });

            // 关闭要素弹窗，清除选中数据
            this.$on('feature-popup-close', ({ feature, layer, overlay }) => {
                // 关闭弹窗时，清除选中数据
                this.$emit('update:dataCaseHandling', null);
            });
        },

        handleControlCircle (layer, item) {
            let { lng, lat } = item;
            if (!lng || !lat) return;

            const DC = this.$dc;

            let { circleRadius } = this;
            if (circleRadius) {
                let position = [+lng, +lat];
                let radiusArr = circleRadius.split(',').map(i => Number(i)).filter(i => !isNaN(i) && i > 0);
                let rings = [];
                radiusArr.forEach((radius, idx) => {
                    let style = {
                        'fill': true, // 是否用提供的材料填充多边形。
                        'material': DC.Color.RED.withAlpha(0.1), // 材质
                        'outline': true, // 是否显示边框
                        'outlineColor': DC.Color.RED.withAlpha(0.8), // 边框颜色
                        'outlineWidth': 5 // 边框宽度
                    };
                    // 判断几何类型
                    let circle = new DC.Circle(position, radius);
                    circle.setStyle(style);
                    layer.addOverlay(circle);

                    let ring = DC.GeoTools.sector(position, radius, 0, 360); // 圆转范围圈
                    rings.push(ring);
                });

                let feature = { type: 'Feature', geometry: { type: 'Point', coordinates: position }, properties: item };
                this.$emit('control-circle-added', { feature, position, radiusArr, rings });
            }
        }
    }
};
</script>
