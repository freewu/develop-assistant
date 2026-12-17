import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kCidrOverlapLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('网段重叠批量检测器', '批量检测多个网段之间的重叠并给出重叠范围，可导出报告。'),
  AppLanguage.zhHant: ToolText('網段重疊批次檢測器', '批次檢測多個網段之間的重疊並給出重疊範圍，可匯出報告。'),
  AppLanguage.en: ToolText(
    'CIDR Overlap Detector',
    'Batch-detect overlaps among CIDR blocks, show overlap ranges and export a report.',
  ),
  AppLanguage.ja: ToolText(
    'CIDR 重複一括検出器',
    '複数の CIDR ブロック間の重複を一括検出し、重複範囲を表示してレポートを出力します。',
  ),
  AppLanguage.es: ToolText(
    'Detector de solapamiento CIDR',
    'Detecta en lote solapamientos entre bloques CIDR, muestra rangos y exporta un informe.',
  ),
};
