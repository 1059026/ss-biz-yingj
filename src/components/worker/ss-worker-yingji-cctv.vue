<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/base/ss-base-worker.vue';

export default {
    name: 'ss-worker-yingji-cctv',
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

            let { dataApi, statusApi, interval, mqDest } = this.worker;

            let apiHolder = this.apiHolder || this.$api;

            // api函数
            let dataApiFunc = this.$api.getApi(dataApi, apiHolder);
            let statusApiFunc = this.$api.getApi(statusApi, apiHolder);

            if (!dataApiFunc) throw new Error('API not found: ' + dataApi);
            let all = await dataApiFunc();

            this.projectHolder.setData('yingji_cctv_all', all);
            this.projectHolder.setData('yingji_cctv_offline', []);

            let mqBus = this.mqBus || this.$mqBus;
            if (mqBus) {
                // 接收消息
                mqBus.$on('message:' + mqDest, (message) => {
                    let detail = message.data || message.body;
                    this.handleLatest(detail);
                });
            }

            // 定时执行
            if (interval && interval > 0) {
                let intervalFunc = async () => {
                    setTimeout(intervalFunc, interval * 1000); // 先启动下次定时

                    if (!statusApiFunc) throw new Error('API not found: ' + statusApi);
                    let offline = await statusApiFunc({ status: '0' }) || [];
                    this.handleOffline(offline);
                };

                // 第一轮定时
                setTimeout(intervalFunc, interval * 1000);
            }
        },

        handleOffline (offline) {
            let all = this.projectHolder.getData('yingji_cctv_all');
            if (!all) throw new Error('yingji_cctv_all is null');

            if (!offline || offline.length === 0) return;

            // 更新离线监控列表
            this.projectHolder.setData('yingji_cctv_offline', offline);

            // 修改所有监控状态
            all.forEach(item => {
                let off = offline.find(o => o.cctv_code === item.cctv_code);
                if (off) {
                    item.cctv_status = off.cctv_status;
                } else {
                    item.cctv_status = '1'; // 在线
                }
            });
        }
    }
};
</script>
