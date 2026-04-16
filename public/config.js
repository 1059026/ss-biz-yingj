// 服务配置
window.SYSTEM_CONFIGS = {
    systemName: 'ss-service',
    systemTitle: '开发调试环境',
    systemIcon: '',
    systemDrive: 'public',

    FLAG_DISABLE_LOGIN: false, // 是否禁用登录
    FLAG_DISABLE_TITLE: false, // 是否禁用标题
    FLAG_DISABLE_SSDESK: false, // 是否禁用视窗
    FLAG_FOR_SSDESK: false, // 是否视窗内置版本
    FLAG_FEATURE_TEMPLATE: true, // 是否启用模板库
    FLAG_FEATURE_SHARE: true, // 是否启用共享库
    FLAG_FEATURE_LAB: true, // 是否启用实验特性
    FLAG_FEATURE_MAP: true, // 是否启用地图功能
    FLAG_FEATURE_THREE: false, // 是否启用三维场景功能
    FLAG_FEATURE_AMIS: false, // 是否启用爱速搭功能
    FLAG_FEATURE_HUMAN: false, // 是否启用数字人功能
    FLAG_FEATURE_AI: false, // 是否启用AI功能
    FLAG_FEATURE_GIT: false, // 是否启用版本管理功能

    FLAG_DISABLE_PLATFORM: false, // 是否禁用云秀
    FLAG_DISABLE_PLATFORM_EDIT: false, // 是否禁用云秀编辑
    FLAG_DISABLE_PLATFORM_SHARE: false, // 是否禁用云秀分享

    AXIOS_BASE_URL: '/ss-platformserver',
    AXIOS_BASE_URL2: '/ss-ssvizaserver',
    SSDATA_BASE_URL: '/ss-data-api',
    GEOSERVER_BASE_URL: '/ss-geo-api'
};

window.g = window.SYSTEM_CONFIGS;
window.document.title = window.SYSTEM_CONFIGS.systemTitle;
