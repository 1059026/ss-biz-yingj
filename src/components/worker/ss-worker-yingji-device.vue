<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/base/ss-base-worker.vue';

export default {
    name: 'ss-worker-yingji-device',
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

            let { dataApi, latestApi, interval, mqDest } = this.worker;

            let apiHolder = this.apiHolder || this.$api;

            // api函数
            let dataApiFunc = this.$api.getApi(dataApi, apiHolder);
            let latestApiFunc = this.$api.getApi(latestApi, apiHolder);

            if (!dataApiFunc) throw new Error('API not found: ' + dataApi);
            let all = await dataApiFunc();

            this.projectHolder.setData('yingji_device_all', all);
            this.projectHolder.setData('yingji_device_latest', []);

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
                let _ts = Date.now();
                let intervalFunc = async () => {
                    let str = this.$dayjs(_ts).format('YYYY-MM-DD HH:mm:ss'); // 获取当前时间字符串
                    _ts = Date.now(); // 更新时间戳
                    setTimeout(intervalFunc, interval * 1000); // 先启动下次定时

                    if (!latestApiFunc) throw new Error('API not found: ' + latestApi);
                    let latest = await latestApiFunc({ ts: str }) || [];
                    this.handleLatest(latest);
                };

                // 第一轮定时
                setTimeout(intervalFunc, interval * 1000);
            }
        },

        handleLatest (latest) {
            let all = this.projectHolder.getData('yingji_device_all');
            if (!all) throw new Error('yingji_device_all is null');

            if (!latest || latest.length === 0) return;

            // 更新离线监控列表
            this.projectHolder.setData('yingji_device_latest', latest);

            // 修改所有监控状态
            all.forEach(item => {
                let one = latest.find(o => o.device_code === item.device_code);
                if (one) {
                    Object.assign(item, one);
                }
            });
        }
    }
};
</script>
