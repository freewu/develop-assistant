/// iptables 规则核心：解析、命令生成、默认策略/删除/保存指令与简单配置。
library;

enum IpOp { append, insert, delete, policy, newChain, flush, deleteChain, zero }

const Map<IpOp, String> kIpOpCodes = <IpOp, String>{
  IpOp.append: 'A',
  IpOp.insert: 'I',
  IpOp.delete: 'D',
  IpOp.policy: 'P',
  IpOp.newChain: 'N',
  IpOp.flush: 'F',
  IpOp.deleteChain: 'X',
  IpOp.zero: 'Z',
};

IpOp? ipOpFromCode(String code) {
  for (final entry in kIpOpCodes.entries) {
    if (entry.value == code) return entry.key;
  }
  return null;
}

/// 一条解析出来的规则。
class IpRule {
  IpRule({
    required this.index,
    required this.table,
    required this.op,
    this.chain = '',
    this.position,
    this.protocol = '',
    this.source = '',
    this.destination = '',
    this.inIface = '',
    this.outIface = '',
    this.sport = '',
    this.dport = '',
    List<String>? states,
    this.target = '',
    this.policy = '',
    Map<String, String>? args,
    this.comment = '',
    this.limit = '',
    this.limitBurst = '',
    this.icmpType = '',
    List<String>? unknown,
    required this.raw,
  }) : states = states ?? <String>[],
       args = args ?? <String, String>{},
       unknown = unknown ?? <String>[];

  int index;
  String table;
  IpOp op;
  String chain;
  int? position;
  String protocol;
  String source;
  String destination;
  String inIface;
  String outIface;
  String sport;
  String dport;
  List<String> states;
  String target;
  String policy;
  Map<String, String> args;
  String comment;
  String limit;
  String limitBurst;
  String icmpType;
  List<String> unknown;
  String raw;
}

class ParseResult {
  const ParseResult({required this.rules, required this.errors});
  final List<IpRule> rules;
  final List<String> errors;
}

/// 拆分参数：支持引号与反斜杠转义。
List<String> tokenizeArgs(String line) {
  final out = <String>[];
  var cur = StringBuffer();
  var quote = '';
  var has = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (quote.isNotEmpty) {
      if (ch == quote) {
        quote = '';
      } else if (ch == '\\' && quote == '"' && i + 1 < line.length) {
        cur.write(line[++i]);
      } else {
        cur.write(ch);
      }
      continue;
    }
    if (ch == '"' || ch == "'") {
      quote = ch;
      has = true;
      continue;
    }
    if (RegExp(r'\s').hasMatch(ch)) {
      if (has) {
        out.add(cur.toString());
        cur = StringBuffer();
        has = false;
      }
      continue;
    }
    has = true;
    cur.write(ch);
  }
  if (has) out.add(cur.toString());
  return out;
}

const Map<String, String> _longOpts = <String, String>{
  '--append': '-A',
  '--insert': '-I',
  '--delete': '-D',
  '--policy': '-P',
  '--new-chain': '-N',
  '--flush': '-F',
  '--delete-chain': '-X',
  '--zero': '-Z',
  '--list': '-L',
  '--table': '-t',
  '--protocol': '-p',
  '--source': '-s',
  '--src': '-s',
  '--destination': '-d',
  '--dst': '-d',
  '--in-interface': '-i',
  '--out-interface': '-o',
  '--jump': '-j',
  '--goto': '-g',
  '--match': '-m',
  '--source-port': '--sport',
  '--destination-port': '--dport',
  '--source-ports': '--sports',
  '--destination-ports': '--dports',
};

const Map<String, String> _argKeys = <String, String>{
  '--to-destination': 'toDestination',
  '--to-source': 'toSource',
  '--to-ports': 'toPorts',
  '--set-mark': 'setMark',
  '--log-prefix': 'logPrefix',
  '--log-level': 'logLevel',
  '--reject-with': 'rejectWith',
};

final RegExp _savePolicy = RegExp(r'^:\s*(\S+)\s+(\S+)\s*(\[\d+:\d+\])?$');

IpRule _makeRule({
  int index = 0,
  required String table,
  required IpOp op,
  required String raw,
  String chain = '',
  int? position,
  String protocol = '',
  String source = '',
  String destination = '',
  String inIface = '',
  String outIface = '',
  String sport = '',
  String dport = '',
  List<String>? states,
  String target = '',
  String policy = '',
  Map<String, String>? args,
  String comment = '',
  String limit = '',
  String limitBurst = '',
  String icmpType = '',
  List<String>? unknown,
}) => IpRule(
  index: index,
  table: table,
  op: op,
  chain: chain,
  position: position,
  protocol: protocol,
  source: source,
  destination: destination,
  inIface: inIface,
  outIface: outIface,
  sport: sport,
  dport: dport,
  states: states ?? <String>[],
  target: target,
  policy: policy,
  args: args ?? <String, String>{},
  comment: comment,
  limit: limit,
  limitBurst: limitBurst,
  icmpType: icmpType,
  unknown: unknown ?? <String>[],
  raw: raw,
);

IpRule? _parseTokens(List<String> toks, String defaultTable, String raw) {
  if (toks.isEmpty) return null;
  var table = defaultTable;
  var op = IpOp.append;
  var chain = '';
  int? position;
  var protocol = '';
  var source = '';
  var destination = '';
  var inIface = '';
  var outIface = '';
  var sport = '';
  var dport = '';
  var states = <String>[];
  var target = '';
  var policy = '';
  final args = <String, String>{};
  var comment = '';
  var limit = '';
  var limitBurst = '';
  var icmpType = '';
  final unknown = <String>[];
  var hasOp = false;
  String next(int i) => i + 1 < toks.length ? toks[i + 1] : '';

  for (var i = 0; i < toks.length; i++) {
    final tk = _longOpts[toks[i]] ?? toks[i];
    final val = next(i);
    switch (tk) {
      case '-t':
        table = val.isEmpty ? 'filter' : val;
        i++;
      case '-A' || '-I' || '-D' || '-P' || '-N' || '-F' || '-X' || '-Z':
        hasOp = true;
        op = ipOpFromCode(tk.substring(1))!;
        if (val.isNotEmpty && !val.startsWith('-')) {
          chain = val;
          i++;
        }
        if (op == IpOp.policy &&
            next(i).isNotEmpty &&
            !next(i).startsWith('-')) {
          policy = next(i).toUpperCase();
          target = policy;
          i++;
        }
        if ((op == IpOp.insert || op == IpOp.delete) &&
            RegExp(r'^\d+$').hasMatch(next(i))) {
          position = int.parse(next(i));
          i++;
        }
      case '-p':
        protocol = val;
        i++;
      case '-s':
        source = val;
        i++;
      case '-d':
        destination = val;
        i++;
      case '-i':
        inIface = val;
        i++;
      case '-o':
        outIface = val;
        i++;
      case '-m':
        if (protocol.isEmpty &&
            RegExp(r'^(tcp|udp|sctp|icmp)$').hasMatch(val)) {
          protocol = val;
        }
        i++;
      case '-j' || '-g':
        target = val;
        i++;
      case '--sport' || '--sports':
        sport = val;
        i++;
      case '--dport' || '--dports':
        dport = val;
        i++;
      case '--state' || '--ctstate':
        states = val
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
        i++;
      case '--icmp-type':
        icmpType = val;
        i++;
      case '--limit':
        limit = val;
        i++;
      case '--limit-burst':
        limitBurst = val;
        i++;
      case '--comment':
        comment = val;
        i++;
      case '!':
        break;
      default:
        final key = _argKeys[tk];
        if (key != null) {
          args[key] = val;
          i++;
        } else if (tk.startsWith('-')) {
          unknown.add(tk);
        }
    }
  }
  if (!hasOp) return null;
  return _makeRule(
    table: table,
    op: op,
    raw: raw,
    chain: chain,
    position: position,
    protocol: protocol,
    source: source,
    destination: destination,
    inIface: inIface,
    outIface: outIface,
    sport: sport,
    dport: dport,
    states: states,
    target: target,
    policy: policy,
    args: args,
    comment: comment,
    limit: limit,
    limitBurst: limitBurst,
    icmpType: icmpType,
    unknown: unknown,
  );
}

/// 解析 iptables 命令或 iptables-save 输出。
ParseResult parseIptables(String text) {
  final rules = <IpRule>[];
  final errors = <String>[];
  var table = 'filter';
  for (final rawLine in text.split(RegExp(r'\r?\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    if (line.startsWith('*')) {
      final t = line.substring(1).trim();
      table = t.isEmpty ? 'filter' : t;
      continue;
    }
    if (RegExp(r'^COMMIT\b', caseSensitive: false).hasMatch(line)) continue;
    final pol = _savePolicy.firstMatch(line);
    if (pol != null) {
      final chain = pol.group(1)!;
      final policy = pol.group(2)!.toUpperCase();
      rules.add(
        _makeRule(
          index: rules.length + 1,
          table: table,
          op: IpOp.policy,
          chain: chain,
          policy: policy,
          target: policy,
          raw: line,
        ),
      );
      continue;
    }
    var toks = tokenizeArgs(line);
    if (toks.isNotEmpty && toks.first == 'sudo') toks = toks.sublist(1);
    if (toks.isNotEmpty &&
        RegExp(r'^(ip6tables|iptables)$').hasMatch(toks.first)) {
      toks = toks.sublist(1);
    } else if (toks.length > 1 &&
        toks.first.contains('iptables') &&
        toks.first.startsWith('/')) {
      toks = toks.sublist(1);
    }
    final parsed = _parseTokens(toks, table, line);
    if (parsed == null) {
      errors.add(line);
      continue;
    }
    parsed.index = rules.length + 1;
    rules.add(parsed);
  }
  return ParseResult(rules: rules, errors: errors);
}

/// 生成配置。
class RuleConfig {
  RuleConfig({
    this.table = 'filter',
    this.op = IpOp.append,
    this.chain = 'INPUT',
    this.position = '1',
    this.protocol = '',
    this.source = '',
    this.destination = '',
    this.inIface = '',
    this.outIface = '',
    this.sport = '',
    this.dport = '',
    List<String>? states,
    this.target = 'ACCEPT',
    Map<String, String>? args,
    this.limit = '',
    this.limitBurst = '',
    this.icmpType = '',
    this.comment = '',
    this.extra = '',
  }) : states = states ?? <String>[],
       args = args ?? <String, String>{};

  String table;
  IpOp op;
  String chain;
  String position;
  String protocol;
  String source;
  String destination;
  String inIface;
  String outIface;
  String sport;
  String dport;
  List<String> states;
  String target;
  Map<String, String> args;
  String limit;
  String limitBurst;
  String icmpType;
  String comment;
  String extra;
}

RuleConfig ruleToConfig(IpRule r) => RuleConfig(
  table: r.table,
  op: r.op,
  chain: r.chain,
  position: '${r.position ?? 1}',
  protocol: r.protocol,
  source: r.source,
  destination: r.destination,
  inIface: r.inIface,
  outIface: r.outIface,
  sport: r.sport,
  dport: r.dport,
  states: List<String>.from(r.states),
  target: r.target,
  args: Map<String, String>.from(r.args),
  limit: r.limit,
  limitBurst: r.limitBurst,
  icmpType: r.icmpType,
  comment: r.comment,
);

const Map<IpOp, String> opShort = <IpOp, String>{
  IpOp.append: '-A',
  IpOp.insert: '-I',
  IpOp.delete: '-D',
  IpOp.policy: '-P',
  IpOp.newChain: '-N',
  IpOp.flush: '-F',
  IpOp.deleteChain: '-X',
  IpOp.zero: '-Z',
};

bool _isIpv4(String v) {
  final m = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?:\/(\d{1,2}))?$',
  ).firstMatch(v);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(m.group(i)!) > 255) return false;
  }
  if (m.group(5) == null) return true;
  return int.parse(m.group(5)!) <= 32;
}

bool _isIpv6(String v) =>
    RegExp(r'^[0-9a-fA-F:]+(?:\/\d{1,3})?$').hasMatch(v) && v.contains(':');

bool _isHostname(String v) =>
    RegExp(
      r'^[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?)*$',
    ).hasMatch(v) &&
    RegExp(r'[A-Za-z]').hasMatch(v);

bool isValidAddress(String v) =>
    v.isEmpty || _isIpv4(v) || _isIpv6(v) || _isHostname(v);

bool isValidAddressPort(String v) {
  if (v.isEmpty) return true;
  final br = RegExp(r'^\[([^\]]+)\](?::(\d+))?$').firstMatch(v);
  if (br != null) {
    return isValidAddress(br.group(1)!) &&
        (br.group(2) == null || isValidPort(br.group(2)!));
  }
  if (_isIpv4(v) || _isIpv6(v)) return true;
  final i = v.lastIndexOf(':');
  if (i > 0 &&
      RegExp(r'^\d+$').hasMatch(v.substring(i + 1)) &&
      isValidAddress(v.substring(0, i))) {
    return true;
  }
  return isValidAddress(v);
}

bool isValidPort(String v) {
  if (v.isEmpty) return true;
  return v.split(',').every((piece) {
    final p = piece.trim();
    if (RegExp(r'^\d{1,5}$').hasMatch(p)) {
      final n = int.parse(p);
      return n >= 1 && n <= 65535;
    }
    final m = RegExp(r'^(\d{1,5})?:(\d{1,5})?$').firstMatch(p);
    if (m == null || (m.group(1) == null && m.group(2) == null)) return false;
    final lo = m.group(1) == null ? 1 : int.parse(m.group(1)!);
    final hi = m.group(2) == null ? 65535 : int.parse(m.group(2)!);
    return lo >= 1 && hi <= 65535 && lo <= hi;
  });
}

bool _hasMultiPort(RuleConfig c) =>
    c.sport.contains(',') ||
    c.dport.contains(',') ||
    c.extra.contains('-m multiport') ||
    c.extra.contains('--dports') ||
    c.extra.contains('--sports');

bool _hasPositionOnly(RuleConfig c) =>
    c.op == IpOp.delete &&
    c.position.trim().isNotEmpty &&
    c.protocol.isEmpty &&
    c.source.isEmpty &&
    c.destination.isEmpty &&
    c.inIface.isEmpty &&
    c.outIface.isEmpty &&
    c.sport.isEmpty &&
    c.dport.isEmpty &&
    c.states.isEmpty;

/// 校验生成配置，返回错误码列表。
List<String> validateRule(RuleConfig c) {
  final errs = <String>[];
  if (c.table.trim().isEmpty) errs.add('table');
  if (c.chain.trim().isEmpty && c.op != IpOp.flush) errs.add('chain');
  if ((c.op == IpOp.insert || c.op == IpOp.delete) &&
      c.position.isNotEmpty &&
      !RegExp(r'^\d+$').hasMatch(c.position.trim())) {
    errs.add('position');
  }
  if (!isValidAddress(c.source.trim())) errs.add('source');
  if (!isValidAddress(c.destination.trim())) errs.add('destination');
  if (!isValidPort(c.sport.trim())) errs.add('sport');
  if (!isValidPort(c.dport.trim())) errs.add('dport');
  final needPortProto = (c.sport.trim().isNotEmpty || c.dport.trim().isNotEmpty)
      ? c.protocol
      : '';
  if (needPortProto.isNotEmpty &&
      !RegExp(r'^(tcp|udp|sctp|dccp)$').hasMatch(needPortProto) &&
      !_hasMultiPort(c)) {
    errs.add('port-proto');
  }
  if (const <IpOp>{IpOp.append, IpOp.insert, IpOp.delete}.contains(c.op) &&
      !_hasPositionOnly(c) &&
      c.target.trim().isEmpty) {
    errs.add('target');
  }
  if (c.op == IpOp.policy &&
      !RegExp(r'^(ACCEPT|DROP)$').hasMatch(c.target.trim().toUpperCase())) {
    errs.add('policy');
  }
  final rejectWith = c.args['rejectWith'] ?? '';
  if (rejectWith.isNotEmpty &&
      !RegExp(r'^(icmp-[\w-]+|tcp-reset|icmp6-[\w-]+)$').hasMatch(rejectWith)) {
    errs.add('reject-with');
  }
  final logLevel = c.args['logLevel'] ?? '';
  if (logLevel.isNotEmpty && !RegExp(r'^[0-7]$').hasMatch(logLevel)) {
    errs.add('log-level');
  }
  final setMark = c.args['setMark'] ?? '';
  if (setMark.isNotEmpty &&
      !RegExp(r'^(0x[0-9a-fA-F]+|\d+)(\/0x[0-9a-fA-F]+)?$').hasMatch(setMark)) {
    errs.add('set-mark');
  }
  final toDestination = c.args['toDestination'] ?? '';
  if (toDestination.isNotEmpty && !isValidAddressPort(toDestination)) {
    errs.add('to-destination');
  }
  final toSource = c.args['toSource'] ?? '';
  if (toSource.isNotEmpty && !isValidAddressPort(toSource)) {
    errs.add('to-source');
  }
  final toPorts = c.args['toPorts'] ?? '';
  if (toPorts.isNotEmpty &&
      !RegExp(r'^\d{1,5}([-,:]\d{1,5})?$').hasMatch(toPorts)) {
    errs.add('to-ports');
  }
  if (c.limit.isNotEmpty &&
      !RegExp(r'^\d+(\/(sec|second|min|minute|hour|day))?$')
          .hasMatch(c.limit)) {
    errs.add('limit');
  }
  if (c.limitBurst.isNotEmpty && !RegExp(r'^\d+$').hasMatch(c.limitBurst)) {
    errs.add('limit-burst');
  }
  if (c.comment.length > 256) errs.add('comment');
  if ((c.args['logPrefix'] ?? '').length > 29) errs.add('log-prefix');
  return errs;
}

String _quote(String v) => RegExp(r'''[\s"'|&;<>\\)(]''').hasMatch(v)
    ? '"${v.replaceAllMapped(RegExp(r'["\\]'), (m) => '\\${m[0]}')}"'
    : v;

const Map<String, List<String>> targetArgOrder = <String, List<String>>{
  'DNAT': <String>['toDestination'],
  'SNAT': <String>['toSource'],
  'REDIRECT': <String>['toPorts'],
  'MASQUERADE': <String>['toPorts'],
  'LOG': <String>['logPrefix', 'logLevel'],
  'REJECT': <String>['rejectWith'],
  'MARK': <String>['setMark'],
};

const Map<String, String> targetArgFlags = <String, String>{
  'toDestination': '--to-destination',
  'toSource': '--to-source',
  'toPorts': '--to-ports',
  'setMark': '--set-mark',
  'logPrefix': '--log-prefix',
  'logLevel': '--log-level',
  'rejectWith': '--reject-with',
};

String _buildBody(RuleConfig c) {
  final body = <String>[];
  final multi = _hasMultiPort(c);
  if (c.op == IpOp.policy) {
    return '${c.chain} ${c.target.trim().toUpperCase()}';
  }
  if (c.op == IpOp.newChain ||
      c.op == IpOp.deleteChain ||
      c.op == IpOp.zero ||
      c.op == IpOp.flush) {
    return c.chain;
  }
  if (c.op == IpOp.delete && _hasPositionOnly(c)) {
    return '${c.chain} ${c.position.trim()}';
  }

  final proto = c.protocol.trim().isNotEmpty
      ? c.protocol.trim()
      : (multi ? 'tcp' : '');
  body.add(c.chain.trim());
  if (c.op == IpOp.insert && c.position.trim().isNotEmpty) {
    body.add(c.position.trim());
  }
  if (c.inIface.trim().isNotEmpty) body.addAll(['-i', c.inIface.trim()]);
  if (c.outIface.trim().isNotEmpty) body.addAll(['-o', c.outIface.trim()]);
  if (proto.isNotEmpty) body.addAll(['-p', proto]);
  if (c.source.trim().isNotEmpty) body.addAll(['-s', c.source.trim()]);
  if (c.destination.trim().isNotEmpty) {
    body.addAll(['-d', c.destination.trim()]);
  }
  if (c.icmpType.trim().isNotEmpty) {
    body.addAll(['--icmp-type', c.icmpType.trim()]);
  }
  if (multi) {
    body.addAll(['-m', 'multiport']);
    if (c.sport.trim().isNotEmpty) body.addAll(['--sports', c.sport.trim()]);
    if (c.dport.trim().isNotEmpty) body.addAll(['--dports', c.dport.trim()]);
  } else {
    if (c.sport.trim().isNotEmpty) body.addAll(['--sport', c.sport.trim()]);
    if (c.dport.trim().isNotEmpty) body.addAll(['--dport', c.dport.trim()]);
  }
  if (c.states.isNotEmpty) {
    body.addAll(['-m', 'state', '--state', c.states.join(',')]);
  }
  if (c.limit.trim().isNotEmpty) {
    body.addAll(['-m', 'limit', '--limit', c.limit.trim()]);
    if (c.limitBurst.trim().isNotEmpty) {
      body.addAll(['--limit-burst', c.limitBurst.trim()]);
    }
  }
  if (c.extra.trim().isNotEmpty) body.add(c.extra.trim());
  if (c.comment.trim().isNotEmpty) {
    body.addAll(['-m', 'comment', '--comment', _quote(c.comment.trim())]);
  }
  if (c.op != IpOp.delete || !_hasPositionOnly(c)) {
    body.addAll(['-j', c.target.trim()]);
    final spec = targetArgOrder[c.target.trim()];
    if (spec != null) {
      for (final key in spec) {
        final raw = c.args[key] ?? '';
        final v = key == 'logPrefix' ? raw : raw.trim();
        if (v.isEmpty) continue;
        body.addAll([targetArgFlags[key]!, _quote(v)]);
      }
    }
  }
  return body.join(' ');
}

RuleConfig cloneRuleConfig(
  RuleConfig c, {
  IpOp? op,
  String? position,
  String? target,
  String? chain,
}) => RuleConfig(
  table: c.table,
  op: op ?? c.op,
  chain: chain ?? c.chain,
  position: position ?? c.position,
  protocol: c.protocol,
  source: c.source,
  destination: c.destination,
  inIface: c.inIface,
  outIface: c.outIface,
  sport: c.sport,
  dport: c.dport,
  states: List<String>.from(c.states),
  target: target ?? c.target,
  args: Map<String, String>.from(c.args),
  limit: c.limit,
  limitBurst: c.limitBurst,
  icmpType: c.icmpType,
  comment: c.comment,
  extra: c.extra,
);

String buildIptablesCommand(RuleConfig c) {
  final table = c.table.trim().isEmpty ? 'filter' : c.table.trim();
  return 'iptables -t $table ${opShort[c.op]} ${_buildBody(c)}'.trim();
}

String buildRestoreLine(RuleConfig c) {
  if (c.op != IpOp.append && c.op != IpOp.insert && c.op != IpOp.delete) {
    return '';
  }
  if (c.op == IpOp.delete && !_hasPositionOnly(c) && c.target.trim().isEmpty) {
    return '';
  }
  if (c.op == IpOp.insert) {
    final copy = cloneRuleConfig(c, op: IpOp.append, position: '');
    return '-A ${_buildBody(copy)}';
  }
  return '-${kIpOpCodes[c.op]} ${_buildBody(c)}';
}

class RulePlan {
  const RulePlan({
    required this.errors,
    required this.warnings,
    required this.command,
    required this.restoreLine,
    required this.view,
    required this.remove,
    required this.persist,
  });
  final List<String> errors;
  final List<String> warnings;
  final String command;
  final String restoreLine;
  final List<String> view;
  final List<String> remove;
  final List<String> persist;
}

RulePlan buildRulePlan(RuleConfig c) {
  final errors = validateRule(c);
  final warnings = <String>[];
  final table = c.table.trim().isEmpty ? 'filter' : c.table.trim();
  final chain = c.chain.trim().isEmpty ? 'INPUT' : c.chain.trim();
  if (errors.isNotEmpty) {
    return RulePlan(
      errors: errors,
      warnings: warnings,
      command: '',
      restoreLine: '',
      view: const <String>[],
      remove: const <String>[],
      persist: const <String>[],
    );
  }
  final command = buildIptablesCommand(c);
  final restoreLine = buildRestoreLine(c);
  if (c.op == IpOp.insert && c.position.trim().isEmpty) {
    warnings.add('insert-first');
  }
  if (c.op == IpOp.append) warnings.add('append-last');
  if (const <String>{'DNAT', 'SNAT', 'MASQUERADE'}.contains(c.target.trim()) &&
      table == 'nat') {
    warnings.add('forward');
  }
  if (table != 'filter' && (c.op == IpOp.flush || c.op == IpOp.deleteChain)) {
    warnings.add('custom-chain-table');
  }
  final view = <String>[
    'iptables -t $table -nL $chain --line-numbers',
    'iptables -t $table -S $chain',
    'iptables -t $table -nL -v',
  ];
  final remove = <String>[];
  if ((c.op == IpOp.append || c.op == IpOp.insert) &&
      c.target.trim().isNotEmpty) {
    final copy = cloneRuleConfig(c, op: IpOp.delete, position: '');
    remove.add(buildIptablesCommand(copy));
  }
  remove.add('iptables -t $table -D $chain 1    # 1 换成上面查到的规则行号');
  if (c.op == IpOp.newChain) remove.add('iptables -t $table -X $chain');
  if (c.op == IpOp.append || c.op == IpOp.insert || c.op == IpOp.delete) {
    remove.add('iptables -t $table -F $chain    # 清空整条链 (慎用)');
  }
  final persist = <String>[
    'iptables-save > /etc/iptables/rules.v4    # Debian/Ubuntu (需 iptables-persistent)',
    'netfilter-persistent save',
    'service iptables save    # CentOS 6 / RHEL 7 之前',
    'iptables-save | tee /tmp/rules.v4',
  ];
  return RulePlan(
    errors: errors,
    warnings: warnings,
    command: command,
    restoreLine: restoreLine,
    view: view,
    remove: remove,
    persist: persist,
  );
}

String buildIptablesScript(RulePlan plan) {
  if (plan.command.isEmpty) return '';
  return <String>[
    '#!/bin/bash',
    '# iptables 规则脚本 (请用 root 执行)',
    'set -e',
    '',
    plan.command,
    '',
    '# ---- 查看 ----',
    ...plan.view,
    '',
    '# ---- 删除 ----',
    ...plan.remove,
    '',
    '# ---- 保存 ----',
    ...plan.persist,
    '',
  ].join('\n');
}
