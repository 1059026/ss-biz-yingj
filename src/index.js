import cmetaRegisterForVue2Native from '@ssdesk/ss-base/src/utils/cmetaRegisterForVue2Native';
import ThirdParty from './third-party'; // 引用本工程的插件（第三方组件库等）
import Components from './components'; // 引用本工程的组件库
import cmetaConfig from './cmeta';
import actions from './actions'; // 引用本工程的事件处理库
import workers from './workers';
import datasJSON from './constants/datas.json';

const install = (Vue, options) => {
    // 安装插件
    Vue.use(ThirdParty);

    // 处理组件库
    for (let name of Object.keys(Components)) {
        Vue.component(Components[name]['name'], Components[name]);
    }

    // 注册事件处理方法
    if (window.Vue && window.Vue.prototype.$eventActions) {
        for (let key in actions) {
            window.Vue.prototype.$eventActions.registerEventAction(key, actions[key]);
        }
    }

    // 注册事件处理方法
    if (window.Vue && window.Vue.prototype.$workerDefs) {
        for (let key in workers) {
            window.Vue.prototype.$workerDefs.registerWorkerDef(key, workers[key]);
        }
    }
};

/**
 * 注册到ss-platform
 * @param {*} Vue
 * @param {*} options
 */
const registerPlugin = (Vue, props) => {
    // 组件注册为customElement，并获取组件元数据列表
    const TAG_PREFIX = ''; // 组件标签前缀
    let cmetaList = cmetaRegisterForVue2Native(cmetaConfig, TAG_PREFIX, Vue);

    // 组件元数据放入props，传回主应用
    if (props.cmetaList && cmetaList) {
        cmetaList.forEach((item) => {
            item.appName = (props.metadata ? props.metadata.name : props.name);
            props.cmetaList.push(item);
        });
    }

    // 数据变量定义放入props，传回主应用
    if (props.datasFromQiankun && datasJSON) {
        datasJSON.datas && datasJSON.datas.forEach((item) => {
            item.appName = (props.metadata ? props.metadata.name : props.name);
            props.datasFromQiankun.push(item);
        });
    }

    // 微前端的上下文路径
    if (props.metadata) {
        // eslint-disable-next-line camelcase
        props.metadata.base = __webpack_public_path__;
    }
};

export default {
    install,
    registerPlugin
};
