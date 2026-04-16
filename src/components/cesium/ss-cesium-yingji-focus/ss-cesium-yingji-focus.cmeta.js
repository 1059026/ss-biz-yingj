import avatar from '../../avatar.svg';
import thumbnail from '../../thumbnail.png';

export default {
    title: '重点关注点位',
    category: '3D地图-业务',
    avatar: avatar,
    thumbnail: thumbnail,
    rect: {
        width: 100,
        height: 100
    },
    props: {
        dataAll: {
            title: '数据列表',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        dataCaseHandling: {
            title: '联动警情处置数据',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        filterAttrs: {
            title: '过滤条件',
            category: '数据绑定',
            type: 'json',
            default: null
        },
        rippleColor: {
            title: '涟漪颜色',
            category: '组件配置',
            type: 'color',
            default: '#FF0000'
        },
        radius: {
            title: '涟漪半径',
            category: '组件配置',
            type: 'number',
            default: 500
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
     * 组件属性编辑器
     */
    propsEditors: [{
        title: '组件配置',
        category: '组件配置'
    }]
};
