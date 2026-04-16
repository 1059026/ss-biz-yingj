const SS_SERVER = process.env.NODE_ENV === 'dev-local' ? '127.0.0.1:8321' : '116.63.148.192:8333';

module.exports = {
    //= ================开发调试相关反向代理===================
    '^/qiankun-dev.json': {
        target: `http://${SS_SERVER}`
    },
    //= ===============平台相关反向代理===================
    '^/ss-*': {
        target: `http://${SS_SERVER}`
    },
    '^/res-*': {
        target: `http://${SS_SERVER}`
    }
};
