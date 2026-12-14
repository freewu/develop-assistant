import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「SM2 加解密」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kSm2Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('SM2 加解密', '国密 GB/T 32918.4，HEX 密钥，C1C3C2 密文'),
  AppLanguage.zhHant: ToolText('SM2 加解密', '國密 GB/T 32918.4，HEX 密鑰，C1C3C2 密文'),
  AppLanguage.en: ToolText(
    'SM2 cipher',
    'Chinese GB/T 32918.4 with hex keys and C1C3C2 ciphertext',
  ),
  AppLanguage.ja: ToolText('SM2 暗号', '中国標準 GB/T 32918.4、HEX 鍵、C1C3C2 暗号文'),
  AppLanguage.es: ToolText(
    'Cifrado SM2',
    'Estándar GB/T 32918.4 con claves hex y texto cifrado C1C3C2',
  ),
};
