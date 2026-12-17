// 路由优先级对比：思科 AD 与华为优先级对比，支持排序与拖拽调整。

class RoutePriorityRow {
  const RoutePriorityRow({
    required this.id,
    required this.source,
    required this.ciscoAd,
    required this.huaweiPref,
    required this.note,
  });

  final String id;
  final String source;
  final int? ciscoAd;
  final int? huaweiPref;
  final String note;
}

const List<RoutePriorityRow> kRoutePriorities = [
  RoutePriorityRow(
    id: 'connected',
    source: '直连路由',
    ciscoAd: 0,
    huaweiPref: 0,
    note: '接口直连网段, 优先级最高',
  ),
  RoutePriorityRow(
    id: 'static',
    source: '静态路由',
    ciscoAd: 1,
    huaweiPref: 60,
    note: '手工配置的静态路由',
  ),
  RoutePriorityRow(
    id: 'ebgp',
    source: 'EBGP',
    ciscoAd: 20,
    huaweiPref: 255,
    note: '外部 BGP 邻居学习',
  ),
  RoutePriorityRow(
    id: 'eigrp',
    source: 'EIGRP',
    ciscoAd: 90,
    huaweiPref: null,
    note: '思科专有协议, 华为设备不支持',
  ),
  RoutePriorityRow(
    id: 'ospf',
    source: 'OSPF',
    ciscoAd: 110,
    huaweiPref: 10,
    note: 'OSPF 内部路由',
  ),
  RoutePriorityRow(
    id: 'isis',
    source: 'IS-IS',
    ciscoAd: 115,
    huaweiPref: 15,
    note: 'IS-IS 内部路由',
  ),
  RoutePriorityRow(
    id: 'rip',
    source: 'RIP',
    ciscoAd: 120,
    huaweiPref: 100,
    note: 'RIP 路由',
  ),
  RoutePriorityRow(
    id: 'ospf-ase',
    source: 'OSPF 外部 (ASE)',
    ciscoAd: 110,
    huaweiPref: 150,
    note: 'Type 5/7 LSA 外部路由',
  ),
  RoutePriorityRow(
    id: 'eigrp-ext',
    source: 'EIGRP 外部',
    ciscoAd: 170,
    huaweiPref: null,
    note: '思科 EIGRP 外部路由',
  ),
  RoutePriorityRow(
    id: 'ibgp',
    source: 'IBGP',
    ciscoAd: 200,
    huaweiPref: 255,
    note: '内部 BGP 邻居学习',
  ),
];

/// 按厂商优先级升序排序（数值越小越优先，空值排最后）。
List<RoutePriorityRow> sortRoutePriorities(
  List<RoutePriorityRow> rows,
  String vendor,
) {
  final sorted = [...rows];
  sorted.sort((a, b) {
    final av = vendor == 'cisco' ? a.ciscoAd : a.huaweiPref;
    final bv = vendor == 'cisco' ? b.ciscoAd : b.huaweiPref;
    if (av == null && bv == null) return 0;
    if (av == null) return 1;
    if (bv == null) return -1;
    return av.compareTo(bv);
  });
  return sorted;
}

/// 拖拽移动：把 from 位置元素移动到 to 位置。
List<RoutePriorityRow> moveRouteRow(
  List<RoutePriorityRow> rows,
  int from,
  int to,
) {
  if (from == to ||
      from < 0 ||
      to < 0 ||
      from >= rows.length ||
      to >= rows.length) {
    return rows;
  }
  final next = [...rows];
  final item = next.removeAt(from);
  next.insert(to, item);
  return next;
}

/// 找出同厂商中优先级数值冲突的项。
List<String> findEqualPriorities(
  List<RoutePriorityRow> rows,
  String vendor,
) {
  final seen = <int, List<String>>{};
  for (final r in rows) {
    final v = vendor == 'cisco' ? r.ciscoAd : r.huaweiPref;
    if (v == null) continue;
    seen.putIfAbsent(v, () => []).add(r.source);
  }
  return [
    for (final arr in seen.values)
      if (arr.length > 1) ...arr,
  ];
}

/// 冲突项的数值；无冲突返回 null。
List<int> equalPriorityValues(List<RoutePriorityRow> rows, String vendor) {
  final seen = <int, List<String>>{};
  for (final r in rows) {
    final v = vendor == 'cisco' ? r.ciscoAd : r.huaweiPref;
    if (v == null) continue;
    seen.putIfAbsent(v, () => []).add(r.source);
  }
  return [
    for (final entry in seen.entries)
      if (entry.value.length > 1) entry.key,
  ];
}
