import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「ChaCha20 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kChacha20Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('ChaCha20 加解密', 'RFC 7539，32 字节密钥 + 12 字节 nonce'),
  AppLanguage.zhHant: ToolText('ChaCha20 加解密', 'RFC 7539，32 位元組金鑰 + 12 位元組 nonce'),
  AppLanguage.en: ToolText('ChaCha20', 'RFC 7539, 32-byte key with a 12-byte nonce'),
  AppLanguage.ja: ToolText('ChaCha20 暗号', 'RFC 7539、32 バイト鍵 + 12 バイト nonce'),
  AppLanguage.es: ToolText('ChaCha20', 'RFC 7539, clave de 32 bytes y nonce de 12'),
};
