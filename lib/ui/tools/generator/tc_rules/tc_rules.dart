/// tc 流量控制规则核心：校验配置并生成 tc 指令（添加 / 查看 / 清除 / 脚本）。
library;

enum TcMode { htb, tbf, netem }

enum TcDirection { egress, ingress }

enum TcRateUnit { kbit, mbit, gbit }

enum TcFilterKind { none, port, ip, proto }

/// 场景示例标识（名称由界面多语言文案提供）。
enum TcPresetId { total10m, port80, ingress5m, mobile4g, weakNet, tbf1m }

const List<TcPresetId> kTcPresetIds = <TcPresetId>[
  TcPresetId.total10m,
  TcPresetId.port80,
  TcPresetId.ingress5m,
  TcPresetId.mobile4g,
  TcPresetId.weakNet,
  TcPresetId.tbf1m,
];

class TcConfig {
  TcConfig({
    this.dev = 'eth0',
    this.mode = TcMode.htb,
    this.direction = TcDirection.egress,
    this.ifbDev = 'ifb0',
    this.rate = '10',
    this.rateUnit = TcRateUnit.mbit,
    this.total = '100',
    this.totalUnit = TcRateUnit.mbit,
    this.ceil = '10',
    this.ceilUnit = TcRateUnit.mbit,
    this.burstKb = '',
    this.latencyMs = '',
    this.delayMs = '',
    this.jitterMs = '',
    this.lossPct = '',
    this.duplicate = '',
    this.corrupt = '',
    this.reorder = '',
    this.gap = '',
    this.netemLimit = '',
    this.filterKind = TcFilterKind.none,
    this.filterPort = '80',
    this.filterIp = '',
    this.filterProto = 'tcp',
    this.classId = '10',
    this.defaultClass = '30',
    this.prio = '1',
    this.handle = '1',
    this.sfq = true,
  });

  String dev;
  TcMode mode;
  TcDirection direction;
  String ifbDev;
  String rate;
  TcRateUnit rateUnit;
  String total;
  TcRateUnit totalUnit;
  String ceil;
  TcRateUnit ceilUnit;
  String burstKb;
  String latencyMs;
  String delayMs;
  String jitterMs;
  String lossPct;
  String duplicate;
  String corrupt;
  String reorder;
  String gap;
  String netemLimit;
  TcFilterKind filterKind;
  String filterPort;
  String filterIp;
  String filterProto;
  String classId;
  String defaultClass;
  String prio;
  String handle;
  bool sfq;
}

class TcPlan {
  const TcPlan({
    required this.errors,
    required this.warnings,
    required this.add,
    required this.view,
    required this.clear,
    required this.script,
  });

  final List<String> errors;
  final List<String> warnings;
  final List<String> add;
  final List<String> view;
  final List<String> clear;
  final String script;
}

double _unitFactor(TcRateUnit unit) => switch (unit) {
  TcRateUnit.kbit => 1,
  TcRateUnit.mbit => 1000,
  TcRateUnit.gbit => 1000000,
};

/// 速率换算为 kbit。
double toKbit(String value, TcRateUnit unit) {
  final n = double.tryParse(value.trim());
  if (n == null || !n.isFinite) return 0;
  return n * _unitFactor(unit);
}

String _trimNumber(double value) {
  if (value == value.roundToDouble()) return value.round().toString();
  return value.toString();
}

/// kbit 按指定单位格式化（最多 3 位小数，去掉多余 0）。
String formatKbit(double kbit, TcRateUnit unit) {
  final v = kbit / _unitFactor(unit);
  final rounded = (v * 1000).round() / 1000;
  return '${_trimNumber(rounded)}${unit.name}';
}

bool _isNum(String v) =>
    v.trim().isNotEmpty && RegExp(r'^\d+(\.\d+)?$').hasMatch(v.trim());

double _num(String v) => double.parse(v.trim());

bool _isPct(String v) =>
    v.isEmpty || (_isNum(v) && _num(v) >= 0 && _num(v) <= 100);

bool _isIpv4(String value) {
  final match = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?:\/(\d{1,2}))?$',
  ).firstMatch(value.trim());
  if (match == null) return false;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(match.group(i)!) > 255) return false;
  }
  final prefix = match.group(5);
  return prefix == null || int.parse(prefix) <= 32;
}

bool _isPort(String v) {
  final s = v.trim();
  if (!RegExp(r'^\d{1,5}$').hasMatch(s)) return false;
  final n = int.parse(s);
  return n >= 1 && n <= 65535;
}

/// 校验配置，返回错误码列表（由页面翻译）。
List<String> validateTc(TcConfig c) {
  final errs = <String>[];
  final dev = c.dev.trim();
  if (dev.isEmpty) {
    errs.add('dev');
  } else if (!RegExp(r'^[A-Za-z0-9_.:@-]+$').hasMatch(dev)) {
    errs.add('dev-format');
  }
  if (c.direction == TcDirection.ingress && c.ifbDev.trim().isEmpty) {
    errs.add('ifb');
  }
  if (c.mode != TcMode.netem) {
    if (!_isNum(c.rate) || _num(c.rate) <= 0) errs.add('rate');
    if (c.ceil != '' && (!_isNum(c.ceil) || _num(c.ceil) <= 0)) {
      errs.add('ceil');
    }
    if (c.total != '' && (!_isNum(c.total) || _num(c.total) <= 0)) {
      errs.add('total');
    }
    if (c.mode == TcMode.htb &&
        _isNum(c.rate) &&
        c.total != '' &&
        _isNum(c.total) &&
        toKbit(c.rate, c.rateUnit) > toKbit(c.total, c.totalUnit)) {
      errs.add('rate-total');
    }
  }
  if (c.mode == TcMode.tbf) {
    if (c.burstKb != '' && (!_isNum(c.burstKb) || _num(c.burstKb) <= 0)) {
      errs.add('burst');
    }
    if (c.latencyMs != '' && (!_isNum(c.latencyMs) || _num(c.latencyMs) <= 0)) {
      errs.add('latency');
    }
  }
  if (c.mode == TcMode.netem) {
    final hasAny = [
      c.delayMs,
      c.lossPct,
      c.duplicate,
      c.corrupt,
      c.reorder,
    ].any((v) => v != '');
    if (!hasAny) errs.add('netem-empty');
    if (c.delayMs != '' && (!_isNum(c.delayMs) || _num(c.delayMs) <= 0)) {
      errs.add('delay');
    }
    if (c.jitterMs != '' && c.delayMs == '') {
      errs.add('jitter-needs-delay');
    } else if (c.jitterMs != '' && !_isNum(c.jitterMs)) {
      errs.add('jitter');
    }
    if (!_isPct(c.lossPct)) errs.add('loss');
    if (!_isPct(c.duplicate)) errs.add('duplicate');
    if (!_isPct(c.corrupt)) errs.add('corrupt');
    if (!_isPct(c.reorder)) errs.add('reorder');
    if (c.netemLimit != '' && !_isNum(c.netemLimit)) errs.add('netem-limit');
    if (c.gap != '' && !_isNum(c.gap)) errs.add('gap');
  }
  if (c.mode == TcMode.htb) {
    if (!RegExp(r'^\d+$').hasMatch(c.classId.trim()) ||
        int.parse(c.classId.trim()) == 1 ||
        int.parse(c.classId.trim()) > 9999) {
      errs.add('class-id');
    }
    if (c.defaultClass != '' &&
        (!RegExp(r'^\d+$').hasMatch(c.defaultClass.trim()) ||
            int.parse(c.defaultClass.trim()) == 1)) {
      errs.add('default-class');
    }
    if (c.filterKind != TcFilterKind.none &&
        c.defaultClass.trim() == c.classId.trim()) {
      errs.add('default-equals-class');
    }
  }
  if (c.mode == TcMode.htb && c.filterKind == TcFilterKind.port) {
    if (!_isPort(c.filterPort)) errs.add('filter-port');
    if (!['tcp', 'udp', 'ip'].contains(c.filterProto)) {
      errs.add('filter-proto');
    }
  }
  if (c.mode == TcMode.htb &&
      c.filterKind == TcFilterKind.ip &&
      !_isIpv4(c.filterIp)) {
    errs.add('filter-ip');
  }
  if (c.mode == TcMode.htb &&
      c.filterKind == TcFilterKind.proto &&
      !['tcp', 'udp', 'icmp'].contains(c.filterProto)) {
    errs.add('filter-proto');
  }
  if (c.prio != '' && !RegExp(r'^\d+$').hasMatch(c.prio.trim())) {
    errs.add('prio');
  }
  return errs;
}

String _rateText(String v, TcRateUnit u) => '${v.trim()}${u.name}';

int _intOf(String v) {
  final n = _num(v).round();
  return n < 1 ? 1 : n;
}

/// 由配置生成 tc 指令计划。
TcPlan buildTcPlan(TcConfig c) {
  final errors = validateTc(c);
  final warnings = <String>[];
  if (errors.isNotEmpty) {
    return TcPlan(
      errors: errors,
      warnings: warnings,
      add: const <String>[],
      view: const <String>[],
      clear: const <String>[],
      script: '',
    );
  }
  final dev = c.dev.trim();
  final ifb = c.ifbDev.trim();
  final ingress = c.direction == TcDirection.ingress;
  final target = ingress ? ifb : dev;
  final handle = '${c.handle.trim().isEmpty ? '1' : c.handle.trim()}:';
  final add = <String>[];
  final view = <String>[];
  final clear = <String>[];

  warnings.add('need-root');
  if (c.mode != TcMode.htb) warnings.add('whole-dev');
  if (ingress) warnings.add('ifb-note');
  if (c.mode == TcMode.htb && c.filterKind != TcFilterKind.none) {
    warnings.add('htb-class-only');
  }
  warnings.add('not-persist');

  if (ingress) {
    add.add('ip link show $ifb >/dev/null 2>&1 || modprobe ifb numifbs=1');
    add.add('ip link set dev $ifb up');
    add.add('tc qdisc del dev $dev ingress 2>/dev/null || true');
    add.add('tc qdisc add dev $dev handle ffff: ingress');
    add.add(
      'tc filter add dev $dev parent ffff: protocol ip u32 match u32 0 0 action mirred egress redirect dev $ifb',
    );
    clear.add('tc qdisc del dev $dev ingress 2>/dev/null || true');
  }

  if (c.mode == TcMode.netem) {
    final parts = <String>[];
    if (c.delayMs != '') {
      parts.addAll(['delay', '${_intOf(c.delayMs)}ms']);
      if (c.jitterMs != '') parts.add('${_intOf(c.jitterMs)}ms');
    }
    if (c.lossPct != '') parts.addAll(['loss', '${c.lossPct.trim()}%']);
    if (c.duplicate != '') {
      parts.addAll(['duplicate', '${c.duplicate.trim()}%']);
    }
    if (c.corrupt != '') parts.addAll(['corrupt', '${c.corrupt.trim()}%']);
    if (c.reorder != '') {
      parts.addAll(['reorder', '${c.reorder.trim()}%']);
      if (c.gap != '') parts.add('${_intOf(c.gap)}');
    }
    if (c.netemLimit != '') parts.addAll(['limit', '${_intOf(c.netemLimit)}']);
    final params = parts.join(' ');
    add.add('tc qdisc add dev $target root netem $params');
    add.add(
      'tc qdisc change dev $target root netem $params    # 参数微调时用 change',
    );
  } else if (c.mode == TcMode.tbf) {
    final burstKbit = c.burstKb != ''
        ? _num(c.burstKb)
        : (toKbit(c.rate, c.rateUnit) / 100).round().clamp(10, 1 << 30);
    final latency = c.latencyMs != '' ? _intOf(c.latencyMs) : 400;
    add.add(
      'tc qdisc add dev $target root tbf rate ${_rateText(c.rate, c.rateUnit)} burst ${_trimNumber(burstKbit.toDouble())}kbit latency ${latency}ms',
    );
  } else {
    final rootRate = c.total != '' ? c.total : c.rate;
    final rootUnit = c.total != '' ? c.totalUnit : c.rateUnit;
    final ceilText = c.ceil != ''
        ? _rateText(c.ceil, c.ceilUnit)
        : _rateText(c.rate, c.rateUnit);
    final filtered = c.filterKind != TcFilterKind.none;
    final defaultClass = filtered
        ? (c.defaultClass.trim().isEmpty
              ? c.classId.trim()
              : c.defaultClass.trim())
        : c.classId.trim();
    add.add(
      'tc qdisc add dev $target root handle $handle htb default $defaultClass',
    );
    add.add(
      'tc class add dev $target parent $handle classid ${handle}1 htb rate ${_rateText(rootRate, rootUnit)} ceil ${_rateText(rootRate, rootUnit)}',
    );
    add.add(
      'tc class add dev $target parent ${handle}1 classid $handle${c.classId.trim()} htb rate ${_rateText(c.rate, c.rateUnit)} ceil $ceilText${c.prio.isNotEmpty ? ' prio ${c.prio.trim()}' : ''}',
    );
    if (c.sfq) {
      add.add(
        'tc qdisc add dev $target parent $handle${c.classId.trim()} handle ${c.classId.trim()}0: sfq perturb 10',
      );
    }
    if (filtered) {
      final limited = toKbit(c.rate, c.rateUnit);
      final rest = toKbit(rootRate, rootUnit) - limited;
      add.add(
        'tc class add dev $target parent ${handle}1 classid $handle$defaultClass htb rate ${formatKbit(rest > 0 ? rest : toKbit(rootRate, rootUnit), rootUnit)} ceil ${_rateText(rootRate, rootUnit)}',
      );
      if (c.sfq) {
        add.add(
          'tc qdisc add dev $target parent $handle$defaultClass handle ${defaultClass}0: sfq perturb 10',
        );
      }
      final prio = c.prio.trim().isEmpty ? '1' : c.prio.trim();
      if (c.filterKind == TcFilterKind.port) {
        final m = c.filterProto == 'ip'
            ? 'match ip dport ${c.filterPort.trim()} 0xffff'
            : 'match ip protocol ${c.filterProto == 'tcp' ? '6' : '17'} 0xff match ip dport ${c.filterPort.trim()} 0xffff';
        add.add(
          'tc filter add dev $target protocol ip parent ${handle}0 prio $prio u32 $m flowid $handle${c.classId.trim()}',
        );
      } else if (c.filterKind == TcFilterKind.ip) {
        add.add(
          'tc filter add dev $target protocol ip parent ${handle}0 prio $prio u32 match ip dst ${c.filterIp.trim()} flowid $handle${c.classId.trim()}',
        );
      } else {
        final proto = c.filterProto == 'tcp'
            ? '6'
            : c.filterProto == 'udp'
            ? '17'
            : '1';
        add.add(
          'tc filter add dev $target protocol ip parent ${handle}0 prio $prio u32 match ip protocol $proto 0xff flowid $handle${c.classId.trim()}',
        );
      }
    }
    clear.add('tc qdisc del dev $target root 2>/dev/null || true');
    clear.add(
      'tc filter del dev $target parent ${handle}0 2>/dev/null || true    # 也可只删分流规则',
    );
    clear.add(
      'tc class del dev $target parent ${handle}1 classid $handle${c.classId.trim()} 2>/dev/null || true    # 也可只删限速类',
    );
  }
  if (c.mode != TcMode.htb) {
    clear.add('tc qdisc del dev $target root 2>/dev/null || true');
  }
  if (ingress) {
    clear.add('ip link set dev $ifb down');
    clear.add('tc -s qdisc show dev $ifb    # 确认已清空 (无输出即成功)');
  }
  view.add('tc -s qdisc show dev $target');
  view.add('tc -s class show dev $target');
  view.add('tc filter show dev $target');
  if (ingress) view.add('tc -s qdisc show dev $dev');

  final script = [
    '#!/bin/bash',
    '# tc 流量控制脚本 (由 MagicTools「tc 规则」生成, 请用 root 执行)',
    'set -e',
    '',
    ...add,
    '',
    '# ---- 查看 ----',
    ...view,
    '',
    '# ---- 清除 ----',
    ...clear,
    '',
  ].join('\n');
  return TcPlan(
    errors: errors,
    warnings: warnings,
    add: add,
    view: view,
    clear: clear,
    script: script,
  );
}

void _set(TcConfig c, Map<String, Object> values) {
  for (final entry in values.entries) {
    switch (entry.key) {
      case 'dev':
        c.dev = entry.value as String;
      case 'mode':
        c.mode = entry.value as TcMode;
      case 'direction':
        c.direction = entry.value as TcDirection;
      case 'ifbDev':
        c.ifbDev = entry.value as String;
      case 'rate':
        c.rate = entry.value as String;
      case 'rateUnit':
        c.rateUnit = entry.value as TcRateUnit;
      case 'total':
        c.total = entry.value as String;
      case 'totalUnit':
        c.totalUnit = entry.value as TcRateUnit;
      case 'ceil':
        c.ceil = entry.value as String;
      case 'ceilUnit':
        c.ceilUnit = entry.value as TcRateUnit;
      case 'burstKb':
        c.burstKb = entry.value as String;
      case 'latencyMs':
        c.latencyMs = entry.value as String;
      case 'delayMs':
        c.delayMs = entry.value as String;
      case 'jitterMs':
        c.jitterMs = entry.value as String;
      case 'lossPct':
        c.lossPct = entry.value as String;
      case 'duplicate':
        c.duplicate = entry.value as String;
      case 'corrupt':
        c.corrupt = entry.value as String;
      case 'reorder':
        c.reorder = entry.value as String;
      case 'gap':
        c.gap = entry.value as String;
      case 'netemLimit':
        c.netemLimit = entry.value as String;
      case 'filterKind':
        c.filterKind = entry.value as TcFilterKind;
      case 'filterPort':
        c.filterPort = entry.value as String;
      case 'filterIp':
        c.filterIp = entry.value as String;
      case 'filterProto':
        c.filterProto = entry.value as String;
      case 'classId':
        c.classId = entry.value as String;
      case 'defaultClass':
        c.defaultClass = entry.value as String;
      case 'prio':
        c.prio = entry.value as String;
      case 'handle':
        c.handle = entry.value as String;
      case 'sfq':
        c.sfq = entry.value as bool;
    }
  }
}

/// 应用内置场景示例到现有配置（未涉及字段保持原值）。
void applyTcPreset(TcConfig c, TcPresetId id) {
  switch (id) {
    case TcPresetId.total10m:
      _set(c, {
        'dev': 'eth0',
        'mode': TcMode.htb,
        'direction': TcDirection.egress,
        'rate': '10',
        'rateUnit': TcRateUnit.mbit,
        'ceil': '10',
        'ceilUnit': TcRateUnit.mbit,
        'total': '10',
        'totalUnit': TcRateUnit.mbit,
        'filterKind': TcFilterKind.none,
        'classId': '10',
        'defaultClass': '30',
      });
    case TcPresetId.port80:
      _set(c, {
        'dev': 'eth0',
        'mode': TcMode.htb,
        'direction': TcDirection.egress,
        'total': '100',
        'totalUnit': TcRateUnit.mbit,
        'rate': '2',
        'rateUnit': TcRateUnit.mbit,
        'ceil': '4',
        'ceilUnit': TcRateUnit.mbit,
        'filterKind': TcFilterKind.port,
        'filterPort': '80',
        'filterProto': 'tcp',
        'classId': '10',
        'defaultClass': '30',
        'prio': '1',
      });
    case TcPresetId.ingress5m:
      _set(c, {
        'dev': 'eth0',
        'mode': TcMode.htb,
        'direction': TcDirection.ingress,
        'ifbDev': 'ifb0',
        'total': '5',
        'totalUnit': TcRateUnit.mbit,
        'rate': '5',
        'rateUnit': TcRateUnit.mbit,
        'ceil': '5',
        'ceilUnit': TcRateUnit.mbit,
        'filterKind': TcFilterKind.none,
      });
    case TcPresetId.mobile4g:
      _set(c, {
        'dev': 'eth0',
        'mode': TcMode.netem,
        'direction': TcDirection.egress,
        'delayMs': '100',
        'jitterMs': '20',
        'lossPct': '1',
      });
    case TcPresetId.weakNet:
      _set(c, {
        'dev': 'eth0',
        'mode': TcMode.netem,
        'direction': TcDirection.egress,
        'delayMs': '200',
        'jitterMs': '50',
        'lossPct': '5',
        'duplicate': '1',
        'reorder': '25',
      });
    case TcPresetId.tbf1m:
      _set(c, {
        'dev': 'eth0',
        'mode': TcMode.tbf,
        'direction': TcDirection.egress,
        'rate': '1',
        'rateUnit': TcRateUnit.mbit,
        'burstKb': '32',
        'latencyMs': '400',
      });
  }
}
