这是一个应急指挥调度系统中的核心功能组件，功能是用户在框选一个自定义多边形区域后，显示出区域内的应急资源点位（按区域过滤点位数据形式），然后点击应急事件点位，区域内资源围绕应急事件点位进行资源调度。右侧有列表面板供用户选择资源。\
\
四种点位数据的接口返回数据示例:
Filtered Team Data:
\[
{
"id": 1,
"team\_code": "NC\_YJ\_001",
"team\_name": "南昌市红谷滩区消防救援一中队",
"team\_type": "消防救援",
"team\_people": 22,
"team\_status": "空闲",
"lng": 115.98765432,
"lat": 28.6821567,
"team\_captain": "张伟",
"team\_tel": "13800138001",
"material\_list": "干粉灭火器-45,消防水带-20,消防斧-12,空气呼吸器-8,破拆工具组-5"
}
]
Filtered Hub Data:
\[
{
"id": 7,
"hub\_id": "HUB007",
"hub\_name": "南昌经开应急物资储备库01号",
"hub\_address": "南昌市经开区枫林西大街400号",
"hub\_manager": "吴磊",
"hub\_phone": "13800138007",
"lng": "115.9378",
"lat": "28.7415",
"update\_time": "2026-01-26 18:00:00.123456"
}
]
仓库物资明细 HUb Detail Data：
\[
{
"id": 13,
"things\_id": "TS0013",
"things\_name": "破拆斧",
"things\_type": "应急救援类",
"things\_num": 37,
"max\_num": 60,
"unit": "把",
"hub\_id": "HUB007",
"expire\_time": null,
"update\_time": "2026-02-09 11:46:18.875992"
}
]
Filtered Person Data:
\[
{
"person\_table\_id": 4,
"person\_id": 1004,
"person\_name": "刘芳",
"dept\_name": "西湖区应急管理局",
"position": "副科长",
"phone": "13979123456",
"device\_table\_id": 4,
"imei": "860000000000004",
"status": "1",  //1 空闲 2处置中
"battery": 65,
"heart\_rate": 88,
"blood\_oxygen": 96,
"sleep\_score": 82,
"step\_count": 10345,
"lng": "115.9607",
"lat": "28.657",
"device\_update\_time": "2026-01-26 14:09:05.123456"
}
]
Filtered Case Data:
\[
{
"case\_code": "JD2025-12-07T00:00:39.099+08:00",
"case\_type": "12030000",
"case\_type\_top": "12000000",
"case\_status": "1",
"case\_level": "1",
"case\_source": "进贤县应急管理局",
"case\_location": "火炬广场",
"case\_detail": "上报人反映火炬广场区域突发爆炸事故，现场有不明声响，疑似有人员受困，急需紧急救援力量到场处置",
"case\_time": "2025-12-07 00:00:39",
"receive\_time": null,
"handle\_time": null,
"reporter\_name": "匿名",
"reporter\_idcard": "",
"reporter\_phone": "",
"dept\_code": "360111",
"dept\_name": "青山湖区应急六大队",
"area\_code": "",
"area\_name": "青山湖区",
"lng": "115.965000",
"lat": "28.695000"
}
]

dict字典数据格式：
\[
{
"dict\_type": "case\_level",
"dict\_code": "1",
"dict\_name": "轻微",
"parent\_code": null
},
{
"dict\_type": "case\_level",
"dict\_code": "2",
"dict\_name": "一般",
"parent\_code": null
},
{
"dict\_type": "case\_level",
"dict\_code": "3",
"dict\_name": "重大",
"parent\_code": null
},
{
"dict\_type": "case\_status",
"dict\_code": "1",
"dict\_name": "未启动",
"parent\_code": null
},
{
"dict\_type": "case\_status",
"dict\_code": "2",
"dict\_name": "已启动",
"parent\_code": null
},
{
"dict\_type": "case\_status",
"dict\_code": "3",
"dict\_name": "已结束",
"parent\_code": null
},
{
"dict\_type": "case\_status\_simple",
"dict\_code": "20",
"dict\_name": "接报",
"parent\_code": null
},
{
"dict\_type": "case\_status\_simple",
"dict\_code": "80",
"dict\_name": "处置",
"parent\_code": null
},
{
"dict\_type": "case\_status\_simple",
"dict\_code": "100",
"dict\_name": "反馈",
"parent\_code": null
},
{
"dict\_type": "case\_type",
"dict\_code": "001",
"dict\_name": "山体滑坡",
"parent\_code": null
},
{
"dict\_type": "case\_type",
"dict\_code": "002",
"dict\_name": "交通事故",
"parent\_code": null
},
{
"dict\_type": "case\_type",
"dict\_code": "003",
"dict\_name": "安全生产",
"parent\_code": null
},
{
"dict\_type": "case\_type",
"dict\_code": "004",
"dict\_name": "消防事故",
"parent\_code": null
},
{
"dict\_type": "cctv\_status",
"dict\_code": "0",
"dict\_name": "离线",
"parent\_code": null
},
{
"dict\_type": "cctv\_status",
"dict\_code": "1",
"dict\_name": "在线",
"parent\_code": null
},
{
"dict\_type": "cctv\_type",
"dict\_code": "0",
"dict\_name": "枪机",
"parent\_code": null
},
{
"dict\_type": "cctv\_type",
"dict\_code": "1",
"dict\_name": "球机",
"parent\_code": null
},
{
"dict\_type": "device\_status",
"dict\_code": "0",
"dict\_name": "离线",
"parent\_code": null
},
{
"dict\_type": "device\_status",
"dict\_code": "1",
"dict\_name": "在线",
"parent\_code": null
},
{
"dict\_type": "device\_type",
"dict\_code": "1",
"dict\_name": "通讯装备",
"parent\_code": null
},
{
"dict\_type": "device\_type",
"dict\_code": "2",
"dict\_name": "医疗设备",
"parent\_code": null
},
{
"dict\_type": "device\_type",
"dict\_code": "5",
"dict\_name": "警用摩托",
"parent\_code": null
},
{
"dict\_type": "device\_type",
"dict\_code": "4",
"dict\_name": "供电装备",
"parent\_code": null
},
{
"dict\_type": "device\_type",
"dict\_code": "3",
"dict\_name": "救援设备",
"parent\_code": null
},
{
"dict\_type": "duty\_status",
"dict\_code": "1",
"dict\_name": "出勤",
"parent\_code": null
},
{
"dict\_type": "duty\_status",
"dict\_code": "2",
"dict\_name": "请假",
"parent\_code": null
},
{
"dict\_type": "duty\_status",
"dict\_code": "3",
"dict\_name": "迟到",
"parent\_code": null
},
{
"dict\_type": "duty\_status",
"dict\_code": "4",
"dict\_name": "早退",
"parent\_code": null
},
{
"dict\_type": "duty\_status",
"dict\_code": "5",
"dict\_name": "旷工",
"parent\_code": null
},
{
"dict\_type": "duty\_status",
"dict\_code": "6",
"dict\_name": "加班",
"parent\_code": null
},
{
"dict\_type": "event\_level",
"dict\_code": "1",
"dict\_name": "一级",
"parent\_code": null
},
{
"dict\_type": "event\_level",
"dict\_code": "2",
"dict\_name": "二级",
"parent\_code": null
},
{
"dict\_type": "event\_level",
"dict\_code": "3",
"dict\_name": "三级",
"parent\_code": null
},
{
"dict\_type": "event\_level",
"dict\_code": "4",
"dict\_name": "四级",
"parent\_code": null
},
{
"dict\_type": "event\_status",
"dict\_code": "1",
"dict\_name": "已预警",
"parent\_code": null
},
{
"dict\_type": "event\_status",
"dict\_code": "2",
"dict\_name": "已归档",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type",
"dict\_code": "1",
"dict\_name": "/ss-biz-gongan/icons/cctv-1.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type",
"dict\_code": "0",
"dict\_name": "/ss-biz-gongan/icons/cctv-0.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type",
"dict\_code": "NULL",
"dict\_name": "/ss-biz-gongan/icons/cctv-0.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type\_status",
"dict\_code": "0-0",
"dict\_name": "/ss-biz-gongan/icons/cctv-0-0.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type\_status",
"dict\_code": "NULL-1",
"dict\_name": "/ss-biz-gongan/icons/cctv-0-1.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type\_status",
"dict\_code": "0-1",
"dict\_name": "/ss-biz-gongan/icons/cctv-0-1.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type\_status",
"dict\_code": "1-1",
"dict\_name": "/ss-biz-gongan/icons/cctv-1-1.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type\_status",
"dict\_code": "NULL-0",
"dict\_name": "/ss-biz-gongan/icons/cctv-0-0.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_cctv\_type\_status",
"dict\_code": "1-0",
"dict\_name": "/ss-biz-gongan/icons/cctv-1-0.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_event",
"dict\_code": "3",
"dict\_name": "/ss-biz-gongan/icons/event-3.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_event",
"dict\_code": "NULL",
"dict\_name": "/ss-biz-gongan/icons/event.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_event",
"dict\_code": "1",
"dict\_name": "/ss-biz-gongan/icons/event-1.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_event",
"dict\_code": "4",
"dict\_name": "/ss-biz-gongan/icons/event-4.png",
"parent\_code": null
},
{
"dict\_type": "icon\_map\_event",
"dict\_code": "2",
"dict\_name": "/ss-biz-gongan/icons/event-2.png",
"parent\_code": null
},
{
"dict\_type": "person\_group\_code",
"dict\_code": "5",
"dict\_name": "机动预备组",
"parent\_code": null
},
{
"dict\_type": "person\_group\_code",
"dict\_code": "4",
"dict\_name": "后勤支持组",
"parent\_code": null
},
{
"dict\_type": "person\_group\_code",
"dict\_code": "3",
"dict\_name": "现场保障组",
"parent\_code": null
},
{
"dict\_type": "person\_group\_code",
"dict\_code": "2",
"dict\_name": "医疗救援组",
"parent\_code": null
},
{
"dict\_type": "person\_group\_code",
"dict\_code": "1",
"dict\_name": "总指挥部",
"parent\_code": null
},
{
"dict\_type": "things\_type",
"dict\_code": "1",
"dict\_name": "应急救援类",
"parent\_code": null
},
{
"dict\_type": "things\_type",
"dict\_code": "2",
"dict\_name": "医疗防护类",
"parent\_code": null
},
{
"dict\_type": "things\_type",
"dict\_code": "3",
"dict\_name": "生活保障类",
"parent\_code": null
}
]
