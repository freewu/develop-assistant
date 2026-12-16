import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「JS 格式化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kJsFormatterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('JS 格式化', 'JavaScript 美化、压缩、混淆加密与逐层还原'),
  AppLanguage.zhHant: ToolText('JS 格式化', 'JavaScript 美化、壓縮、混淆加密與逐層還原'),
  AppLanguage.en: ToolText(
    'JS formatter',
    'Beautify, minify, obfuscate and restore JavaScript',
  ),
  AppLanguage.ja: ToolText('JS フォーマット', 'JavaScript の整形・圧縮・難読化・復元'),
  AppLanguage.es: ToolText(
    'Formato JS',
    'Embellece, minifica, ofusca y restaura JavaScript',
  ),
};
