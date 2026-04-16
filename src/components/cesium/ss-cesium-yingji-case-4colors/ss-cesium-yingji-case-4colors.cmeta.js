import avatar from '../../avatar.svg';
import thumbnail from '../../thumbnail.png';

export default {
    title: '公安-警情四色预警',
    category: '3D地图-业务',
    avatar: avatar,
    thumbnail: thumbnail,
    invisible: true,
    rect: {
        width: 100,
        height: 100
    },
    props: {
        dataStat: {
            title: '统计数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        mapRefname: {
            title: '地图组件标识',
            category: '组件配置',
            type: 'custom',
            custom: 'ss-map-prop-select-map-refname',
            default: 'map'
        },
        ssLayerCode: {
            title: '图层标识',
            category: '组件配置',
            default: 'case-4colors'
        },
        show: {
            title: '是否显示图层',
            category: '组件配置',
            type: 'boolean',
            default: true
        },
        url: {
            title: '数据URL',
            category: '组件配置',
            type: 'custom',
            custom: 'ss-map-prop-geojson-url',
            default: ''
        },
        wfsParams: {
            title: '地理服务参数',
            category: '组件配置',
            type: 'custom',
            custom: 'ss-map-prop-wfs-params',
            default: null
        },
        value: {
            title: 'GEOJSON数据',
            category: '组件配置',
            type: 'custom',
            custom: 'ss-map-prop-edit-geojson',
            default: null
        },
        popupTrigger: {
            title: '弹出框触发方式',
            category: '组件配置',
            type: 'select',
            options: [{ label: '不显示（默认）', value: null }, { label: '点击', value: 'popup' }],
            default: ''
        },
        popupWidget: {
            title: '弹出框关联面板',
            category: '组件配置',
            type: 'chooser-file-url',
            default: ''
        },
        colorRange: {
            title: '颜色范围配置',
            category: '组件配置',
            type: 'json',
            default: [{ max: 10, color: '#00FF00' }, { max: 30, color: '#FFFF00' }, { max: 50, color: '#FFA500' }, { max: Number.MAX_SAFE_INTEGER, color: '#FF0000' }]
        },
        styleConfig: {
            title: '几何体样式',
            category: '样式配置',
            type: 'custom',
            custom: 'ss-cesium-prop-dc-style-polygon',
            default: {
                'height': 1, // 高度
                'heightReference': undefined, // 高度参照，undefined: 不设置，0：位置无参照，位置是绝对的，1：位置固定在地形上 2：位置高度是指地形上方的高度。
                'extrudedHeight': undefined, // 拉升高度
                'stRotation': 0, // 旋转角度
                'fill': true, // 是否用提供的材料填充多边形。
                'material': { red: 1, green: 1, blue: 1, alpha: 1 }, // 材质
                'outline': true, // 是否显示边框
                'outlineColor': { red: 1, green: 1, blue: 1, alpha: 1 }, // 边框颜色
                'outlineWidth': 5, // 边框宽度
                'closeTop': true, // 顶面是否闭合
                'closeBottom': true, // 底面是否闭合
                'shadows': 0, // 阴影类型，0：禁用、1：启用 、2：投射、3：接受
                'distanceDisplayCondition': {
                    'near': 0, // 最近距离
                    'far': Number.MAX_VALUE // 最远距离
                }, // 根据距离设置可见
                'classificationType': 2, // 分类 是否影响地形，3D切片或同时影响这两者。0:地形、1:3D切片、2：两者
                'zIndex': 0 // 层级
            }
        },
        materialConfig: {
            title: '材质样式',
            category: '样式配置',
            type: 'custom',
            custom: 'ss-cesium-prop-dc-material',
            customProps: { presets: 'PRESETS_POLYGON_MATERIALS' },
            default: null
        }
    },

    /**
     * 事件
     */
    events: [
        { eventName: 'ready', title: '图层初始化完成事件' },
        { eventName: 'feature-added', title: '图层要素添加事件' },
        { eventName: 'feature-click', title: '图层要素点击事件' },
        { eventName: 'feature-popup-close', title: '图层要素弹窗关闭事件' },
        { eventName: 'update-filter', title: '图层过滤完成事件' }
    ],

    /**
     * 组件属性编辑器
     */
    propsEditors: [{
        title: '组件配置',
        category: '组件配置'
    }],

    /**
     * 外框属性编辑器
     */
    wrapperEditors: []
};
