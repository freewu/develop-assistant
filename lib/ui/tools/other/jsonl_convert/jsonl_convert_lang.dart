import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「JSONL 转换」卡片的多语言文案。
const Map<AppLanguage, ToolText> kJsonlConvertLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('JSONL 转换', 'JSON 数组与 JSONL（每行一条 JSON）互转'),
  AppLanguage.zhHant: ToolText('JSONL 轉換', 'JSON 陣列與 JSONL（每列一筆 JSON）互轉'),
  AppLanguage.en: ToolText(
    'JSONL converter',
    'Convert between a JSON array and JSONL (one JSON per line)',
  ),
  AppLanguage.ja: ToolText('JSONL 変換', 'JSON 配列と JSONL（1 行 1 JSON）を相互変換'),
  AppLanguage.es: ToolText(
    'Conversor JSONL',
    'Convierte entre un arreglo JSON y JSONL (un JSON por línea)',
  ),
};
