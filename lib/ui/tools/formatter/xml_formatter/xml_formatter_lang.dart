import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「XML 格式化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kXmlFormatterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('XML 格式化', '美化与压缩，保留注释、CDATA 与处理指令'),
  AppLanguage.zhHant: ToolText('XML 格式化', '美化與壓縮，保留註解、CDATA 與處理指令'),
  AppLanguage.en: ToolText(
    'XML formatter',
    'Beautify or minify, keeping comments, CDATA and declarations',
  ),
  AppLanguage.ja: ToolText('XML フォーマット', '整形・圧縮、コメント・CDATA・宣言を保持'),
  AppLanguage.es: ToolText(
    'Formato XML',
    'Embellece o minifica conservando comentarios, CDATA y declaraciones',
  ),
};
