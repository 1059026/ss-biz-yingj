export default {
    title: '基础业务：重点单位加载',
    category: 'ss-biz-yingji',
    scopes: ['project'],
    sort: 810,
    workerComponent: 'ss-worker-base-unit',
    configComponent: 'ss-worker-select-data-api-config',
    injects: ['projectHolder', 'apiHolder']
};
