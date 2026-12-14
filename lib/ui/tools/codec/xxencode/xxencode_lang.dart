import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「XXencode」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kXxencodeLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('XXencode', '邮件附件编码，每行 45 字节'),
  AppLanguage.zhHant: ToolText('XXencode', '郵件附件編碼，每行 45 位元組'),
  AppLanguage.en: ToolText(
    'XXencode',
    'Mail attachment encoding, 45 bytes per line',
  ),
  AppLanguage.ja: ToolText('XXencode', 'メール添付の符号化、1 行 45 バイト'),
  AppLanguage.es: ToolText(
    'XXencode',
    'Codificación de adjuntos, 45 bytes por línea',
  ),
};
