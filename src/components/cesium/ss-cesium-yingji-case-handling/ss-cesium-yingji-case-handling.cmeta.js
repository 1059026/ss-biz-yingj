import avatar from '../../avatar.svg';
import thumbnail from '../../thumbnail.png';

export default {
    title: '公安-当前处置警情',
    category: '3D地图-业务',
    avatar: avatar,
    thumbnail: thumbnail,
    invisible: true,
    rect: {
        width: 100,
        height: 100
    },
    props: {
        dataCaseHandling: {
            title: '处置警情数据',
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
        mapRefname: {
            title: '地图组件标识',
            category: '组件配置',
            type: 'custom',
            custom: 'ss-map-prop-select-map-refname',
            default: 'map'
        },
        show: {
            title: '是否显示图层',
            category: '组件配置',
            type: 'boolean',
            default: true
        },
        circleRadius: {
            title: '防控圈半径（米），逗号分隔',
            category: '组件配置',
            default: '100,200,500'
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
        { eventName: 'update-filter', title: '图层过滤完成事件' },
        { eventName: 'control-circle-added', title: '防控圈添加事件' }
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
