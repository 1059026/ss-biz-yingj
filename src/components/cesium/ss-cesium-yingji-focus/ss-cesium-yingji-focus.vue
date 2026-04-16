<script>
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-dc-features.vue';

/**
 * 重点关注点位组件（带涟漪效果）
 */
export default {
    name: 'ss-cesium-yingji-focus',
    extends: Base,
    props: {
        // GeoJSON数据或对象数组
        dataAll: {
            type: Array,
            default: () => []
        },
        // 涟漪颜色
        rippleColor: {
            type: String,
            default: '#FF0000'
        },
        // 涟漪半径
        radius: {
            type: Number,
            default: 2000
        },
        // 警情处置数据（用于联动控制涟漪显隐）
        dataCaseHandling: {
            type: Object,
            default: null
        },
        /**
         * 过滤属性对象
         * { "key": "value" }
         */
        filterAttrs: {
            type: Object,
            default: null
        }
    },
    watch: {
        dataAll: {
            handler: 'reset',
            deep: true
        },
        dataCaseHandling: {
            handler: 'updateRipples',
            deep: true
        },
        filterAttrs: {
            handler: 'updateFilterAttrs',
            deep: true
        },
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
            // 绘制点位
            this.drawPoints(layer);
        },

        /**
         * 绘制点位和涟漪
         */
        drawPoints (layer) {
            if (!layer) return;

            // 数据容错处理：确保dataAll是数组
            let data = this.dataAll;
            if (!data) return;
            if (typeof data === 'string') {
                try {
                    data = JSON.parse(data);
                } catch (e) {
                    // console.error('Data parsing failed:', e);
                    return;
                }
            }
            if (!Array.isArray(data)) return;

            const DC = this.$dc;
            layer.clear(); // 绘制前先清除

            // 存储涟漪对象以便后续控制
            this.rippleOverlays = [];

            data.forEach(item => {
                // 1. 获取属性
                let props = item.properties || item;
                // 2. 获取坐标 (兼容 GeoJSON coordinates 和 直接的 lng/lat 属性)
                let lng, lat;
                if (item.geometry && Array.isArray(item.geometry.coordinates)) {
                    [lng, lat] = item.geometry.coordinates;
                } else {
                    lng = Number(props.lng);
                    lat = Number(props.lat);
                }

                // 3. 校验坐标有效性
                if (!lng || !lat || isNaN(lng) || isNaN(lat)) return;
                let position = [lng, lat];

                // 4. 添加图标点位 (带跳动动画)
                let iconUrl = '/ss-biz-yingji/icons/focus.png';
                let billboard = new DC.Billboard(position, iconUrl);
                // 定义回调属性实现上下跳动
                // let startHeight = 0; // 基础高度
                let jumpHeight = 5; // 跳动幅度(米) - 调低
                let jumpSpeed = 3; // 跳动速度

                billboard.setStyle({
                    scale: 1,
                    disableDepthTestDistance: Number.POSITIVE_INFINITY, // 确保图标始终在最上层
                    pixelOffset: new DC.CallbackProperty((time) => {
                        // 利用正弦函数实现平滑的上下跳动
                        // time 是 JulianDate 对象
                        // 尝试多种方式获取秒数，兼容不同版本
                        let seconds;
                        // 方式1: 尝试直接访问 secondsOfDay 属性 (Cesium JulianDate 实例通常有此属性)
                        if (time && typeof time.secondsOfDay !== 'undefined') {
                            seconds = time.secondsOfDay;
                        } else {
                            // 方式2: 尝试调用 toString 并解析，或者 使用 performance.now() 作为降级方案
                            // 由于 CallbackProperty 会由渲染循环持续调用，我们可以直接用 performance.now() 来驱动动画
                            // 这样甚至更平滑，且不依赖 Cesium 的时间系统
                            seconds = performance.now() / 1000;
                        }

                        let offset = Math.sin(seconds * jumpSpeed) * jumpHeight;
                        // 这里使用的是像素偏移，正值为向下，负值为向上
                        return new DC.Cartesian2(0, -Math.abs(offset * 2));
                    }, false)
                });

                billboard.attr = props;
                layer.addOverlay(billboard);

                // 处理弹窗
                this.initOverlayEvents(billboard);

                // 5. 添加醒目的波纹扩散效果 (CircleWave)
                try {
                    let circle = new DC.Circle(position, this.radius);
                    // 调整颜色透明度，使其更柔和
                    let baseColor = DC.Color.fromCssColorString(this.rippleColor);
                    let softColor = baseColor.withAlpha(0.6); // 降低不透明度

                    circle.setStyle({
                        material: new DC.CircleWaveMaterialProperty({
                            color: softColor,
                            count: 2, // 减少数量，使单个波纹更清晰
                            speed: 5, // 适中的速度
                            gradient: 0.2 // 减小渐变系数，使过渡更长更柔和
                        })
                    });
                    circle.attr = props;
                    layer.addOverlay(circle);

                    // 将涟漪对象存入数组
                    this.rippleOverlays.push(circle);
                } catch (e) {
                    // console.error('Error adding ripple circle:', e);
                }
            });

            // 初始检查：如果已经有 dataCaseHandling，则隐藏涟漪
            this.updateRipples();
        },

        /**
         * 更新涟漪显隐状态
         */
        updateRipples () {
            if (!this.rippleOverlays || !this.layerObject) return;

            // 如果有 dataCaseHandling 数据，则隐藏涟漪；否则显示
            const shouldHide = !!this.dataCaseHandling;

            this.rippleOverlays.forEach(overlay => {
                overlay.show = !shouldHide;
            });
        }
    }
};
</script>
