import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「SHA3 / SHAKE 哈希」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kSha3HashLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'SHA3 / SHAKE 哈希',
    'FIPS 202 的 SHA3-224/256/384/512 与可扩展输出 SHAKE128/256',
  ),
  AppLanguage.zhHant: ToolText(
    'SHA3 / SHAKE 雜湊',
    'FIPS 202 的 SHA3-224/256/384/512 與可擴展輸出 SHAKE128/256',
  ),
  AppLanguage.en: ToolText(
    'SHA-3 / SHAKE hash',
    'FIPS 202 SHA3-224/256/384/512 plus extensible-output SHAKE128/256',
  ),
  AppLanguage.ja: ToolText(
    'SHA3 / SHAKE ハッシュ',
    'FIPS 202 の SHA3-224/256/384/512 と拡張出力 SHAKE128/256',
  ),
  AppLanguage.es: ToolText(
    'Hash SHA-3 / SHAKE',
    'SHA3-224/256/384/512 de FIPS 202 y salida extensible SHAKE128/256',
  ),
};
