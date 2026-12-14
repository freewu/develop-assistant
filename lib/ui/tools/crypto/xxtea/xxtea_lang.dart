import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「XXTEA 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kXxteaLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('XXTEA 加解密', 'Corrected Block TEA，16 字节密钥，输出 HEX / Base64'),
  AppLanguage.zhHant: ToolText('XXTEA 加解密', 'Corrected Block TEA，16 位元組密鑰，輸出 HEX / Base64'),
  AppLanguage.en: ToolText('XXTEA cipher', 'Corrected Block TEA with a 16-byte key, HEX / Base64 output'),
  AppLanguage.ja: ToolText('XXTEA 暗号', 'Corrected Block TEA、16 バイト鍵、HEX / Base64 出力'),
  AppLanguage.es: ToolText('Cifrado XXTEA', 'Corrected Block TEA con clave de 16 bytes y salida HEX / Base64'),
};
