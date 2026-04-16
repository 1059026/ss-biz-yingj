import Vue from 'vue';

/**
 * 开发模式设置为true
 */
window.IS_DEV_MODE = true;
console.warn('window.IS_DEV_MODE = true', '开发模式设置为true');

// 注册调试文件系统
if (Vue && Vue.prototype.$vfsBus)Vue.prototype.$vfsBus.registerVfs({ type: 'ss', drive: 'dev' });
