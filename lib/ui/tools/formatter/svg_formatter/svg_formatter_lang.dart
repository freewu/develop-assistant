import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「SVG 格式化」卡片的多语言文案。
const Map<AppLanguage, ToolText> kSvgFormatterLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('SVG 格式化', '美化与压缩，清理注释、合并分组并缩短数值'),
  AppLanguage.zhHant: ToolText('SVG 格式化', '美化與壓縮，清理註解、合併群組並縮短數值'),
  AppLanguage.en: ToolText(
    'SVG formatter',
    'Beautify or compress, stripping comments, merging groups and shortening numbers',
  ),
  AppLanguage.ja: ToolText('SVG フォーマット', '整形・圧縮、コメント削除・グループ統合・数値短縮'),
  AppLanguage.es: ToolText(
    'Formato SVG',
    'Embellece o comprime, limpiando comentarios, fusionando grupos y acortando números',
  ),
};
