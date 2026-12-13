import '../../../l10n/app_language.dart';
import '../tool_info.dart';

/// 「脚手架」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kScaffoldLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('脚手架', '外架、里架与满堂架的面积和材料用量'),
  AppLanguage.zhHant: ToolText('鷹架', '外架、裡架與滿堂架的面積和材料用量'),
  AppLanguage.en: ToolText(
    'Scaffolding',
    'Scaffold areas and steel tube quantities',
  ),
  AppLanguage.ja: ToolText('足場', '外足場・内足場・本設足場の面積と材料量'),
  AppLanguage.es: ToolText(
    'Andamios',
    'Áreas de andamio y cantidad de material',
  ),
};
