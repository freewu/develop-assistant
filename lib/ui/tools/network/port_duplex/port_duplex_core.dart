// 端口速率双工看板：录入端口速率与双工，标出半双工与速率不匹配。

enum DuplexMode { full, half }

class PortRow {
  const PortRow({
    required this.port,
    required this.speed,
    required this.duplex,
    required this.halfDuplex,
    required this.speedMismatch,
    required this.status,
  });

  final String port;
  final int speed;
  final DuplexMode duplex;
  final bool halfDuplex;
  final bool speedMismatch;

  /// 'ok' | 'warning' | 'error'
  final String status;
}

class PortSummary {
  const PortSummary({
    required this.total,
    required this.ok,
    required this.halfDuplex,
    required this.speedMismatch,
  });

  final int total;
  final int ok;
  final int halfDuplex;
  final int speedMismatch;
}

class PortParseResult {
  const PortParseResult({
    required this.rows,
    required this.invalid,
    required this.summary,
    required this.expectedSpeed,
  });

  final List<PortRow> rows;
  final List<String> invalid;
  final PortSummary summary;
  final int expectedSpeed;
}

class ParsedPortLine {
  const ParsedPortLine({
    required this.port,
    required this.speed,
    required this.duplex,
  });

  final String port;
  final int speed;
  final DuplexMode duplex;
}

const String kPortSample = '''Gi0/1 1000 full
Gi0/2 100 full
Gi0/3 1000 half
Gi0/4 100 half
Gi0/5 1000 full''';

const List<int> kSpeedPresets = [
  10,
  100,
  1000,
  2500,
  10000,
  25000,
  40000,
  100000,
];

/// 解析单行 "端口 速率 双工"。
ParsedPortLine? parsePortLine(String line) {
  final parts = line
      .trim()
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.length < 3) return null;
  final port = parts[0];
  final speed = int.tryParse(parts[1]);
  if (port.isEmpty || speed == null || speed <= 0) return null;
  final d = parts[2].toLowerCase();
  if (d != 'full' && d != 'half' && d != 'f' && d != 'h') return null;
  return ParsedPortLine(
    port: port,
    speed: speed,
    duplex: (d == 'full' || d == 'f') ? DuplexMode.full : DuplexMode.half,
  );
}

/// 批量解析端口行，并按期望速率标注。
PortParseResult parsePortLines(String text, int expectedSpeed) {
  final rows = <PortRow>[];
  final invalid = <String>[];
  for (final raw in text.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final parsed = parsePortLine(line);
    if (parsed == null) {
      invalid.add(line);
      continue;
    }
    final halfDuplex = parsed.duplex == DuplexMode.half;
    final speedMismatch = parsed.speed != expectedSpeed;
    final status = speedMismatch ? 'error' : (halfDuplex ? 'warning' : 'ok');
    rows.add(
      PortRow(
        port: parsed.port,
        speed: parsed.speed,
        duplex: parsed.duplex,
        halfDuplex: halfDuplex,
        speedMismatch: speedMismatch,
        status: status,
      ),
    );
  }
  return PortParseResult(
    rows: rows,
    invalid: invalid,
    summary: PortSummary(
      total: rows.length,
      ok: rows.where((r) => r.status == 'ok').length,
      halfDuplex: rows.where((r) => r.halfDuplex).length,
      speedMismatch: rows.where((r) => r.speedMismatch).length,
    ),
    expectedSpeed: expectedSpeed,
  );
}

/// 速率显示。
String formatSpeed(int speed) {
  if (speed >= 1000) {
    return speed % 1000 == 0 ? '${speed ~/ 1000}G' : '${(speed / 1000).toStringAsFixed(1)}G';
  }
  return '${speed}M';
}
