/*
 * 扫描该目录下所有.action.js文件
 */
const requireFiles = require.context('./', true, /[\w-]+\.action.js$/);
const SUB_LENGTH = '.action.js'.length;

const EVENT_ACTIONS = {};
requireFiles.keys().map(fileName => {
    const module = requireFiles(fileName);
    const object = module.default || module;

    var name = fileName.substring(fileName.lastIndexOf('/') + 1, fileName.length - SUB_LENGTH);
    object.name = name;
    EVENT_ACTIONS[name] = object;
    return object;
});

export default EVENT_ACTIONS;
