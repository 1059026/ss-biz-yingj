<template>
    <section v-if="val" class="ss-worker-yingji-select-data-api">
        <el-form-item label="数据API" prop="dataApi" :rules="$utils.elFormRule(true)">
            <ss-prop-chooser-api :value.sync="val.dataApi" :apiUrl="`/ss-file-api/file/${projectHolder.drive}/config/api.json`"  @change="change(val)" />
        </el-form-item>
    </section>
</template>

<script>
import Base from '@ssdesk/ss-base/src/base/ss-base-worker-config.vue';
export default {
    name: 'ss-worker-select-data-api-config',
    extends: Base
};
</script>
