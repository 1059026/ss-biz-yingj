export default {
    title: '公安业务：警情数据加载',
    category: 'ss-biz-yingji',
    scopes: ['project'],
    sort: 820,
    workerComponent: 'ss-worker-yingji-case-today',
    configComponent: 'ss-worker-yingji-case-today-config',
    injects: ['projectHolder', 'apiHolder']
};
