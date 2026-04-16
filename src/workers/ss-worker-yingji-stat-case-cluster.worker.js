export default {
    title: '公安统计：警情聚合数据加载',
    category: 'ss-biz-yingji',
    scopes: ['project'],
    sort: 820,
    workerComponent: 'ss-worker-yingji-stat-case-cluster',
    configComponent: 'ss-worker-select-data-api-config',
    injects: ['projectHolder', 'apiHolder']
};
