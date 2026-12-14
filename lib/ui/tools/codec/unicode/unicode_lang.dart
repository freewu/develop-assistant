import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Unicode 实体」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kUnicodeLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Unicode 实体', '文本与 &#nnn; 实体互转'),
  AppLanguage.zhHant: ToolText('Unicode 實體', '文字與 &#nnn; 實體互轉'),
  AppLanguage.en: ToolText('Unicode entity', 'Text ↔ &#nnn; entities'),
  AppLanguage.ja: ToolText('Unicode 実体参照', 'テキスト ↔ &#nnn; 実体参照'),
  AppLanguage.es: ToolText('Entidades Unicode', 'Texto ↔ entidades &#nnn;'),
};
