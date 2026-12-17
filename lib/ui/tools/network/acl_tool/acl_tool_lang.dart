import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kAclToolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('ACL 规则助手', '解析 Cisco 风格 ACL 行，转换地址，检测冲突并生成配置参考。'),
  AppLanguage.zhHant: ToolText('ACL 規則助手', '解析 Cisco 風格 ACL 行，轉換位址，檢測衝突並產生設定參考。'),
  AppLanguage.en: ToolText(
    'ACL Rule Helper',
    'Parse Cisco-style ACL lines, convert addresses, detect conflicts and generate config references.',
  ),
  AppLanguage.ja: ToolText(
    'ACL ルールヘルパー',
    'Cisco 風 ACL 行を解析し、アドレス変換・競合検出・設定例生成を行います。',
  ),
  AppLanguage.es: ToolText(
    'Asistente de reglas ACL',
    'Analiza líneas ACL estilo Cisco, convierte direcciones, detecta conflictos y genera configuración de referencia.',
  ),
};
