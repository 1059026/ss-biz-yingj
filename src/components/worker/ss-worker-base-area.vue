<script>
/* eslint-disable camelcase */
import Base from '@ssdesk/ss-base/src/base/ss-base-worker.vue';
import { dataToGeojson } from './worker-utils';

export default {
    name: 'ss-worker-base-area',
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

            let { dataApi, geojsonApi, districtsGeojsonApi, areaCode } = this.worker;

            let apiHolder = this.apiHolder || this.$api;

            // api函数
            let dataApiFunc = this.$api.getApi(dataApi, apiHolder);
            let geojsonApiFunc = this.$api.getApi(geojsonApi, apiHolder);
            let districtsGeojsonApiFunc = this.$api.getApi(districtsGeojsonApi, apiHolder);

            if (!dataApiFunc) throw new Error('API not found: ' + dataApi);
            let all = await dataApiFunc();

            this.projectHolder.setData('base_area_all', all);

            if (areaCode) {
                if (geojsonApiFunc) {
                    let data = await geojsonApiFunc({ code: areaCode });
                    let geojson = this.dataToGeojson(data, 'geometry');
                    this.projectHolder.setData('base_area_geojson', geojson);
                }
                if (districtsGeojsonApiFunc) {
                    let data = await districtsGeojsonApiFunc({ code: areaCode });
                    let geojson = this.dataToGeojson(data, 'geometry');
                    this.projectHolder.setData('base_area_districts_geojson', geojson);
                }
            }
        },

        dataToGeojson: dataToGeojson
    }
};
</script>
