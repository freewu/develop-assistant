import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kRegexTesterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('正则表达式', '常用正则预设、标志位与逐行匹配测试'),
  AppLanguage.zhHant: ToolText('正規表示式', '常用正規預設、旗標與逐行比對測試'),
  AppLanguage.en: ToolText(
    'Regex Tester',
    'Common regex presets, flags and line-by-line matching',
  ),
  AppLanguage.ja: ToolText('正規表現テスター', 'よく使う正規表現プリセット、フラグ、行ごとの一致テスト'),
  AppLanguage.es: ToolText(
    'Probador de expresiones regulares',
    'Presets comunes, flags y coincidencia línea por línea',
  ),
};
