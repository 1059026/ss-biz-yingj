
const webpack = require('webpack');
const CopyWebpackPlugin = require('copy-webpack-plugin');
const CompressionWebpackPlugin = require('compression-webpack-plugin');
const path = require('path');

const proxyConfig = require('./vue.proxy.config');
const pagesConfig = require('./vue.pages.config');
const packageConfig = require('./package.json');

const IS_DEV_MODE = (process.env.NODE_ENV === 'development');

const packageName = packageConfig.name; // 使用package.json的name
let publicPath = `/${packageName}/`; // 固定上下文

let output = {
    library: packageName,
    libraryTarget: 'umd',
    jsonpFunction: `webpackJsonp_${packageName}`
};
let externals = {
    'vue': 'Vue',
    'vue-router': 'VueRouter',
    'vuex': 'Vuex',
    'axios': 'axios',
    'lodash': '_',
    'gsap': 'gsap',
    'element-ui': 'ELEMENT'
};

// 复制文件的配置
let CopyWebpackPluginOptions = [];

if (IS_DEV_MODE) {
    CopyWebpackPluginOptions.push({
        from: './qiankun-dev.json',
        to: './qiankun-dev.json'
    });
}

module.exports = {
    pages: pagesConfig,
    publicPath: publicPath,
    outputDir: 'dist' + publicPath,
    productionSourceMap: IS_DEV_MODE,
    runtimeCompiler: true,
    transpileDependencies: ['cesium', '@cesium', 'wkt-parser', '@spz-loader', 'dc-sdk'],
    parallel: false,
    devServer: {
        // port: DEV_SERVER_PORT,
        // host: '0.0.0.0',
        https: false,
        publicPath,
        proxy: proxyConfig,
        headers: {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Headers': '*',
            'Access-Control-Allow-Methods': '*'
        }
    },
    configureWebpack: config => {
        let alias = {
        };
        return {
            output: output,
            resolve: { alias: alias },
            externals: externals,
            plugins: [
                new webpack.ProvidePlugin({
                    _: 'lodash',
                    Axios: 'axios'
                }),
                new webpack.DefinePlugin({
                    PACKAGE_NAME: JSON.stringify(packageName)
                }),
                new CopyWebpackPlugin(CopyWebpackPluginOptions)
            ],
            module: {
                // 创建模块时，匹配请求的规则数组。这些规则能够修改模块的创建方式。 这些规则能够对模块(module)应用 loader，或者修改解析器(parser)。
                rules: [
                    {
                        test: /\.js$/,
                        use: {
                            loader: '@open-wc/webpack-import-meta-loader'
                        }
                    },
                    // 用于加载.glsl文件，便于直接import GLSL源码
                    {
                        test: /\.glsl$/,
                        use: [
                            {
                                loader: 'raw-loader'
                            }
                        ]
                    }
                ]
            }
        };
    }
};
