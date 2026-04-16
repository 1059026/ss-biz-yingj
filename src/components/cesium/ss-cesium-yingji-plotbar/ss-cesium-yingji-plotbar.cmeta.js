import avatar from '../../avatar.svg';
import thumbnail from '../../thumbnail.png';

export default {
    title: '指挥调度-标绘',
    category: '3D地图-业务',
    avatar: avatar,
    thumbnail: thumbnail,
   //  invisible: false,
    rect: {
        width: 1920,
        height: 1080
    },
    props: {
        caseAllData: {
            title: '应急事件全点位数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        personAllData: {
            title: '人员全点位数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        hubAllData: {
            title: '物资装备全点位数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        teamAllData: {
            title: '队伍全点位数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        vehicleAllData: {
            title: '车辆全点位数据',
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
            default: 'unit'
        },
        ssLayerIdField: {
            title: '图层ID字段',
            category: '组件配置',
            default: 'unit_code'
        },
        show: {
            title: '是否显示图层',
            category: '组件配置',
            type: 'boolean',
            default: false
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
        }
    },

    /**
     * 事件
     */
    events: [
        { eventName: 'ready', title: '图层初始化完成事件' },
        { eventName: 'finish', title: '多边形区域绘制完成事件' },
        { eventName: 'cancel', title: '退出多边形区域处置事件' },
        { eventName: 'feature-added', title: '图层要素添加事件' },
        { eventName: 'feature-click', title: '图层要素点击事件' },
        { eventName: 'feature-popup-close', title: '图层要素弹窗关闭事件' },
        { eventName: 'update-filter', title: '图层过滤完成事件' },
        { eventName: 'simulation-resource-arrived', title: '推演中单个资源抵达事件点' }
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
