import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Rabbit 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kRabbitLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Rabbit 加解密', 'RFC 4503 流密码，128 位密钥 + 64 位偏移量'),
  AppLanguage.zhHant: ToolText('Rabbit 加解密', 'RFC 4503 串流密碼，128 位密鑰 + 64 位偏移量'),
  AppLanguage.en: ToolText('Rabbit cipher', 'RFC 4503 stream cipher, 128-bit key with 64-bit IV'),
  AppLanguage.ja: ToolText('Rabbit 暗号', 'RFC 4503 ストリーム暗号、128 ビット鍵 + 64 ビット IV'),
  AppLanguage.es: ToolText('Cifrado Rabbit', 'Cifrado de flujo RFC 4503, clave de 128 bits con IV de 64 bits'),
};
