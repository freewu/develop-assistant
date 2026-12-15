import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

/// 「PPI 计算」卡片的多语言文案。
const Map<AppLanguage, ToolText> kValuePpiCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'PPI 计算',
    '分辨率 + 屏幕尺寸算 PPI，含 Pentile 等效 PPI 与常用屏幕预设',
  ),
  AppLanguage.zhHant: ToolText(
    'PPI 計算',
    '解析度 + 螢幕尺寸算 PPI，含 Pentile 等效 PPI 與常用螢幕預設',
  ),
  AppLanguage.en: ToolText(
    'PPI Calculator',
    'PPI from resolution and diagonal size, with Pentile equivalent and screen presets',
  ),
  AppLanguage.ja: ToolText('PPI 計算', '解像度と画面サイズから PPI を計算。Pentile 換算とプリセット付き'),
  AppLanguage.es: ToolText(
    'Calculadora PPI',
    'PPI a partir de resolución y diagonal, con Pentile equivalente y presets',
  ),
};
