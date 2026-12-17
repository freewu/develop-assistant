import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kMaskBatchLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('掩码批量转换', '多行掩码批量互转子网掩码、反掩码与 CIDR。'),
  AppLanguage.zhHant: ToolText('遮罩批次轉換', '多行遮罩批次互轉子網路遮罩、反遮罩與 CIDR。'),
  AppLanguage.en: ToolText(
    'Batch Mask Converter',
    'Batch convert subnet masks, wildcard masks and CIDR prefixes line by line.',
  ),
  AppLanguage.ja: ToolText(
    'マスク一括変換',
    '複数行のマスクをサブネットマスク・ワイルドカード・CIDR に一括変換。',
  ),
  AppLanguage.es: ToolText(
    'Conversor de máscaras por lotes',
    'Convierte por lotes máscaras de subred, comodines y prefijos CIDR.',
  ),
};
