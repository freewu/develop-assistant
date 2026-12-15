import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「Keccak 哈希」卡片的多语言文案：名称与卖点。
const Map<AppLanguage, ToolText> kKeccakHashLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Keccak 哈希',
    '原始 Keccak-224/256/384/512（含以太坊使用的 Keccak-256）',
  ),
  AppLanguage.zhHant: ToolText(
    'Keccak 雜湊',
    '原始 Keccak-224/256/384/512（含以太坊使用的 Keccak-256）',
  ),
  AppLanguage.en: ToolText(
    'Keccak hash',
    'Original Keccak-224/256/384/512 (including Ethereum Keccak-256)',
  ),
  AppLanguage.ja: ToolText(
    'Keccak ハッシュ',
    'オリジナル Keccak-224/256/384/512（Ethereum の Keccak-256 を含む）',
  ),
  AppLanguage.es: ToolText(
    'Hash Keccak',
    'Keccak-224/256/384/512 original (incluido Keccak-256 de Ethereum)',
  ),
};
