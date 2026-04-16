export { registerWorkerDef, getWorkerDefList, getWorkerDef } from '@ssdesk/ss-base/src/workers/index';

/*
 * 扫描该目录下所有.worker.js文件
 */
const requireFiles = require.context('./', true, /[\w-]+\.worker.js$/);
const SUB_LENGTH = '.worker.js'.length;

const WORKER_DEFS = {};
requireFiles.keys().map(fileName => {
    const module = requireFiles(fileName);
    const object = module.default || module;

    var name = fileName.substring(fileName.lastIndexOf('/') + 1, fileName.length - SUB_LENGTH);
    object.name = name;
    WORKER_DEFS[name] = object;
    return object;
});

export default WORKER_DEFS;
