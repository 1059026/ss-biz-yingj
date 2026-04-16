<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/base/ss-base-worker.vue';

export default {
    name: 'ss-worker-base-dict',
    extends: Base,
    data () {
        return { };
    },
    props: {
        /**
         * API持有对象
         */
        apiHolder: {
            type: Object,
            default: null
        },

        /**
         * 工程对象
         */
        projectHolder: {
            type: Object,
            default: null
        }
    },
    mounted () {
        // 初始化时触发一次
        this.exec();
    },
    methods: {
        async exec () {
            if (!this.apiHolder || !this.projectHolder) throw new Error('apiHolder or projectHolder is null');

            let { dataApi } = this.worker;

            let apiHolder = this.apiHolder || this.$api;

            // api函数
            let dataApiFunc = this.$api.getApi(dataApi, apiHolder);

            if (!dataApiFunc) throw new Error('API not found: ' + dataApi);
            let list = await dataApiFunc();
            let map = {};
            list && list.forEach((item) => {
                let { dict_type, dict_code, dict_name } = item;
                let typeMap = map[dict_type] || {};
                typeMap[dict_code] = dict_name;
                map[dict_type] = typeMap;
            });

            this.projectHolder.setData('base_dict_all', list);
            this.projectHolder.setData('base_dict_tree', map);
        }
    }
};
</script>
