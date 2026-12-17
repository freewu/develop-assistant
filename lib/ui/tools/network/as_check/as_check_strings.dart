import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class AsCheckStrings {
  const AsCheckStrings(this.language);

  final AppLanguage language;

  static AsCheckStrings get current => AsCheckStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入 AS 号（可批量，每行一个），支持 1234 / AS1234 / asdot 1.10；识别公有、私有、文档示例与保留值，并生成 BGP 配置参考。',
    '輸入 AS 號（可批次，每行一個），支援 1234 / AS1234 / asdot 1.10；識別公有、私有、文件範例與保留值，並產生 BGP 設定參考。',
    'Enter AS numbers (batch, one per line) in 1234 / AS1234 / asdot 1.10 forms; classify public, private, documentation and reserved, and generate a BGP config reference.',
    'AS 番号を入力（一括、1 行 1 件、1234 / AS1234 / asdot 1.10 形式）。パブリック・プライベート・ドキュメント・予約を判別し、BGP 設定例を生成します。',
    'Introduce números AS (en lote, uno por línea) en formato 1234 / AS1234 / asdot 1.10; clasifica públicos, privados, documentación y reservados, y genera configuración BGP.',
  );
  String get inputLabel => _t('AS 号列表', 'AS 號清單', 'AS numbers', 'AS 番号リスト', 'Lista de números AS');
  String get results => _t('校验结果', '校驗結果', 'Results', '検証結果', 'Resultados');
  String get raw => _t('输入', '輸入', 'Input', '入力', 'Entrada');
  String get asn => 'ASN';
  String get asplain => _t('十进制', '十進位', 'asplain', '10 進数', 'asplain');
  String get asdot => 'asdot';
  String get kind => _t('类别', '類別', 'Type', '種別', 'Tipo');
  String get note => _t('说明', '說明', 'Note', '説明', 'Nota');
  String summaryText(int total, int valid, int invalid, int priv) => _t(
    '共 $total 个：有效 $valid，无效/保留 $invalid，私有 $priv',
    '共 $total 個：有效 $valid，無效/保留 $invalid，私有 $priv',
    'Total $total: $valid valid, $invalid invalid/reserved, $priv private',
    '合計 $total 件：有効 $valid、無効/予約 $invalid、プライベート $priv',
    'Total $total: $valid válidos, $invalid no válidos/reservados, $priv privados',
  );
  String get empty => _t('暂无 AS 号', '暫無 AS 號', 'No AS numbers', 'AS 番号なし', 'Sin números AS');
  String get bgpConfig => _t('BGP 配置参考', 'BGP 設定參考', 'BGP config reference', 'BGP 設定例', 'Configuración BGP');
  String get peerIp => _t('邻居 / Router ID IP', '鄰居 / Router ID IP', 'Neighbor / Router ID IP', 'ネイバー / Router ID IP', 'Vecino / Router ID IP');
  String get copyConfig => _t('复制配置', '複製設定', 'Copy config', '設定をコピー', 'Copiar configuración');
  String get vendorCisco => 'Cisco';
  String get vendorHuawei => _t('华为', '華為', 'Huawei', 'Huawei', 'Huawei');

  String kindLabel(String kind) => switch (kind) {
    'public' => _t('公有', '公有', 'Public', 'パブリック', 'Público'),
    'private' => _t('私有', '私有', 'Private', 'プライベート', 'Privado'),
    'documentation' => _t('文档示例', '文件範例', 'Documentation', 'ドキュメント', 'Documentación'),
    'reserved' => _t('保留', '保留', 'Reserved', '予約', 'Reservado'),
    _ => _t('无效', '無效', 'Invalid', '無効', 'No válido'),
  };

  String noteFor(AsRowKindView v) {
    if (v.asn == null) {
      return _t('AS 号格式或范围无效（可接受 1234、AS1234 或 asdot 1.10）', 'AS 號格式或範圍無效（可接受 1234、AS1234 或 asdot 1.10）', 'Invalid AS format or range (accepts 1234, AS1234 or asdot 1.10)', 'AS 番号の形式または範囲が無効（1234、AS1234、asdot 1.10 に対応）', 'Formato o rango AS no válido (acepta 1234, AS1234 o asdot 1.10)');
    }
    final n = v.asn!;
    if (n == 0) return _t('AS 0 为保留值，不可用于 BGP 路由', 'AS 0 為保留值，不可用於 BGP 路由', 'AS 0 is reserved and cannot be used in BGP routing', 'AS 0 は予約値で、BGP ルーティングには使用できません', 'AS 0 es reservado y no puede usarse en enrutamiento BGP');
    if (n == 23456) return _t('AS 23456 为 AS_TRANS，用于 32 位 AS 过渡', 'AS 23456 為 AS_TRANS，用於 32 位 AS 過渡', 'AS 23456 is AS_TRANS, used during 32-bit AS transition', 'AS 23456 は AS_TRANS で、32 ビット AS の移行用です', 'AS 23456 es AS_TRANS, usado en la transición a AS de 32 bits');
    if (n == 4294967295) return _t('AS 4294967295 为保留值', 'AS 4294967295 為保留值', 'AS 4294967295 is reserved', 'AS 4294967295 は予約値です', 'AS 4294967295 está reservado');
    if (n >= 64512 && n <= 65534) return _t('16 位私有 AS (64512-65534)', '16 位私有 AS (64512-65534)', '16-bit private AS (64512-65534)', '16 ビットプライベート AS (64512-65534)', 'AS privado de 16 bits (64512-65534)');
    if (n >= 64496 && n <= 64511) return _t('文档示例保留范围 (RFC 5398: 64496-64511)', '文件範例保留範圍 (RFC 5398: 64496-64511)', 'Documentation range (RFC 5398: 64496-64511)', 'ドキュメント用範囲 (RFC 5398: 64496-64511)', 'Rango de documentación (RFC 5398: 64496-64511)');
    if (n == 65535) return _t('AS 65535 为保留值', 'AS 65535 為保留值', 'AS 65535 is reserved', 'AS 65535 は予約値です', 'AS 65535 está reservado');
    if (n >= 65536 && n <= 65551) return _t('32 位文档示例保留范围 (RFC 5398: 65536-65551)', '32 位文件範例保留範圍 (RFC 5398: 65536-65551)', '32-bit documentation range (RFC 5398: 65536-65551)', '32 ビットドキュメント用範囲 (RFC 5398: 65536-65551)', 'Rango de documentación de 32 bits (RFC 5398: 65536-65551)');
    if (n >= 4200000000 && n <= 4294967294) return _t('32 位私有 AS (4200000000-4294967294)', '32 位私有 AS (4200000000-4294967294)', '32-bit private AS (4200000000-4294967294)', '32 ビットプライベート AS (4200000000-4294967294)', 'AS privado de 32 bits (4200000000-4294967294)');
    if (n >= 65536) return _t('32 位公有 AS', '32 位公有 AS', '32-bit public AS', '32 ビットパブリック AS', 'AS público de 32 bits');
    return _t('16 位公有 AS (1-64511)', '16 位公有 AS (1-64511)', '16-bit public AS (1-64511)', '16 ビットパブリック AS (1-64511)', 'AS público de 16 bits (1-64511)');
  }
}

class AsRowKindView {
  const AsRowKindView(this.asn, this.kind);

  final int? asn;
  final String kind;
}

AsCheckStrings get asS => AsCheckStrings.current;
