import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「BCC 校验」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueBccCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'BCC 校验',
    'BCC 异或校验：逐字节 XOR，支持 HEX / ASCII 与期望值比对',
  ),
  AppLanguage.zhHant: ToolText(
    'BCC 校驗',
    'BCC 異或校驗：逐位元組 XOR，支援 HEX / ASCII 與期望值比對',
  ),
  AppLanguage.en: ToolText(
    'BCC Checker',
    'Block Check Character XOR over bytes, with HEX / ASCII input and expected-value compare',
  ),
  AppLanguage.ja: ToolText(
    'BCC チェッカー',
    'バイトごとの XOR による BCC 計算。HEX / ASCII 入力と期待値比較に対応',
  ),
  AppLanguage.es: ToolText(
    'Verificador BCC',
    'BCC por XOR de bytes, con entrada HEX / ASCII y comparación con valor esperado',
  ),
};
