import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kPacketHeaderLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('报文头部可视化', '逐字段拆解 IPv4/TCP/UDP 头部并实时计算校验和。'),
  AppLanguage.zhHant: ToolText('封包標頭視覺化', '逐欄位拆解 IPv4/TCP/UDP 標頭並即時計算校驗和。'),
  AppLanguage.en: ToolText(
    'Packet Header Visualizer',
    'Break down IPv4/TCP/UDP headers field by field with live checksum computation.',
  ),
  AppLanguage.ja: ToolText(
    'パケットヘッダ可視化',
    'IPv4/TCP/UDP ヘッダをフィールド単位で分解し、チェックサムをリアルタイム計算します。',
  ),
  AppLanguage.es: ToolText(
    'Visualizador de cabeceras de paquete',
    'Descompone cabeceras IPv4/TCP/UDP campo a campo y calcula la suma de comprobación en vivo.',
  ),
};
