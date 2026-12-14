import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「AES 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kAesLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('AES 加解密', 'AES-128/192/256，CBC / GCM / CFB / CTR / OFB / ECB'),
  AppLanguage.zhHant: ToolText('AES 加解密', 'AES-128/192/256，CBC / GCM / CFB / CTR / OFB / ECB'),
  AppLanguage.en: ToolText('AES', 'AES-128/192/256 with CBC / GCM / CFB / CTR / OFB / ECB'),
  AppLanguage.ja: ToolText('AES 暗号', 'AES-128/192/256、CBC / GCM / CFB / CTR / OFB / ECB'),
  AppLanguage.es: ToolText('AES', 'AES-128/192/256 con CBC / GCM / CFB / CTR / OFB / ECB'),
};
