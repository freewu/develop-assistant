import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「CRC 校验」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueCrcCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'CRC 校验',
    '内置 55 种 CRC 参数（3~64 位），实时计算 HEX / DEC / OCT / BIN',
  ),
  AppLanguage.zhHant: ToolText(
    'CRC 校驗',
    '內建 55 種 CRC 參數（3~64 位），即時計算 HEX / DEC / OCT / BIN',
  ),
  AppLanguage.en: ToolText(
    'CRC Checker',
    '55 built-in CRC algorithms (3–64 bit) with live HEX / DEC / OCT / BIN output',
  ),
  AppLanguage.ja: ToolText(
    'CRC チェッカー',
    '55 種の CRC アルゴリズム（3〜64 ビット）を内蔵。HEX / DEC / OCT / BIN を即時計算',
  ),
  AppLanguage.es: ToolText(
    'Verificador CRC',
    '55 algoritmos CRC integrados (3–64 bits) con salida HEX / DEC / OCT / BIN',
  ),
};
