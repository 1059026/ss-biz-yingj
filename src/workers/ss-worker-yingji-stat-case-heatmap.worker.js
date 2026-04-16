export default {
    title: '公安统计：警情热力数据加载',
    category: 'ss-biz-yingji',
    scopes: ['project'],
    sort: 820,
    workerComponent: 'ss-worker-yingji-stat-case-heatmap',
    configComponent: 'ss-worker-select-data-api-config',
    injects: ['projectHolder', 'apiHolder']
};
