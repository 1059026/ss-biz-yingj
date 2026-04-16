/*
 * 组件自动注册
 */
const requireComponent = require.context('.', true, /ss-[\w-]+\.vue$/);

export default requireComponent.keys().map(fileName => {
    // 获取组件配置
    const componentConfig = requireComponent(fileName);
    const component = componentConfig.default || componentConfig;

    // 组件名称
    if (!component.name)component.name = fileName.substring(fileName.lastIndexOf('/'), fileName.lastIndexOf('.'));

    return component;
});
