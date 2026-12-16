import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「HTML 格式化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kHtmlFormatterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'HTML 格式化',
    '缩进美化与压缩，保留 script / style / pre 原文',
  ),
  AppLanguage.zhHant: ToolText(
    'HTML 格式化',
    '縮排美化與壓縮，保留 script / style / pre 原文',
  ),
  AppLanguage.en: ToolText(
    'HTML formatter',
    'Indent or minify, keeping script / style / pre raw text',
  ),
  AppLanguage.ja: ToolText(
    'HTML フォーマット',
    'インデント整形・圧縮、script / style / pre の原文を保持',
  ),
  AppLanguage.es: ToolText(
    'Formato HTML',
    'Indenta o minifica conservando el texto de script / style / pre',
  ),
};
