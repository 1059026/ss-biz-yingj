<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-features.vue';

const DEFAULT_ICON = '/ss-biz-yingji/icons/key-person.png';

export default {
    name: 'ss-cesium-yingji-person',
    extends: Base,
    data () {
        let offineCodes = [];
        return { offineCodes };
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
        //show: 'showhide',
        show (val) {
            this.handleShowHide(val);
        },
        filterRing: 'updateFilterRing',
      //  filterAttrs: 'updateFilterAttrs',
       // dataSelected: 'handleDataSelected',
       // dataLatest: 'updateLatest'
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
            // this.$on('update-filter', (detail) => {
            //     if (detail && detail.overlays) {
            //         // 更新dataFiltered
            //         let data = [];
            //         detail.overlays.forEach(overlay => {
            //             if (overlay && overlay.attr) {
            //                 data.push(overlay.attr);
            //             }
            //         });
            //         this.$emit('update:dataFiltered', data);
            //     } else {
            //         // 清空dataFiltered
            //         this.$emit('update:dataFiltered', null);
            //     }
            // });
        },

        /**
         * 遍历插入每个要素
         */
        eachItem (layer, item) {
            const DC = this.$dc;
            let { lng, lat } = item;

            // 图标
            let { dictIconMap } = this;
            dictIconMap = dictIconMap || {};
            let icon =  DEFAULT_ICON;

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
        async handleShowHide (show) {
            console.log('进入显隐操作逻辑', show);
            let layer = this.layerObject;
            if (!layer) return;
            // 尝试直接控制图层显隐，如果 DC 库版本较旧或行为不一致，可能需要遍历 overlay
            layer.show = show;
        },
        /**
         * 更新最新数据
         */
        // updateLatest () {
        //     let latest = this.dataLatest;
        //     if (!latest || latest.length <= 0) return;

        //     let layer = this.layerObject;
        //     if (!layer) return;

        //     // offineCodes相关点位重置为在线
        //     let offineCodes = this.offineCodes || [];
        //     offineCodes.forEach(code => {
        //         let overlays = layer.getOverlaysByAttr('cctv_code', code);
        //         let overlay = overlays && overlays.length > 0 ? overlays[0] : null;
        //         if (overlay) {
        //             overlay.attr = overlay.attr || {};
        //             overlay.attr.cctv_status = '1'; // 重置为在线
        //             let { cctv_type, cctv_status } = overlay.attr || {};

        //             // 图标
        //             let { dictIconMap } = this;
        //             dictIconMap = dictIconMap || {};
        //             let icon = dictIconMap[`${cctv_type || 'NULL'}-${cctv_status || 'NULL'}`] || DEFAULT_ICON;
        //             overlay.icon = icon; // 重置图标
        //         }
        //     });

        //     offineCodes = []; // 清空离线点位列表
        //     latest.forEach(item => {
        //         let { cctv_code, cctv_type, cctv_status } = item;
        //         offineCodes.push(cctv_code); // 记录离线点位列表

        //         // 图标
        //         let { dictIconMap } = this;
        //         dictIconMap = dictIconMap || {};
        //         let icon = dictIconMap[`${cctv_type || 'NULL'}-${cctv_status || 'NULL'}`] || DEFAULT_ICON;

        //         // 更新已有覆盖物
        //         let overlays = layer.getOverlaysByAttr('cctv_code', cctv_code);
        //         let overlay = overlays && overlays.length > 0 ? overlays[0] : null;
        //         if (overlay) {
        //             overlay.attr = Object.assign(overlay.attr || {}, item);
        //             overlay.icon = icon;
        //         }
        //     });
        //     this.offineCodes = offineCodes; // 保存离线点位列表
        // }
    }
};
</script>
