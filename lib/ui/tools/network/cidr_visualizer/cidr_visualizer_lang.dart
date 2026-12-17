import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kCidrVisualizerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('CIDR 地址空间可视化', '把网段画成地址空间色块，看出重叠与浪费。'),
  AppLanguage.zhHant: ToolText('CIDR 位址空間視覺化', '把網段畫成位址空間色塊，看出重疊與浪費。'),
  AppLanguage.en: ToolText(
    'CIDR Space Visualizer',
    'Draw CIDR blocks as address-space bars to spot overlaps and waste.',
  ),
  AppLanguage.ja: ToolText(
    'CIDR アドレス空間可視化',
    'CIDR をアドレス空間のバーで描画し、重複や無駄を可視化します。',
  ),
  AppLanguage.es: ToolText(
    'Visualizador de espacio CIDR',
    'Dibuja bloques CIDR como barras de espacio de direcciones para ver solapamientos y desperdicio.',
  ),
};
