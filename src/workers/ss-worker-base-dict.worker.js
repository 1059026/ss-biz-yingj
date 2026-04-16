export default {
    title: '基础业务：数据字典加载',
    category: 'ss-biz-yingji',
    scopes: ['project'],
    sort: 810,
    workerComponent: 'ss-worker-base-dict',
    configComponent: 'ss-worker-select-data-api-config',
    injects: ['projectHolder', 'apiHolder']
};
