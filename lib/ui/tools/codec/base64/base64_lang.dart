import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Base64 编解码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kBase64Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Base64 编解码', '标准 / URL 安全两种字母表'),
  AppLanguage.zhHant: ToolText('Base64 編解碼', '標準 / URL 安全兩種字母表'),
  AppLanguage.en: ToolText('Base64', 'Standard or URL-safe alphabet'),
  AppLanguage.ja: ToolText('Base64 変換', '標準 / URL セーフの 2 種類'),
  AppLanguage.es: ToolText('Base64', 'Alfabeto estándar o URL-safe'),
};
