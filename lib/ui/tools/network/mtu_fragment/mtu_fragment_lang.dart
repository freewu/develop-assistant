import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kMtuFragmentLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('MTU 分片可视化', '设 MTU 与报文大小，演示 IPv4 分片与 DF 置位。'),
  AppLanguage.zhHant: ToolText('MTU 分片視覺化', '設 MTU 與封包大小，演示 IPv4 分片與 DF 置位。'),
  AppLanguage.en: ToolText(
    'MTU Fragmentation Visualizer',
    'Set MTU and packet size to see IPv4 fragmentation and DF behavior.',
  ),
  AppLanguage.ja: ToolText(
    'MTU フラグメント可視化',
    'MTU とパケットサイズを設定し、IPv4 のフラグメント化と DF の動作を表示します。',
  ),
  AppLanguage.es: ToolText(
    'Visualizador de fragmentación MTU',
    'Configura MTU y tamaño de paquete para ver la fragmentación IPv4 y DF.',
  ),
};
