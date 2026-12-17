// ACL 规则助手：解析 Cisco 风格 ACL 行，转换地址，检测冲突并生成配置参考。
import '../netaddr.dart';

class AclAddress {
  const AclAddress({
    required this.kind,
    required this.ip,
    required this.wildcard,
    required this.text,
    required this.cidr,
  });

  final String kind;
  final int ip;
  final int wildcard;
  final String text;
  final String? cidr;
}

class AclRule {
  const AclRule({
    required this.line,
    required this.raw,
    required this.action,
    required this.protocol,
    required this.src,
    required this.dst,
    required this.portOp,
    required this.port,
  });

  final int line;
  final String raw;
  final String action;
  final String protocol;
  final AclAddress src;
  final AclAddress dst;
  final String? portOp;
  final String? port;
}

class AclConflict {
  const AclConflict({required this.a, required this.b, required this.reason});

  final int a;
  final int b;
  final String reason;
}

class AclError {
  const AclError({
    required this.line,
    required this.raw,
    required this.code,
    this.detail,
  });

  final int line;
  final String raw;
  final String code;
  final String? detail;
}

class AclParseResult {
  const AclParseResult({
    required this.rules,
    required this.errors,
    required this.conflicts,
  });

  final List<AclRule> rules;
  final List<AclError> errors;
  final List<AclConflict> conflicts;
}

String? _addrToCidr(int ip, int wildcard) {
  final prefix = maskToPrefix((~wildcard) & 0xffffffff);
  return prefix == null
      ? null
      : '${intToIpv4(ip & ((~wildcard) & 0xffffffff))}/$prefix';
}

AclAddress _makeWildcard(int ip, int wildcard) => AclAddress(
  kind: 'wildcard',
  ip: ip,
  wildcard: wildcard,
  text: '${intToIpv4(ip)} ${intToIpv4(wildcard)}',
  cidr: _addrToCidr(ip, wildcard),
);

const AclAddress _any = AclAddress(
  kind: 'any',
  ip: 0,
  wildcard: 0xffffffff,
  text: 'any',
  cidr: '0.0.0.0/0',
);

class _ParsedAddr {
  const _ParsedAddr(this.addr, this.next);

  final AclAddress addr;
  final int next;
}

_ParsedAddr? _parseAddress(List<String> tokens, int start) {
  if (start >= tokens.length) return null;
  final t = tokens[start];
  final lower = t.toLowerCase();
  if (lower == 'any') return _ParsedAddr(_any, start + 1);
  if (lower == 'host') {
    final ip = parseIpv4Int(start + 1 < tokens.length ? tokens[start + 1] : '');
    if (ip == null) return null;
    return _ParsedAddr(
      AclAddress(
        kind: 'host',
        ip: ip,
        wildcard: 0,
        text: 'host ${intToIpv4(ip)}',
        cidr: '${intToIpv4(ip)}/32',
      ),
      start + 2,
    );
  }
  final ip = parseIpv4Int(t);
  if (ip == null) return null;
  final next = start + 1 < tokens.length ? tokens[start + 1] : null;
  final wc = next != null ? parseIpv4Int(next) : null;
  if (wc != null) return _ParsedAddr(_makeWildcard(ip, wc), start + 2);
  return _ParsedAddr(
    AclAddress(
      kind: 'host',
      ip: ip,
      wildcard: 0,
      text: '${intToIpv4(ip)}/32',
      cidr: '${intToIpv4(ip)}/32',
    ),
    start + 1,
  );
}

bool _addressesOverlap(AclAddress a, AclAddress b) {
  final fixedA = (~a.wildcard) & 0xffffffff;
  final fixedB = (~b.wildcard) & 0xffffffff;
  return (((a.ip ^ b.ip) & fixedA & fixedB) & 0xffffffff) == 0;
}

/// 解析多行 ACL 规则（Cisco 风格：permit|deny proto src dst [eq port]）。
AclParseResult parseAcl(String text) {
  final rules = <AclRule>[];
  final errors = <AclError>[];
  final lines = text.split(RegExp(r'\r?\n'));
  for (var idx = 0; idx < lines.length; idx++) {
    final raw = lines[idx].trim();
    if (raw.isEmpty || raw.startsWith('#') || raw.startsWith('!')) continue;
    final tokens = raw.split(RegExp(r'\s+'));
    final action = tokens[0].toLowerCase();
    if (action != 'permit' && action != 'deny') {
      errors.add(AclError(line: idx + 1, raw: raw, code: 'invalidAction'));
      continue;
    }
    final protocol = tokens.length > 1 ? tokens[1].toLowerCase() : '';
    if (protocol.isEmpty) {
      errors.add(AclError(line: idx + 1, raw: raw, code: 'missingProtocol'));
      continue;
    }
    final srcParsed = _parseAddress(tokens, 2);
    if (srcParsed == null) {
      errors.add(AclError(line: idx + 1, raw: raw, code: 'invalidSrc'));
      continue;
    }
    final dstParsed = _parseAddress(tokens, srcParsed.next);
    if (dstParsed == null) {
      errors.add(AclError(line: idx + 1, raw: raw, code: 'invalidDst'));
      continue;
    }
    var i = dstParsed.next;
    String? portOp;
    String? port;
    final op = i < tokens.length ? tokens[i].toLowerCase() : '';
    if (const ['eq', 'neq', 'gt', 'lt', 'range'].contains(op)) {
      portOp = op;
      if (op == 'range') {
        if (i + 2 >= tokens.length) {
          errors.add(AclError(line: idx + 1, raw: raw, code: 'rangeNeedsTwoPorts'));
          continue;
        }
        port = '${tokens[i + 1]}-${tokens[i + 2]}';
        i += 3;
      } else {
        if (i + 1 >= tokens.length) {
          errors.add(AclError(line: idx + 1, raw: raw, code: 'missingPort', detail: op));
          continue;
        }
        port = tokens[i + 1];
        i += 2;
      }
    }
    if (i < tokens.length) {
      errors.add(
        AclError(
          line: idx + 1,
          raw: raw,
          code: 'unknownTail',
          detail: tokens.sublist(i).join(' '),
        ),
      );
      continue;
    }
    rules.add(
      AclRule(
        line: idx + 1,
        raw: raw,
        action: action,
        protocol: protocol,
        src: srcParsed.addr,
        dst: dstParsed.addr,
        portOp: portOp,
        port: port,
      ),
    );
  }

  final conflicts = <AclConflict>[];
  for (var i = 0; i < rules.length; i++) {
    for (var j = i + 1; j < rules.length; j++) {
      final a = rules[i];
      final b = rules[j];
      if (a.action == b.action) continue;
      final protoMatch =
          a.protocol == b.protocol || a.protocol == 'ip' || b.protocol == 'ip';
      if (!protoMatch) continue;
      if (!_addressesOverlap(a.src, b.src) || !_addressesOverlap(a.dst, b.dst)) {
        continue;
      }
      final portMatch =
          (a.port == null && a.portOp == null) ||
          (b.port == null && b.portOp == null) ||
          (a.port == b.port && a.portOp == b.portOp);
      if (!portMatch) continue;
      conflicts.add(AclConflict(a: a.line, b: b.line, reason: 'overlap'));
    }
  }
  return AclParseResult(rules: rules, errors: errors, conflicts: conflicts);
}

/// 生成 Cisco 与华为配置参考。
String buildAclConfig(List<AclRule> rules, String vendor) {
  if (rules.isEmpty) return '';
  if (vendor == 'cisco') {
    return rules
        .map(
          (r) =>
              'access-list 100 ${r.action} ${r.protocol} ${r.src.text} ${r.dst.text}${r.portOp != null && r.port != null ? ' ${r.portOp} ${r.port}' : ''}',
        )
        .join('\n');
  }
  final lines = <String>['acl number 3000'];
  for (var idx = 0; idx < rules.length; idx++) {
    final r = rules[idx];
    final srcPart = r.src.text == 'any'
        ? 'source any'
        : 'source ${r.src.text.replaceFirst(RegExp(r'^host '), '')}';
    final dstPart = r.dst.text == 'any'
        ? 'destination any'
        : 'destination ${r.dst.text.replaceFirst(RegExp(r'^host '), '')}';
    final portPart =
        r.portOp != null && r.port != null ? ' destination-port ${r.portOp} ${r.port}' : '';
    lines.add(
      ' rule ${(idx + 1) * 5} ${r.action} ${r.protocol} $srcPart $dstPart$portPart',
    );
  }
  return lines.join('\n');
}

const String kAclSample = '''permit tcp 192.168.1.0 0.0.0.255 any eq 80
deny ip 192.168.1.0 0.0.0.255 10.0.0.0 0.255.255.255
permit ip 192.168.1.128 0.0.0.127 any
host any-invalid''';
