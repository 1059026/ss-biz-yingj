import avatar from '../../avatar.svg';
import thumbnail from '../../thumbnail.png';

export default {
    title: '公安-设备点位',
    category: '3D地图-业务',
    avatar: avatar,
    thumbnail: thumbnail,
    invisible: true,
    rect: {
        width: 100,
        height: 100
    },
    props: {
        dataAll: {
            title: '设备数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        dataLatest: {
            title: '最新设备数据（绑定更新状态）',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        dictIconMap: {
            title: '图标映射',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        filterRing: {
            title: '范围过滤',
            category: '数据绑定',
            type: 'custom',
            custom: 'ss-map-prop-edit-polygon',
            default: null
        },
        filterAttrs: {
            title: '属性过滤',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        dataSelected: {
            title: '选中数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        dataFiltered: {
            title: '过滤后数据',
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
            default: 'device'
        },
        ssLayerIdField: {
            title: '图层ID字段',
            category: '组件配置',
            default: 'device_code'
        },
        show: {
            title: '是否显示图层',
            category: '组件配置',
            type: 'boolean',
            default: true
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
