import 'dart:math' as math;

/// K8s 节点与 Pod 资源规划：按节点规格、预留与 Pod Requests/Limits 估算
/// 可调度 Pod、所需节点与利用率。
enum K8sQos { guaranteed, burstable, bestEffort }

enum K8sBottleneck { cpu, mem, maxPods }

enum RiskLevel { high, medium, low }

class K8sInput {
  const K8sInput({
    required this.nodes,
    required this.nodeCpu,
    required this.nodeMem,
    required this.maxPods,
    required this.cpuReservePct,
    required this.memReservePct,
    required this.dsCpu,
    required this.dsMem,
    required this.reqCpu,
    required this.reqMem,
    required this.limCpu,
    required this.limMem,
    required this.targetPods,
    required this.redundancy,
  });

  final double nodes;
  final double nodeCpu;
  final double nodeMem;
  final double maxPods;
  final double cpuReservePct;
  final double memReservePct;
  final double dsCpu;
  final double dsMem;
  final double reqCpu;
  final double reqMem;
  final double limCpu;
  final double limMem;
  final double targetPods;
  final double redundancy;

  K8sInput copyWith({
    double? nodes,
    double? nodeCpu,
    double? nodeMem,
    double? maxPods,
    double? cpuReservePct,
    double? memReservePct,
    double? dsCpu,
    double? dsMem,
    double? reqCpu,
    double? reqMem,
    double? limCpu,
    double? limMem,
    double? targetPods,
    double? redundancy,
  }) => K8sInput(
    nodes: nodes ?? this.nodes,
    nodeCpu: nodeCpu ?? this.nodeCpu,
    nodeMem: nodeMem ?? this.nodeMem,
    maxPods: maxPods ?? this.maxPods,
    cpuReservePct: cpuReservePct ?? this.cpuReservePct,
    memReservePct: memReservePct ?? this.memReservePct,
    dsCpu: dsCpu ?? this.dsCpu,
    dsMem: dsMem ?? this.dsMem,
    reqCpu: reqCpu ?? this.reqCpu,
    reqMem: reqMem ?? this.reqMem,
    limCpu: limCpu ?? this.limCpu,
    limMem: limMem ?? this.limMem,
    targetPods: targetPods ?? this.targetPods,
    redundancy: redundancy ?? this.redundancy,
  );
}

const K8sInput kDefaultK8sInput = K8sInput(
  nodes: 3,
  nodeCpu: 16,
  nodeMem: 64,
  maxPods: 110,
  cpuReservePct: 10,
  memReservePct: 20,
  dsCpu: 0.5,
  dsMem: 1,
  reqCpu: 0.5,
  reqMem: 1,
  limCpu: 1,
  limMem: 2,
  targetPods: 30,
  redundancy: 1,
);

class K8sPreset {
  const K8sPreset(this.key, this.patch);
  final String key;
  final Map<String, double> patch;
}

const List<K8sPreset> kK8sPresets = <K8sPreset>[
  K8sPreset('general', <String, double>{}),
  K8sPreset('prod', <String, double>{
    'nodes': 6,
    'nodeCpu': 32,
    'nodeMem': 128,
    'reqCpu': 1,
    'reqMem': 2,
    'limCpu': 2,
    'limMem': 4,
    'targetPods': 60,
    'redundancy': 2,
  }),
  K8sPreset('compute', <String, double>{
    'nodes': 8,
    'nodeCpu': 64,
    'nodeMem': 256,
    'reqCpu': 2,
    'reqMem': 4,
    'limCpu': 4,
    'limMem': 8,
    'targetPods': 48,
    'redundancy': 2,
  }),
  K8sPreset('micro', <String, double>{
    'nodes': 3,
    'nodeCpu': 8,
    'nodeMem': 32,
    'reqCpu': 0.25,
    'reqMem': 0.5,
    'limCpu': 0.5,
    'limMem': 1,
    'targetPods': 50,
    'redundancy': 1,
  }),
];

K8sInput applyK8sPreset(K8sPreset preset) {
  const inp = kDefaultK8sInput;
  final p = preset.patch;
  return inp.copyWith(
    nodes: p['nodes'],
    nodeCpu: p['nodeCpu'],
    nodeMem: p['nodeMem'],
    maxPods: p['maxPods'],
    cpuReservePct: p['cpuReservePct'],
    memReservePct: p['memReservePct'],
    dsCpu: p['dsCpu'],
    dsMem: p['dsMem'],
    reqCpu: p['reqCpu'],
    reqMem: p['reqMem'],
    limCpu: p['limCpu'],
    limMem: p['limMem'],
    targetPods: p['targetPods'],
    redundancy: p['redundancy'],
  );
}

class K8sResult {
  const K8sResult({
    required this.usableCpuPerNode,
    required this.usableMemPerNode,
    required this.podsByCpu,
    required this.podsByMem,
    required this.podsPerNode,
    required this.bottleneck,
    required this.capacity,
    required this.minNodes,
    required this.recommendedNodes,
    required this.totalReqCpu,
    required this.totalReqMem,
    required this.totalLimCpu,
    required this.totalLimMem,
    required this.cpuOversell,
    required this.memOversell,
    required this.qos,
    required this.clusterCpu,
    required this.clusterMem,
    required this.cpuUtilPct,
    required this.memUtilPct,
    required this.slotUtilPct,
  });

  final double usableCpuPerNode;
  final double usableMemPerNode;
  final int podsByCpu;
  final int podsByMem;
  final int podsPerNode;
  final K8sBottleneck bottleneck;
  final int capacity;
  final int minNodes;
  final int recommendedNodes;
  final double totalReqCpu;
  final double totalReqMem;
  final double totalLimCpu;
  final double totalLimMem;
  final double cpuOversell;
  final double memOversell;
  final K8sQos qos;
  final double clusterCpu;
  final double clusterMem;
  final double cpuUtilPct;
  final double memUtilPct;
  final double slotUtilPct;
}

class K8sRisk {
  const K8sRisk(this.level, this.text);
  final RiskLevel level;
  final String text;
}

double k8sRound(double value, [int digits = 2]) {
  final f = math.pow(10, digits);
  return (value * f).round() / f;
}

List<String> validateK8s(K8sInput inp) {
  final errors = <String>[];
  if (!(inp.nodes >= 1)) errors.add('工作节点数量必须 ≥ 1');
  if (!(inp.nodeCpu > 0)) errors.add('单节点 CPU 必须大于 0');
  if (!(inp.nodeMem > 0)) errors.add('单节点内存必须大于 0');
  if (!(inp.maxPods >= 1)) errors.add('每节点最大 Pod 数必须 ≥ 1');
  if (inp.cpuReservePct < 0 || inp.cpuReservePct >= 100) {
    errors.add('CPU 预留比例需在 0-99% 之间');
  }
  if (inp.memReservePct < 0 || inp.memReservePct >= 100) {
    errors.add('内存预留比例需在 0-99% 之间');
  }
  if (inp.dsCpu < 0) errors.add('DaemonSet 预留 CPU 不能为负数');
  if (inp.dsMem < 0) errors.add('DaemonSet 预留内存不能为负数');
  if (!(inp.reqCpu > 0)) errors.add('Pod Requests CPU 必须大于 0');
  if (!(inp.reqMem > 0)) errors.add('Pod Requests 内存必须大于 0');
  if (inp.limCpu < 0) errors.add('Pod Limits CPU 不能为负数');
  if (inp.limMem < 0) errors.add('Pod Limits 内存不能为负数');
  if (inp.limCpu > 0 && inp.limCpu < inp.reqCpu) {
    errors.add('Limits CPU 不能小于 Requests CPU');
  }
  if (inp.limMem > 0 && inp.limMem < inp.reqMem) {
    errors.add('Limits 内存不能小于 Requests 内存');
  }
  if (!(inp.targetPods >= 1)) errors.add('目标 Pod 副本数必须 ≥ 1');
  if (inp.redundancy < 0) errors.add('故障冗余节点数不能为负数');
  final usableCpu = inp.nodeCpu - inp.nodeCpu * inp.cpuReservePct / 100 - inp.dsCpu;
  final usableMem = inp.nodeMem - inp.nodeMem * inp.memReservePct / 100 - inp.dsMem;
  if (inp.nodeCpu > 0 && inp.nodeMem > 0) {
    if (usableCpu <= 0) errors.add('CPU 预留与 DaemonSet 预留已占满单节点 CPU，无可用资源');
    if (usableMem <= 0) {
      errors.add('内存预留与 DaemonSet 预留已占满单节点内存，无可用资源');
    }
    if (usableCpu > 0 && usableMem > 0 && inp.reqCpu > 0 && inp.reqMem > 0) {
      if ((usableCpu / inp.reqCpu).floor() < 1 ||
          (usableMem / inp.reqMem).floor() < 1) {
        errors.add('单节点可用资源不足以调度 1 个 Pod');
      }
    }
  }
  return errors;
}

K8sResult calcK8s(K8sInput inp) {
  final usableCpuPerNode = math.max(
    0.0,
    inp.nodeCpu * (1 - inp.cpuReservePct / 100) - inp.dsCpu,
  );
  final usableMemPerNode = math.max(
    0.0,
    inp.nodeMem * (1 - inp.memReservePct / 100) - inp.dsMem,
  );
  final podsByCpu = inp.reqCpu > 0 ? (usableCpuPerNode / inp.reqCpu).floor() : 0;
  final podsByMem = inp.reqMem > 0 ? (usableMemPerNode / inp.reqMem).floor() : 0;
  final maxPods = inp.maxPods.floor();
  final rawMin = math.min(podsByCpu, podsByMem);
  final podsPerNode = math.max(0, math.min(rawMin, maxPods));
  var bottleneck = K8sBottleneck.maxPods;
  if (podsPerNode == rawMin && rawMin < maxPods) {
    bottleneck = podsByCpu <= podsByMem ? K8sBottleneck.cpu : K8sBottleneck.mem;
  } else if (rawMin == maxPods) {
    bottleneck = podsByCpu <= podsByMem ? K8sBottleneck.cpu : K8sBottleneck.mem;
  }
  final capacity = podsPerNode * inp.nodes.floor();
  final minNodes = podsPerNode > 0 ? (inp.targetPods / podsPerNode).ceil() : 0;
  final recommendedNodes = math.max(minNodes + inp.redundancy.floor(), minNodes);
  final totalReqCpu = inp.reqCpu * inp.targetPods;
  final totalReqMem = inp.reqMem * inp.targetPods;
  final totalLimCpu = inp.limCpu * inp.targetPods;
  final totalLimMem = inp.limMem * inp.targetPods;
  final cpuOversell = inp.reqCpu > 0 && inp.limCpu > 0 ? inp.limCpu / inp.reqCpu : 0.0;
  final memOversell = inp.reqMem > 0 && inp.limMem > 0 ? inp.limMem / inp.reqMem : 0.0;
  var qos = K8sQos.burstable;
  if (inp.reqCpu > 0 &&
      inp.reqMem > 0 &&
      inp.limCpu > 0 &&
      inp.limMem > 0 &&
      inp.reqCpu == inp.limCpu &&
      inp.reqMem == inp.limMem) {
    qos = K8sQos.guaranteed;
  } else if (inp.reqCpu == 0 &&
      inp.reqMem == 0 &&
      inp.limCpu == 0 &&
      inp.limMem == 0) {
    qos = K8sQos.bestEffort;
  }
  final clusterCpu = usableCpuPerNode * inp.nodes;
  final clusterMem = usableMemPerNode * inp.nodes;
  final cpuUtilPct = clusterCpu > 0 ? totalReqCpu / clusterCpu * 100 : 0.0;
  final memUtilPct = clusterMem > 0 ? totalReqMem / clusterMem * 100 : 0.0;
  final slotUtilPct = capacity > 0 ? inp.targetPods / capacity * 100 : 0.0;
  return K8sResult(
    usableCpuPerNode: usableCpuPerNode,
    usableMemPerNode: usableMemPerNode,
    podsByCpu: podsByCpu,
    podsByMem: podsByMem,
    podsPerNode: podsPerNode,
    bottleneck: bottleneck,
    capacity: capacity,
    minNodes: minNodes,
    recommendedNodes: recommendedNodes.toInt(),
    totalReqCpu: totalReqCpu,
    totalReqMem: totalReqMem,
    totalLimCpu: totalLimCpu,
    totalLimMem: totalLimMem,
    cpuOversell: cpuOversell,
    memOversell: memOversell,
    qos: qos,
    clusterCpu: clusterCpu,
    clusterMem: clusterMem,
    cpuUtilPct: cpuUtilPct,
    memUtilPct: memUtilPct,
    slotUtilPct: slotUtilPct,
  );
}

/// CPU 核数转 Kubernetes quantity（500m / 1 / 1500m）。
String cpuQuantity(double cores) {
  if (!cores.isFinite || cores <= 0) return '0';
  if (cores == cores.roundToDouble()) return '${cores.round()}';
  final milli = (cores * 1000).round();
  return '${milli}m';
}

/// 内存 GiB 转 quantity。
String memQuantity(double gib) {
  if (!gib.isFinite || gib <= 0) return '0Gi';
  final rounded = k8sRound(gib, 3);
  final text = rounded == rounded.roundToDouble()
      ? '${rounded.round()}'
      : rounded.toString();
  return '${text}Gi';
}

String buildDeploymentYaml(K8sInput inp, K8sQos qos) {
  final lines = <String>[
    'apiVersion: apps/v1',
    'kind: Deployment',
    'metadata:',
    '  name: app',
    'spec:',
    '  replicas: ${inp.targetPods.round()}',
    '  selector:',
    '    matchLabels:',
    '      app: app',
    '  template:',
    '    metadata:',
    '      labels:',
    '        app: app',
    '    spec:',
    '      containers:',
    '        - name: app',
    '          image: your-image:latest',
    '          resources:',
    '            requests:',
    '              cpu: "${cpuQuantity(inp.reqCpu)}"',
    '              memory: "${memQuantity(inp.reqMem)}"',
    '            limits:',
  ];
  if (inp.limCpu > 0) lines.add('              cpu: "${cpuQuantity(inp.limCpu)}"');
  if (inp.limMem > 0) lines.add('              memory: "${memQuantity(inp.limMem)}"');
  if (inp.limCpu <= 0 && inp.limMem <= 0) lines.add('              {}');
  lines.add('          # QoS: ${k8sQosLabel(qos)}');
  return lines.join('\n');
}

String k8sQosLabel(K8sQos q) => switch (q) {
  K8sQos.guaranteed => 'Guaranteed',
  K8sQos.burstable => 'Burstable',
  K8sQos.bestEffort => 'BestEffort',
};

List<K8sRisk> checkK8sRisks(K8sInput inp, K8sResult r) {
  final risks = <K8sRisk>[];
  if (r.memOversell > 1.2) {
    risks.add(K8sRisk(
      r.memOversell > 2 ? RiskLevel.high : RiskLevel.medium,
      '内存超卖比高于 1.2，内存不可压缩，多个 Pod 同时达到峰值时可能触发 OOMKill，建议内存 Requests 接近或等于 Limits',
    ));
  }
  if (r.cpuOversell > 4) {
    risks.add(const K8sRisk(
      RiskLevel.medium,
      'CPU 超卖比高于 4，可能导致 CPU 节流与调度延迟，请确认业务峰谷特征',
    ));
  }
  if (inp.maxPods > 64) {
    risks.add(const K8sRisk(
      RiskLevel.medium,
      'max-pods 超过 64，需确认 CNI Pod IP 池（如 Calico 默认每个节点 /26 仅 64 个 IP）与 conntrack/内核参数已同步调优；kubelet 默认上限为 110',
    ));
  }
  if (inp.targetPods > r.capacity) {
    risks.add(const K8sRisk(
      RiskLevel.high,
      '目标 Pod 数超过当前节点可承载上限，需要增加节点或调整 Pod 资源规格',
    ));
  }
  if (inp.nodes < r.minNodes) {
    risks.add(const K8sRisk(
      RiskLevel.high,
      '当前节点数少于满足目标所需的最少节点数，目标副本无法全部调度',
    ));
  }
  if (inp.redundancy == 0) {
    risks.add(const K8sRisk(
      RiskLevel.low,
      '未设置故障冗余节点数，单节点故障时可能没有足够资源承接驱逐的 Pod',
    ));
  }
  if (r.qos == K8sQos.burstable) {
    risks.add(const K8sRisk(
      RiskLevel.low,
      'Pod QoS 为 Burstable：节点内存压力大时优先级低于 Guaranteed，核心业务建议 Requests = Limits',
    ));
  }
  if (inp.limCpu <= 0 || inp.limMem <= 0) {
    risks.add(const K8sRisk(
      RiskLevel.medium,
      '部分 Limits 未设置，Pod 可无上限使用节点资源，可能影响同节点其他工作负载',
    ));
  }
  return risks;
}

RiskLevel overallK8sRisk(List<K8sRisk> risks) {
  if (risks.any((x) => x.level == RiskLevel.high)) return RiskLevel.high;
  if (risks.any((x) => x.level == RiskLevel.medium)) return RiskLevel.medium;
  return RiskLevel.low;
}

const Map<String, String> kK8sRiskLabel = <String, String>{
  'high': '高',
  'medium': '中',
  'low': '低',
};
