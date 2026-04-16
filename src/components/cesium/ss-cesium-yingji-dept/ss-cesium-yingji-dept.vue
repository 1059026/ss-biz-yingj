<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-features.vue';

const DEFAULT_ICON = '/ss-biz-yingji/icons/dept.png';

export default {
    name: 'ss-cesium-yingji-dept',
    extends: Base,
    data () {
        return { };
    },
    props: {
        dataAll: {
            type: Array,
            default: null
        },
        dictIconMap: {
            type: Object,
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
        dataSelected: 'handleDataSelected'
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
        },

        /**
         * 遍历插入每个要素
         */
        eachItem (layer, item) {
            const DC = this.$dc;
            let { dept_type, lng, lat } = item;

            // 图标
            let { dictIconMap } = this;
            dictIconMap = dictIconMap || {};
            let icon = dictIconMap[`${dept_type || 'NULL'}`] || DEFAULT_ICON;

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
            overlay.size = [32, 32];
            overlay.setStyle(style); // 设置样式
            overlay.attr = item; // 绑定属性信息

            // 标注加入图层
            layer.addOverlay(overlay);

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
        }
    }
};
</script>
