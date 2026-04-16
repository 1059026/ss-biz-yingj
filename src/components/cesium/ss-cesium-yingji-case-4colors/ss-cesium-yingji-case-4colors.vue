<script>
/* eslint-disable camelcase */
// import Parent from '@ssdesk/ss-cesium-v2/src/components/geojson/ss-cesium-geojson-polygon/ss-cesium-geojson-polygon.vue';

// 从Vue组件库中找父组件
let Parent = Vue.options.components['ss-cesium-geojson-polygon'];
if (!Parent) {
    console.warn('Component[ss-cesium-geojson-polygon] not found.');
    Parent = undefined;
}

export default {
    name: 'ss-cesium-yingji-case-4colors',
    extends: Parent,
    data () {
        return { };
    },
    props: {
        dataStat: {
            type: Array,
            default: null
        },
        colorRange: {
            type: Array,
            default: () => [{ max: 10, color: '#00FF00' }, { max: 30, color: '#FFFF00' }, { max: 50, color: '#FFA500' }, { max: Number.MAX_SAFE_INTEGER, color: '#FF0000' }]
        }
    },
    watch: {
        url: 'reset',
        value: 'reset',
        wfsParams: 'reset',
        styleConfig: 'reset',
        materialConfig: 'reset',
        popupTrigger: 'reset',
        popupWidget: 'reset',
        show: 'showhide',
        dataStat: 'reset'
    },
    methods: {
        getColorFromFeature (feature, index) {
            let DC = this.$dc;
            let { dataStat } = this;

            let color = DC.Color.fromCssColorString('#000').withAlpha(0);
            if (!dataStat) {
                return color;
            }

            let properties = feature.properties || {};
            let area_code = properties['area_code'];
            if (dataStat) {
                let item = dataStat.find(d => d.area_code === area_code);
                if (item && !isNaN(item.count)) {
                    let count = item.count;
                    for (let i = 0; i < this.colorRange.length; i++) {
                        let range = this.colorRange[i];
                        if (count <= range.max) {
                            color = DC.Color.fromCssColorString(range.color).withAlpha(0.5);
                            break;
                        }
                    }
                    properties.count = count; // 将统计值写回属性，方便popup显示
                }
            }
            return color;
        }
    }
};
</script>
