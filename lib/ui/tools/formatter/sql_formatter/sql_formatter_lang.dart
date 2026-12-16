import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「SQL 格式化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSqlFormatterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('SQL 格式化', '16 种方言，关键字大小写与三种对齐风格'),
  AppLanguage.zhHant: ToolText('SQL 格式化', '16 種方言，關鍵字大小寫與三種對齊風格'),
  AppLanguage.en: ToolText(
    'SQL formatter',
    '16 dialects, keyword casing and three indent styles',
  ),
  AppLanguage.ja: ToolText('SQL フォーマット', '16 方言、キーワードの大文字小文字と 3 種類の整列スタイル'),
  AppLanguage.es: ToolText(
    'Formato SQL',
    '16 dialectos, mayúsculas de palabras clave y tres estilos de alineación',
  ),
};
