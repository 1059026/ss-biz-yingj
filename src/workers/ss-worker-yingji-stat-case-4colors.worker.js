export default {
    title: '公安统计：警情四色预警数据加载',
    category: 'ss-biz-yingji',
    scopes: ['project'],
    sort: 820,
    workerComponent: 'ss-worker-yingji-stat-case-4colors',
    configComponent: 'ss-worker-select-data-api-config',
    injects: ['projectHolder', 'apiHolder']
};
