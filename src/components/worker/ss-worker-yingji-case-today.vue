<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/base/ss-base-worker.vue';

export default {
    name: 'ss-worker-yingji-case-today',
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

            let { dataApi, latestApi, statTypeTopApi, statTypeAreaApi, interval, mqDest, latestCount } = this.worker;

            let apiHolder = this.apiHolder || this.$api;

            // api函数
            let dataApiFunc = this.$api.getApi(dataApi, apiHolder);
            let latestApiFunc = this.$api.getApi(latestApi, apiHolder);
            let statTypeTopApiFunc = this.$api.getApi(statTypeTopApi, apiHolder);
            let statTypeAreaApiFunc = this.$api.getApi(statTypeAreaApi, apiHolder);

            // 加载主要数据
            if (!dataApiFunc) throw new Error('API not found: ' + dataApi);
            let all = await dataApiFunc();
            let latestList = all.slice(0, latestCount || 10);
            let followList = all.filter(item => +item.case_level === 3);

            this.projectHolder.setData('yingji_case_all', all);
            this.projectHolder.setData('yingji_case_latest_list', latestList);
            this.projectHolder.setData('yingji_case_follow_list', followList);

            if (statTypeTopApiFunc) {
                let data = await statTypeTopApiFunc();
                this.projectHolder.setData('yingji_stat_case_today_by_type_top', data);
            } else {
                console.warn('API not found: ' + statTypeTopApi);
            }

            if (statTypeAreaApiFunc) {
                let data = await statTypeAreaApiFunc();
                this.projectHolder.setData('yingji_stat_case_today_by_type_area', data);
            } else {
                console.warn('API not found: ' + statTypeAreaApi);
            }

            let mqBus = this.mqBus || this.$mqBus;
            if (mqBus) {
                // 接收消息
                mqBus.$on('message:' + mqDest, async (message) => {
                    let detail = message.data || message.body;

                    // 最新警情更新
                    this.handleLatest(detail);

                    // 按类别统计更新
                    await this.handleStatTypeTop(detail);

                    // 按区划及类别统计更新
                    await this.handleStatTypeArea(detail);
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

                    // 最新警情更新
                    this.handleLatest(latest);

                    // 按类别统计更新
                    await this.handleStatTypeTop(latest);

                    // 按区划及类别统计更新
                    await this.handleStatTypeArea(latest);
                };

                // 第一轮定时
                setTimeout(intervalFunc, interval * 1000);
            }
        },

        handleLatest (latest) {
            let all = this.projectHolder.getData('yingji_case_all');
            if (!all) throw new Error('yingji_case_all is null');
            let { latestCount } = this.worker;

            if (!latest || latest.length === 0) return;

            // 更新最新警情
            this.projectHolder.setData('yingji_case_latest', latest);

            // 合并到所有警情（不重建列表对象）
            latest.forEach(one => {
                all.push(one);
            });

            // 合并到最新警情（重建列表对象）
            let latestList = this.projectHolder.getData('yingji_case_latest_list') || [];
            latestList = latest.concat(latestList || []).slice(0, latestCount || 10);
            this.projectHolder.setData('yingji_case_latest_list', latestList);

            // 合并到关注警情（重建列表对象）
            let latestFollowList = latest.filter(item => item.flag_tracked);
            if (latestFollowList && latestFollowList.length > 0) {
                let followList = this.projectHolder.getData('yingji_case_follow_list') || [];
                followList = latestFollowList.concat(followList || []);
                this.projectHolder.setData('yingji_case_follow_list', followList);
            }
        },

        /**
         * 按类别统计更新
         */
        async handleStatTypeTop (latest) {
            let { statTypeTopApi } = this.worker;

            let apiHolder = this.apiHolder || this.$api;
            let statTypeTopApiFunc = this.$api.getApi(statTypeTopApi, apiHolder);
            if (!statTypeTopApiFunc) {
                console.warn('API not found: ' + statTypeTopApi);
            }

            let stat = this.projectHolder.getData('yingji_stat_case_today_by_type_top');
            if (!stat || stat.length === 0) {
                // 初始加载
                let stat = await statTypeTopApiFunc();
                this.projectHolder.setData('yingji_stat_case_today_by_type_top', stat);
            } else {
                stat = [...stat];
                // 增量更新
                latest && latest.forEach(item => {
                    let one = stat.find(s => s.case_type_top === item.case_type_top);
                    if (one) {
                        one.value = (one.count || 0) + 1;
                    }
                });
                this.projectHolder.setData('yingji_stat_case_today_by_type_top', stat);
            }
        },

        /**
         * 按区划及类别统计更新
         */
        async handleStatTypeArea (latest) {
            let { statTypeAreaApi } = this.worker;
            let apiHolder = this.apiHolder || this.$api;
            let statTypeAreaApiFunc = this.$api.getApi(statTypeAreaApi, apiHolder);

            if (statTypeAreaApiFunc) {
                let data = await statTypeAreaApiFunc();
                this.projectHolder.setData('yingji_stat_case_today_by_type_area', data);
            } else {
                console.warn('API not found: ' + statTypeAreaApi);
            }
        }
    }
};
</script>
