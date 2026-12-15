import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「原码/反码/补码计算」卡片的多语言文案。
const Map<AppLanguage, ToolText>
kValueComplementCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('原码/反码/补码计算', '1~64 位整数在十进制与原码 / 反码 / 补码之间互转'),
  AppLanguage.zhHant: ToolText('原碼/反碼/補碼計算', '1~64 位整數在十進位與原碼 / 反碼 / 補碼之間互轉'),
  AppLanguage.en: ToolText(
    'Complement Code Calculator',
    'Convert 1–64 bit integers between decimal and sign-magnitude / one\'s / two\'s complement',
  ),
  AppLanguage.ja: ToolText(
    '符号付き絶対値 / 補数計算',
    '1〜64 ビット整数を 10 進数と符号付き絶対値 / 1 の補数 / 2 の補数で相互変換',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de complementos',
    'Convierte enteros de 1–64 bits entre decimal, signo y magnitud, complemento a uno y a dos',
  ),
};
