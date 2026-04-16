# ss-biz-yingji
本项目是一个基于低代码平台的扩展功能库，项目使用 cesium 和dvgis库，提供了一些常用的地图功能，低代码平台使用高德地图作为3D地图底图，本项目为平台提供如鼠标漫游、绘制标记、测距、放大缩小比例等地图二次开发功能组件。
# 组件开发指南

## propsEditors 配置说明

在 `.cmeta.js` 文件中，`propsEditors` 字段用于定义组件在低代码平台中的配置面板结构。

### 基本结构
```javascript
propsEditors: [
    {
        title: '分组标题',
        category: '分组名称' // 对应 props 中定义的 category 字段
    }
]
```

### 属性定义示例
在 `props` 对象中，每个属性可以定义如下元数据以支持面板配置：

```javascript
props: {
    // 基础类型
    show: {
        title: '是否显示',     // 面板显示的名称
        category: '组件配置',  // 所属分组，需与 propsEditors 中的 category 对应
        type: 'boolean',      // 类型：boolean, string, number, json, array
        default: true
    },
    
    // 颜色选择器
    rippleColor: {
        title: '颜色配置',
        category: '组件配置',
        type: 'color',        // 渲染为颜色选择器
        default: '#FF0000'
    },
    
    // 自定义编辑器
    mapRefname: {
        title: '地图引用',
        category: '组件配置',
        type: 'custom',       // 自定义类型
        custom: 'ss-map-prop-select-map-refname', // 自定义组件名称
        default: 'map'
    }
}
```

---



