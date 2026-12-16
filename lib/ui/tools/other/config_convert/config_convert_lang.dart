import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「配置转换」卡片的多语言文案。
const Map<AppLanguage, ToolText> kConfigConvertLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '配置转换',
    'JSON / YAML / TOML / INI / XML / Properties 互相转换',
  ),
  AppLanguage.zhHant: ToolText(
    '設定轉換',
    'JSON / YAML / TOML / INI / XML / Properties 互相轉換',
  ),
  AppLanguage.en: ToolText(
    'Config converter',
    'Convert between JSON / YAML / TOML / INI / XML / Properties',
  ),
  AppLanguage.ja: ToolText(
    '設定変換',
    'JSON / YAML / TOML / INI / XML / Properties を相互変換',
  ),
  AppLanguage.es: ToolText(
    'Conversor de configuración',
    'Convierte entre JSON / YAML / TOML / INI / XML / Properties',
  ),
};
