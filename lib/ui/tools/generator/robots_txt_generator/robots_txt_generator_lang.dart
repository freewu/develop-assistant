import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText>
kRobotsTxtGeneratorLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('robots.txt 生成', '可视化配置爬虫抓取规则并导出 robots.txt'),
  AppLanguage.zhHant: ToolText('robots.txt 產生', '視覺化設定爬蟲抓取規則並匯出 robots.txt'),
  AppLanguage.en: ToolText(
    'robots.txt generator',
    'Visually build crawler rules and export robots.txt',
  ),
  AppLanguage.ja: ToolText(
    'robots.txt 生成',
    'クローラーのルールを視覚的に設定して robots.txt を出力',
  ),
  AppLanguage.es: ToolText(
    'Generador de robots.txt',
    'Configura reglas de rastreo y exporta robots.txt',
  ),
};
