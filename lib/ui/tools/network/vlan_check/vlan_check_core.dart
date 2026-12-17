// VLAN ID 校验：检查有效性、保留范围与重复。

class VlanRow {
  const VlanRow({
    required this.raw,
    required this.vlan,
    required this.valid,
    required this.level,
    required this.duplicate,
    required this.note,
  });

  final String raw;
  final int? vlan;
  final bool valid;

  /// 'standard' | 'reserved' | 'extended' | 'invalid'
  final String level;
  final bool duplicate;
  final String note;
}

class VlanCheckSummary {
  const VlanCheckSummary({
    required this.rows,
    required this.total,
    required this.valid,
    required this.invalid,
    required this.duplicates,
    required this.reserved,
  });

  final List<VlanRow> rows;
  final int total;
  final int valid;
  final int invalid;
  final int duplicates;
  final int reserved;
}

/// 校验单个 VLAN ID 原始文本。
VlanRow checkVlan(String raw) {
  final s = raw.trim();
  final vlan = RegExp(r'^\d+$').hasMatch(s) ? int.tryParse(s) : null;
  VlanRow make({
    required bool valid,
    required String level,
    required String note,
  }) => VlanRow(
    raw: s,
    vlan: vlan,
    valid: valid,
    level: level,
    duplicate: false,
    note: note,
  );
  if (vlan == null || vlan < 0 || vlan > 4095) {
    return make(
      valid: false,
      level: 'invalid',
      note: 'VLAN ID 必须是 1-4094 的整数',
    );
  }
  if (vlan == 0) {
    return make(valid: false, level: 'reserved', note: '0 为保留值 (仅用于优先级标记)');
  }
  if (vlan == 4095) {
    return make(valid: false, level: 'reserved', note: '4095 为保留值 (实现保留, 不可配置)');
  }
  if (vlan == 1) {
    return make(valid: true, level: 'standard', note: '默认 VLAN 1 (建议不要承载业务)');
  }
  if (vlan >= 1002 && vlan <= 1005) {
    return make(
      valid: true,
      level: 'reserved',
      note: 'Cisco 保留范围 (1002-1005 FDDI/Token Ring 默认 VLAN)',
    );
  }
  if (vlan >= 1006) {
    return make(
      valid: true,
      level: 'extended',
      note: '扩展范围 VLAN (需 802.1Q 与 VTP transparent 支持)',
    );
  }
  return make(valid: true, level: 'standard', note: '标准 VLAN 范围 (1-1001)');
}

/// 批量校验：支持换行 / 逗号 / 空格分隔。
VlanCheckSummary checkVlanBatch(String text) {
  final tokens = text
      .split(RegExp(r'[\s,;]+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final seen = <int, int>{};
  final rows = <VlanRow>[];
  for (final tok in tokens) {
    final base = checkVlan(tok);
    var duplicate = false;
    if (base.vlan != null) {
      final c = (seen[base.vlan] ?? 0) + 1;
      seen[base.vlan!] = c;
      duplicate = c > 1;
    }
    rows.add(
      VlanRow(
        raw: base.raw,
        vlan: base.vlan,
        valid: base.valid,
        level: base.level,
        duplicate: duplicate,
        note: base.note,
      ),
    );
  }
  return VlanCheckSummary(
    rows: rows,
    total: rows.length,
    valid: rows.where((r) => r.valid).length,
    invalid: rows.where((r) => !r.valid).length,
    duplicates: rows.where((r) => r.duplicate).length,
    reserved: rows
        .where((r) => r.level == 'reserved' || r.level == 'extended')
        .length,
  );
}

const String kVlanSample = '1\n10\n1002\n1006\n4094\n4095\n0\n9999\n10';
