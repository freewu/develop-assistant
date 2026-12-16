import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「JSON5 格式化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kJson5FormatterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('JSON5 格式化', '支持注释、尾逗号、单引号与无引号键名'),
  AppLanguage.zhHant: ToolText('JSON5 格式化', '支援註解、尾逗號、單引號與無引號鍵名'),
  AppLanguage.en: ToolText(
    'JSON5 formatter',
    'Supports comments, trailing commas, single quotes and unquoted keys',
  ),
  AppLanguage.ja: ToolText('JSON5 フォーマット', 'コメント・末尾カンマ・単一引用符・引用符なしキーに対応'),
  AppLanguage.es: ToolText(
    'Formato JSON5',
    'Admite comentarios, comas finales, comillas simples y claves sin comillas',
  ),
};
