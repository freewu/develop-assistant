import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「SM4 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kSm4Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('SM4 加解密', '国密 SM4（GB/T 32907），128 位密钥，CBC / ECB'),
  AppLanguage.zhHant: ToolText('SM4 加解密', '國密 SM4（GB/T 32907），128 位密鑰，CBC / ECB'),
  AppLanguage.en: ToolText('SM4 cipher', 'GB/T 32907 SM4 with 128-bit keys and CBC / ECB'),
  AppLanguage.ja: ToolText('SM4 暗号', 'GB/T 32907 SM4、128 ビット鍵、CBC / ECB'),
  AppLanguage.es: ToolText('Cifrado SM4', 'SM4 (GB/T 32907) con claves de 128 bits y CBC / ECB'),
};
