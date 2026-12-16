import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kNumberConvertLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('进制转换', '二进制 / 八进制 / 十进制 / 十六进制互转'),
  AppLanguage.zhHant: ToolText('進制轉換', '二進位 / 八進位 / 十進位 / 十六進位互轉'),
  AppLanguage.en: ToolText(
    'Number Base Converter',
    'Convert between binary, octal, decimal and hexadecimal',
  ),
  AppLanguage.ja: ToolText('進数変換', '2進数 / 8進数 / 10進数 / 16進数を相互変換'),
  AppLanguage.es: ToolText(
    'Conversor de bases numéricas',
    'Convierte entre binario, octal, decimal y hexadecimal',
  ),
};
