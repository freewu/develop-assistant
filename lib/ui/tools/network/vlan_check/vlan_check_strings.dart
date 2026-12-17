import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class VlanCheckStrings {
  const VlanCheckStrings(this.language);

  final AppLanguage language;

  static VlanCheckStrings get current => VlanCheckStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '批量校验 VLAN ID（换行 / 逗号 / 空格分隔）：检查是否为 1-4094 的有效值、是否落在保留或扩展范围，并标出重复配置。',
    '批次校驗 VLAN ID（換行 / 逗號 / 空格分隔）：檢查是否為 1-4094 的有效值、是否落在保留或擴展範圍，並標出重複配置。',
    'Batch-validate VLAN IDs (newline/comma/space separated): check 1–4094 validity, reserved or extended ranges and duplicate entries.',
    'VLAN ID を一括検証（改行・カンマ・スペース区切り）：1～4094 の有効性、予約/拡張範囲、重複設定を指摘します。',
    'Valida VLAN ID en lote (separados por líneas, comas o espacios): comprueba rango 1–4094, rangos reservados o extendidos y duplicados.',
  );
  String get inputLabel => _t('VLAN ID 列表', 'VLAN ID 清單', 'VLAN IDs', 'VLAN ID 一覧', 'VLAN IDs');
  String get summary => _t('校验结果', '校驗結果', 'Summary', '検証結果', 'Resumen');
  String get vlan => 'VLAN';
  String get level => _t('范围', '範圍', 'Range', '範囲', 'Rango');
  String get note => _t('说明', '說明', 'Note', '説明', 'Nota');
  String get duplicate => _t('重复', '重複', 'Duplicate', '重複', 'Duplicado');
  String get yes => _t('是', '是', 'Yes', 'はい', 'Sí');
  String get no => _t('否', '否', 'No', 'いいえ', 'No');
  String get levelStandard => _t('标准', '標準', 'Standard', '標準', 'Estándar');
  String get levelReserved => _t('保留', '保留', 'Reserved', '予約', 'Reservado');
  String get levelExtended => _t('扩展', '擴展', 'Extended', '拡張', 'Extendido');
  String get levelInvalid => _t('无效', '無效', 'Invalid', '無効', 'No válido');
  String summaryText(
    int total,
    int valid,
    int invalid,
    int duplicates,
    int reserved,
  ) => _t(
    '共 $total 项：有效 $valid，无效 $invalid，重复 $duplicates，保留/扩展 $reserved',
    '共 $total 項：有效 $valid，無效 $invalid，重複 $duplicates，保留/擴展 $reserved',
    '$total items: $valid valid, $invalid invalid, $duplicates duplicate, $reserved reserved/extended',
    '合計 $total 件：有効 $valid、無効 $invalid、重複 $duplicates、予約/拡張 $reserved',
    '$total elementos: $valid válidos, $invalid no válidos, $duplicates duplicados, $reserved reservados/extendidos',
  );
  String get empty => _t('暂无 VLAN ID', '暫無 VLAN ID', 'No VLAN IDs', 'VLAN ID なし', 'Sin VLAN IDs');
}

VlanCheckStrings get vlanCheckS => VlanCheckStrings.current;
