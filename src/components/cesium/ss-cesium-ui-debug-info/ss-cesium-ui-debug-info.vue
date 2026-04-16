<template>
    <div class="ss-cesium-ui-debug-info" :style="{ backgroundColor: bgColor || 'transparent' }">
        <el-tabs v-model="activeTab" style="height: 100%; width: 100%;">
            <el-tab-pane label="相机信息" name="cameraInfo">
                <el-form :model="cameraInfo" label-width="6em" label-position="right" size="mini">
                    <el-form-item label="经度">
                        <el-input :value="cameraInfo.lng" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="纬度">
                        <el-input :value="cameraInfo.lat" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="高度">
                        <el-input :value="cameraInfo.alt" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="航向">
                        <el-input :value="cameraInfo.heading" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="俯仰">
                        <el-input :value="cameraInfo.pitch" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="翻滚">
                        <el-input :value="cameraInfo.roll" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="位置数组">
                        <el-input :value="`[${cameraInfo.lng}, ${cameraInfo.lat}, ${cameraInfo.alt}]`" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="方向数组">
                        <el-input :value="`[${cameraInfo.heading}, ${cameraInfo.pitch}, ${cameraInfo.roll}]`" :readonly="true" style="width: 90%" />
                    </el-form-item>
                </el-form>
            </el-tab-pane>
            <el-tab-pane label="点击信息" name="clickInfo">
                <el-form :model="clickInfo" label-width="6em" label-position="right" size="mini">
                    <el-form-item label="经度">
                        <el-input :value="clickInfo.lng" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="纬度">
                        <el-input :value="clickInfo.lat" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="高度">
                        <el-input :value="clickInfo.alt" :readonly="true" style="width: 90%" />
                    </el-form-item>
                    <el-form-item label="位置数组">
                        <el-input :value="`[${clickInfo.lng}, ${clickInfo.lat}, ${clickInfo.alt}]`" :readonly="true" style="width: 90%" />
                    </el-form-item>
                </el-form>
            </el-tab-pane>
        </el-tabs>
    </div>
</template>
<script>
import Base from '@ssdesk/ss-base/src/map/ss-cesium-base-ui.vue';


/**
 * 鼠标漫游组件
 */
export default {
    name: 'ss-cesium-ui-debug-info',
    extends: Base,
    data () {
        let activeTab = 'cameraInfo';
        let cameraInfo = {
            lng: 0,
            lat: 0,
            alt: 0,
            heading: 0,
            pitch: 0,
            roll: 0
        };
        let clickInfo = {
            lng: 0,
            lat: 0,
            alt: 0
        };
        return { activeTab, cameraInfo, clickInfo };
    },
    props: {
        bgColor: {
            type: String,
            default: null
        }
    },
    watch: {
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
            let viewer = await this.waitViewer();
            if (!viewer) throw new Error('未获取到地图对象');

            const Cesium = this.$cesium;
            const DC = this.$dc;

            let { heading } = this;
            const scene = viewer.scene;
            this.currentHeading = heading;

            // 监听scene，获取相机变化
            this.unlistenFromPostRender = scene.postRender.addEventListener(() => {
                const { camera } = viewer;
                let { position, heading, pitch, roll } = camera;
                let cameraInfo = DC.T.transformCartesianToWGS84(position);
                cameraInfo.heading = Cesium.Math.toDegrees(heading);
                cameraInfo.pitch = Cesium.Math.toDegrees(pitch);
                cameraInfo.roll = Cesium.Math.toDegrees(roll);
                this.cameraInfo = cameraInfo;
            });

            // 监听鼠标点击
            viewer.screenSpaceEventHandler.setInputAction((movement) => {
                alert("鼠标点击事件")
                console.log(movement)
                let cartesian = viewer.camera.pickEllipsoid(movement.position, scene.globe.ellipsoid);
                if (cartesian) {
                    let clickInfo = DC.T.transformCartesianToWGS84(cartesian);
                    this.clickInfo = clickInfo;
                }
            }, Cesium.ScreenSpaceEventType.LEFT_CLICK);
        },

        /**
         * 移除图层
         */
        async remove () {
            // 解绑事件
            if (this.unlistenFromPostRender) {
                this.unlistenFromPostRender();
                this.unlistenFromPostRender = null;
            }
            this.layerReady = false;
        }
    }
};
</script>

<style lang="scss" scoped>
.ss-cesium-ui-debug-info {
    position: relative;
    width: 100%;
    height: 100%;
    overflow: hidden;
    border-radius: 1em;
    text-align: left;
    .el-form {
        .el-form-item {
            margin-bottom: unset;
        }
    }
    .el-input {
        &::v-deep {
            .el-input__inner {
                background-color: transparent;
                border: none;
                box-shadow: none;
                padding: 0;
                height: auto;
                line-height: normal;
            }
        }
    }
}
</style>
