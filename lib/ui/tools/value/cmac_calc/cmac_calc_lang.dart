import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「CMAC 计算」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueCmacCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'CMAC 计算',
    'RFC 4493 / SP 800-38B AES-CMAC, 支持 AES-128/192/256',
  ),
  AppLanguage.zhHant: ToolText(
    'CMAC 計算',
    'RFC 4493 / SP 800-38B AES-CMAC, 支援 AES-128/192/256',
  ),
  AppLanguage.en: ToolText(
    'CMAC Calculator',
    'RFC 4493 / SP 800-38B AES-CMAC with AES-128/192/256',
  ),
  AppLanguage.ja: ToolText(
    'CMAC 計算',
    'RFC 4493 / SP 800-38B AES-CMAC、AES-128/192/256 に対応',
  ),
  AppLanguage.es: ToolText(
    'Calculadora CMAC',
    'AES-CMAC RFC 4493 / SP 800-38B con AES-128/192/256',
  ),
};
