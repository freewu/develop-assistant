import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「手册」卡片的多语言文案。
const Map<AppLanguage, ToolText> kHandbookLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('手册', 'Java / PHP / Python 教程与参考，全离线查阅'),
  AppLanguage.zhHant: ToolText('手冊', 'Java / PHP / Python 教學與參考，全離線查閱'),
  AppLanguage.en: ToolText(
    'Handbook',
    'Java / PHP / Python tutorials and references, fully offline',
  ),
  AppLanguage.ja: ToolText(
    'ハンドブック',
    'Java / PHP / Python のチュートリアルとリファレンスをオフラインで',
  ),
  AppLanguage.es: ToolText(
    'Manual',
    'Tutoriales y referencias de Java / PHP / Python, sin conexión',
  ),
};
