import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「URL 编解码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kUrlLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('URL 编解码', '百分号编码，保留字符可选'),
  AppLanguage.zhHant: ToolText('URL 編解碼', '百分號編碼，保留字元可選'),
  AppLanguage.en: ToolText(
    'URL codec',
    'Percent-encoding, escape or keep reserved chars',
  ),
  AppLanguage.ja: ToolText('URL 変換', 'パーセントエンコード（予約文字の扱いを選択）'),
  AppLanguage.es: ToolText(
    'URL',
    'Codificación por ciento, con o sin reservados',
  ),
};
