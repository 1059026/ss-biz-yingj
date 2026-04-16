module.exports = {
    root: true,
    env: {
        node: true
    },
    globals: {
        __webpack_public_path__: true,
        SYSTEM_CONFIGS: true,
        _: true,
        PACKAGE_NAME: true,
        Axios: true,
        vuplex: true,
        Vue: true
    },
    'extends': [
        'plugin:vue/essential',
        '@vue/standard'
    ],
    rules: {
        'no-console': process.env.NODE_ENV === 'production' ? 'error' : 'off',
        'no-debugger': process.env.NODE_ENV === 'production' ? 'error' : process.env.NODE_ENV === 'production' ? 'error' : 'off',

        'indent': ['error', 4, { SwitchCase: 1 }],
        'no-unused-vars': 'off',
        'quotes': ['error', 'single'],
        'semi': ['error', 'always'],
        'vue/no-unused-components': 'off'
    },
    parserOptions: {
        parser: 'babel-eslint'
    }
};
