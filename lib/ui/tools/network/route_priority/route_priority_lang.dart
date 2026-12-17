import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kRoutePriorityLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('路由优先级对比', '思科 AD 与华为优先级对比，支持排序与拖拽调整。'),
  AppLanguage.zhHant: ToolText('路由優先級對比', 'Cisco AD 與華為優先級對比，支援排序與拖曳調整。'),
  AppLanguage.en: ToolText(
    'Route Priority Comparison',
    'Compare Cisco AD and Huawei preference, with sorting and drag reordering.',
  ),
  AppLanguage.ja: ToolText(
    'ルート優先度比較',
    'Cisco AD と Huawei プレファレンスを比較し、並べ替えとドラッグ調整に対応します。',
  ),
  AppLanguage.es: ToolText(
    'Comparación de prioridad de rutas',
    'Compara AD de Cisco y preferencia de Huawei, con ordenación y arrastre.',
  ),
};
