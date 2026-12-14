import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「UUencode」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kUuencodeLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('UUencode', 'UUCP 附件编码，每行 45 字节'),
  AppLanguage.zhHant: ToolText('UUencode', 'UUCP 附件編碼，每行 45 位元組'),
  AppLanguage.en: ToolText(
    'UUencode',
    'UUCP attachment encoding, 45 bytes per line',
  ),
  AppLanguage.ja: ToolText('UUencode', 'UUCP 添付の符号化、1 行 45 バイト'),
  AppLanguage.es: ToolText('UUencode', 'Codificación UUCP, 45 bytes por línea'),
};
