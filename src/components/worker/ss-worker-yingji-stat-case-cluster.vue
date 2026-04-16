<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/base/ss-base-worker.vue';

export default {
    name: 'ss-worker-yingji-stat-case-cluster',
    extends: Base,
    data () {
        const dataName = 'yingji_stat_case_cluster';
        const paramsName = 'yingji_stat_case_cluster_params';
        return { dataName, paramsName };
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
    async mounted () {
        // 先执行一次
        let { paramsName, projectHolder } = this;
        let datas = projectHolder ? projectHolder.layoutDatas : null;
        if (datas && paramsName && datas[paramsName] !== undefined) {
            let val = datas[paramsName];
            await this.eventHandler(val);
        }

        // 监听数据变量
        this.tryWatch();
    },
    watch: {
        layoutDatas (val) {
            this.tryWatch();
        }
    },
    methods: {
        tryWatch () {
            let { paramsName, projectHolder } = this;
            let datas = projectHolder ? projectHolder.layoutDatas : null;
            if (!datas || !paramsName) return;
            if (datas[paramsName] === undefined) {
                requestAnimationFrame(() => {
                    this.tryWatch();
                });
            } else {
                // 变量值更新事件
                this.$watch(() => datas[paramsName], (val) => {
                    this.eventHandler(val);
                });
            }
        },
        async eventHandler (detail) {
            if (!this.apiHolder || !this.projectHolder) throw new Error('apiHolder or projectHolder is null');

            let { dataName } = this;
            if (!detail) {
                this.projectHolder.setData(dataName, null);
                return;
            }

            let { dataApi } = this.worker;

            let apiHolder = this.apiHolder || this.$api;

            // api函数
            let dataApiFunc = this.$api.getApi(dataApi, apiHolder);

            if (!dataApiFunc) throw new Error('API not found: ' + dataApi);
            let params = detail || {};
            let data = await dataApiFunc(params);
            this.projectHolder.setData(dataName, data);
        }
    }
};
</script>
