/*
 * 扫描该目录下所有.cmeta.js文件
 */
const requireFiles = require.context('./', true, /[\w-]+\.cmeta.js$/);
const SUB_LENGTH = '.cmeta.js'.length;

var ret = {};
requireFiles.keys().map(fileName => {
    const module = requireFiles(fileName);
    const object = module.default || module;

    var name = fileName.substring(fileName.lastIndexOf('/') + 1, fileName.length - SUB_LENGTH);
    ret[name] = object;
    return object;
});

export default ret;
