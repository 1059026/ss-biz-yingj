/**
 * 数据转换为GeoJSON
 * @param {Array<*>} data 数据列表
 * @param {String} geometryField 几何字段名称
 * @returns {GeoJSON} GeoJSON对象
 */
export const dataToGeojson = function (data, geometryField) {
    let features = data.map(item => {
        let geometry = item[geometryField];
        geometry = JSON.parse(geometry);
        let properties = { ...item };
        delete properties[geometryField];
        return { type: 'Feature', geometry, properties };
    });
    return {
        type: 'FeatureCollection',
        features: features
    };
};
