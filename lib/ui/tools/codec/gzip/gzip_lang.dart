import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Gzip 压缩」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kGzipLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Gzip 压缩', '文本 ↔ gzip 字节，Base64 / Hex 展示'),
  AppLanguage.zhHant: ToolText('Gzip 壓縮', '文字 ↔ gzip 位元組，Base64 / Hex 顯示'),
  AppLanguage.en: ToolText('Gzip', 'Text ↔ gzip bytes shown as Base64 or Hex'),
  AppLanguage.ja: ToolText('Gzip 圧縮', 'テキスト ↔ gzip バイト（Base64 / Hex）'),
  AppLanguage.es: ToolText('Gzip', 'Texto ↔ bytes gzip en Base64 o Hex'),
};
