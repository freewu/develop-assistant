import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kLogCapacityLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '日志容量与保留估算器',
    '按日志量、压缩比、副本与保留天数估算存储需求、节点与 ES 分片，生成 ILM / logrotate / Loki 建议',
  ),
  AppLanguage.zhHant: ToolText(
    '日誌容量與保留估算器',
    '按日誌量、壓縮比、副本與保留天數估算儲存需求、節點與 ES 分片，產生 ILM / logrotate / Loki 建議',
  ),
  AppLanguage.en: ToolText(
    'Log Capacity & Retention Estimator',
    'Estimate storage, nodes and ES shards from log volume, compression, replicas and retention; generate ILM / logrotate / Loki configs',
  ),
  AppLanguage.ja: ToolText(
    'ログ容量・保持期間見積もり',
    'ログ量・圧縮率・レプリカ・保持日数から保存量・ノード・ES シャードを見積もり、ILM / logrotate / Loki 設定を生成',
  ),
  AppLanguage.es: ToolText(
    'Estimador de capacidad y retención de logs',
    'Estima almacenamiento, nodos y shards ES según volumen, compresión, réplicas y retención; genera ILM / logrotate / Loki',
  ),
};
