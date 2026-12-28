import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kSysctlGenLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'Sysctl 参数生成 & 预览',
    '按场景挑选内核参数，实时预览 sysctl.d 配置与 sysctl -w 命令',
  ),
  AppLanguage.zhHant: ToolText(
    'Sysctl 參數產生與預覽',
    '依情境挑選核心參數，即時預覽 sysctl.d 設定與 sysctl -w 指令',
  ),
  AppLanguage.en: ToolText(
    'Sysctl Generator & Preview',
    'Pick kernel parameters by scenario and preview sysctl.d config and sysctl -w commands in real time',
  ),
  AppLanguage.ja: ToolText(
    'Sysctl パラメータ生成とプレビュー',
    'シナリオ別にカーネルパラメータを選び、sysctl.d 設定と sysctl -w コマンドを即時プレビュー',
  ),
  AppLanguage.es: ToolText(
    'Generador y vista previa de Sysctl',
    'Elige parámetros del núcleo por escenario y previsualiza la configuración sysctl.d y los comandos sysctl -w',
  ),
};
