import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「LRC 校验」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValueLrcCheckLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'LRC 校验',
    'LRC 纵向冗余校验：Modbus 补码 / 累加和，支持 HEX / ASCII 与期望值比对',
  ),
  AppLanguage.zhHant: ToolText(
    'LRC 校驗',
    'LRC 縱向冗餘校驗：Modbus 補碼 / 累加和，支援 HEX / ASCII 與期望值比對',
  ),
  AppLanguage.en: ToolText(
    'LRC Checker',
    'Longitudinal redundancy check: Modbus two\'s complement or sum, HEX / ASCII input and compare',
  ),
  AppLanguage.ja: ToolText(
    'LRC チェッカー',
    'LRC 計算（Modbus 補数 / 総和）。HEX / ASCII 入力と期待値比較に対応',
  ),
  AppLanguage.es: ToolText(
    'Verificador LRC',
    'LRC: complemento a dos Modbus o suma, entrada HEX / ASCII y comparación',
  ),
};
