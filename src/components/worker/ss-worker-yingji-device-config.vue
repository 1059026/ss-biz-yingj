<template>
    <section v-if="val" class="ss-worker-yingji-device-config">
        <el-form-item label="数据API" prop="dataApi" :rules="$utils.elFormRule(true)">
            <ss-prop-chooser-api :value.sync="val.dataApi" :apiUrl="`/ss-file-api/file/${projectHolder.drive}/config/api.json`"  @change="change(val)" />
        </el-form-item>
        <el-form-item label="更新API" prop="latestApi">
            <ss-prop-chooser-api :value.sync="val.latestApi" :apiUrl="`/ss-file-api/file/${projectHolder.drive}/config/api.json`"  @change="change(val)" />
        </el-form-item>
        <el-form-item label="更新间隔">
            <el-input-number controls-position="right" v-model="val.interval" style="width: 10em" @change="change(val)" /> 秒（设为0则不间隔执行）
        </el-form-item>
        <el-form-item label="更新订阅名">
            <el-input v-model="val.mqDest" style="width: 20em" @change="change(val)" /> 不填写则不订阅
        </el-form-item>
    </section>
</template>

<script>
import Base from '@ssdesk/ss-base/src/base/ss-base-worker-config.vue';
export default {
    name: 'ss-worker-yingji-device-config',
    extends: Base
};
</script>
