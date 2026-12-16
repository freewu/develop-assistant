import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「.gitignore 生成」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kGitignoreGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('.gitignore 生成', '选择技术栈模板，一键生成并去重 .gitignore'),
  AppLanguage.zhHant: ToolText('.gitignore 產生', '選擇技術棧模板，一鍵產生並去重 .gitignore'),
  AppLanguage.en: ToolText(
    '.gitignore generator',
    'Pick stack templates to generate a deduplicated .gitignore',
  ),
  AppLanguage.ja: ToolText('.gitignore 生成', '技術スタックを選んで重複除去済みの .gitignore を生成'),
  AppLanguage.es: ToolText(
    'Generador .gitignore',
    'Elige plantillas de stack para generar un .gitignore sin duplicados',
  ),
};
