import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kPortDuplexLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('端口速率双工看板', '录入端口速率与双工，标出半双工与速率不匹配。'),
  AppLanguage.zhHant: ToolText('連接埠速率雙工看板', '錄入連接埠速率與雙工，標出半雙工與速率不匹配。'),
  AppLanguage.en: ToolText(
    'Port Speed & Duplex Board',
    'Record port speed and duplex to flag half-duplex and speed mismatches.',
  ),
  AppLanguage.ja: ToolText(
    'ポート速度・デュプレックスボード',
    'ポートの速度とデュプレックスを入力し、半二重や速度不一致を指摘します。',
  ),
  AppLanguage.es: ToolText(
    'Panel de velocidad y dúplex de puerto',
    'Registra velocidad y dúplex de puertos para marcar half-duplex y desajustes de velocidad.',
  ),
};
