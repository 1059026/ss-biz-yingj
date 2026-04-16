module.exports = {
    presets: [
        ['@vue/app',
            {
                polyfills: [
                    'es6.promise',
                    'es6.symbol'
                ]
            }
        ],
        [
            '@babel/preset-env',
            {
                modules: false,
                useBuiltIns: 'usage',
                corejs: 2,
                targets: { browsers: ['> 1%', 'last 2 versions', 'not ie <= 8'] }
            }
        ]
    ],
    plugins: [
        '@babel/plugin-transform-nullish-coalescing-operator', // 转换??空值合并
        '@babel/plugin-transform-optional-chaining' // 转换?.可选链
    ],
    sourceType: 'unambiguous' // 严格区分import 和 require 不可混用
};
