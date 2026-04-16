import Vue from 'vue';
import './public-path';

import packageConfig from '../package.json';

import PluginPart from './index';

export async function bootstrap () {
    console.info(`[${packageConfig.name}] bootstrap`);
}
export async function unmount () {
    console.info(`[${packageConfig.name}] unmount`);
}
export async function mount (props) {
    console.info(`[${packageConfig.name}] mount`);

    // 安装到Vue环境
    Vue.use(PluginPart);
    PluginPart.registerPlugin(Vue, props);
}
