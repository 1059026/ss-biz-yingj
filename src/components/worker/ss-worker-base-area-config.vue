<template>
    <section v-if="val" class="ss-worker-base-area-config">
        <el-form-item label="数据API" prop="dataApi" :rules="$utils.elFormRule(true)">
            <ss-prop-chooser-api :value.sync="val.dataApi" :apiUrl="`/ss-file-api/file/${projectHolder.drive}/config/api.json`"  @change="change(val)" />
        </el-form-item>
        <el-form-item label="本区划的地理数据API" prop="geojsonApi">
            <ss-prop-chooser-api :value.sync="val.geojsonApi" :apiUrl="`/ss-file-api/file/${projectHolder.drive}/config/api.json`"  @change="change(val)" />
        </el-form-item>
        <el-form-item label="本区划下级的地理数据API" prop="districtsGeojsonApi">
            <ss-prop-chooser-api :value.sync="val.districtsGeojsonApi" :apiUrl="`/ss-file-api/file/${projectHolder.drive}/config/api.json`"  @change="change(val)" />
        </el-form-item>
        <el-form-item label="区划码">
            <el-input v-model="val.areaCode" style="width: 20em" @change="change(val)" />
        </el-form-item>
    </section>
</template>

<script>
import Base from '@ssdesk/ss-base/src/base/ss-base-worker-config.vue';
export default {
    name: 'ss-worker-base-area-config',
    extends: Base
};
</script>
