import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kCssColorsLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('CSS 配色', '中国传统色、日式配色、CSS 色表等色卡，单击复制多种颜色格式'),
  AppLanguage.zhHant: ToolText('CSS 配色', '中國傳統色、日式配色、CSS 色表等色卡，點擊複製多種顏色格式'),
  AppLanguage.en: ToolText(
    'CSS Colors',
    'Color palettes incl. Chinese, Japanese, RAL and CSS; click a swatch to copy',
  ),
  AppLanguage.ja: ToolText('CSS カラー', '中国伝統色・和色・RAL・CSS 色見本。クリックで各種形式をコピー'),
  AppLanguage.es: ToolText(
    'Colores CSS',
    'Paletas china, japonesa, RAL y CSS; haz clic para copiar en varios formatos',
  ),
};
