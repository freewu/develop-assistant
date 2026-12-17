import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kVlanVisualizerLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLAN 隔离可视化', '编排端口 VLAN 与 Trunk，画出广播域隔离。'),
  AppLanguage.zhHant: ToolText('VLAN 隔離視覺化', '編排連接埠 VLAN 與 Trunk，畫出廣播域隔離。'),
  AppLanguage.en: ToolText(
    'VLAN Isolation Visualizer',
    'Assign port VLANs and trunks to visualize broadcast domain isolation.',
  ),
  AppLanguage.ja: ToolText(
    'VLAN 分離可視化',
    'ポート VLAN と Trunk を設定し、ブロードキャストドメインの分離を可視化します。',
  ),
  AppLanguage.es: ToolText(
    'Visualizador de aislamiento VLAN',
    'Configura VLANs y trunks de puertos para visualizar el aislamiento de dominios de difusión.',
  ),
};
