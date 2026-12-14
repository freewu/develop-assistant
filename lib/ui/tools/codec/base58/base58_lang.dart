import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Base58 编解码」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kBase58Lang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('Base58 编解码', '比特币字母表，无歧义字符'),
  AppLanguage.zhHant: ToolText('Base58 編解碼', '比特幣字母表，無歧義字元'),
  AppLanguage.en: ToolText('Base58', 'Bitcoin alphabet, no look-alikes'),
  AppLanguage.ja: ToolText('Base58 変換', 'ビットコイン字母、紛らわしい文字なし'),
  AppLanguage.es: ToolText(
    'Base58',
    'Alfabeto Bitcoin sin caracteres ambiguos',
  ),
};
