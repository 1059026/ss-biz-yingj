export default {
    title: '公安业务：监控数据加载',
    category: 'ss-biz-yingji',
    scopes: ['project'],
    sort: 820,
    workerComponent: 'ss-worker-yingji-cctv',
    configComponent: 'ss-worker-yingji-cctv-config',
    injects: ['projectHolder', 'apiHolder']
};
