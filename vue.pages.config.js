// 开发模式
const IS_DEV_MODE = (process.env.IS_DEV_MODE || process.env.NODE_ENV === 'development');

module.exports = {
    index: {
        entry: (IS_DEV_MODE ? ['./src/_dev_mode.js', './src/main.js'] : ['./src/main.js']),
        template: 'public/index.html',
        filename: 'index.html'
    },
    plugin: {
        entry: (IS_DEV_MODE ? ['./src/_dev_mode.js', './src/plugin.js'] : ['./src/plugin.js']),
        template: 'public/plugin.html',
        filename: 'plugin.html'
    }
};
