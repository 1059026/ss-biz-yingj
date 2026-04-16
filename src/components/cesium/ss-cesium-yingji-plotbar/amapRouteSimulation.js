/**
 * 高德驾车路径规划 + 折线弧长插值（与 ss-cesium-yingji-line 使用同一 Web 服务）
 */
export const AMAP_KEY = '3e822c613593e5cc02db6c634a8ccf10';

const DRIVING_URL = 'https://restapi.amap.com/v3/direction/driving';

/** 基准：相对规划速度的倍率，推演速度 = 规划平均速度 × 5 × 用户调速系数 */
export const PLAN_SPEED_FACTOR = 5;

function haversineMeters (a, b) {
    const [lng1, lat1] = a;
    const [lng2, lat2] = b;
    const R = 6371000;
    const toRad = x => x * Math.PI / 180;
    const dLat = toRad(lat2 - lat1);
    const dLon = toRad(lng2 - lng1);
    const la1 = toRad(lat1);
    const la2 = toRad(lat2);
    const h = Math.sin(dLat / 2) ** 2 + Math.cos(la1) * Math.cos(la2) * Math.sin(dLon / 2) ** 2;
    return 2 * R * Math.asin(Math.min(1, Math.sqrt(h)));
}

/**
 * 将 paths[0] 转为顶点序列 [lng, lat]
 */
export function parsePathDataToPoints (pathData) {
    if (!pathData || !pathData.steps || !pathData.steps.length) return [];
    const polylineStr = pathData.steps.map(step => step.polyline).join(';');
    return polylineStr.split(';').filter(Boolean).map(item => {
        const [lng, lat] = item.split(',');
        return [Number(lng), Number(lat)];
    });
}

export function buildArcLength (points) {
    if (!points.length) {
        return { cumulative: [0], totalLength: 0, points: [] };
    }
    const cumulative = [0];
    let total = 0;
    for (let i = 1; i < points.length; i++) {
        total += haversineMeters(points[i - 1], points[i]);
        cumulative.push(total);
    }
    return { cumulative, totalLength: total, points };
}

/**
 * @param {number} distanceAlongMeters 沿路累计距离（米）
 */
export function interpolateAlongPath (points, cumulative, totalLength, distanceAlongMeters) {
    if (!points.length) return null;
    if (distanceAlongMeters <= 0) return points[0].slice();
    if (distanceAlongMeters >= totalLength) return points[points.length - 1].slice();
    let i = 1;
    while (i < cumulative.length && cumulative[i] < distanceAlongMeters) i++;
    const c0 = cumulative[i - 1];
    const c1 = cumulative[i];
    const t = (distanceAlongMeters - c0) / ((c1 - c0) || 1e-9);
    const p0 = points[i - 1];
    const p1 = points[i];
    return [
        p0[0] + t * (p1[0] - p0[0]),
        p0[1] + t * (p1[1] - p0[1])
    ];
}

/**
 * @param {import('axios').default} axios
 * @param {[number, number]} originLngLat
 * @param {[number, number]} destLngLat
 */
export async function fetchAmapDriving (axios, originLngLat, destLngLat, strategy = '0') {
    const [olng, olat] = originLngLat;
    const [dlng, dlat] = destLngLat;
    const params = {
        origin: `${olng},${olat}`,
        destination: `${dlng},${dlat}`,
        strategy,
        output: 'json',
        key: AMAP_KEY
    };
    const response = await axios.get(DRIVING_URL, { params });
    const res = response.data;
    if (res.status !== '1' || !res.route || !res.route.paths || !res.route.paths[0]) {
        return { ok: false, info: res.info, infocode: res.infocode, raw: res };
    }
    const pathData = res.route.paths[0];
    return { ok: true, pathData };
}
