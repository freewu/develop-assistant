import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kDiskWatermarkLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '磁盘水位预估',
    '按当前使用量与日均增长，推算到达水位线与写满的时间，并反推扩容容量',
  ),
  AppLanguage.zhHant: ToolText(
    '磁碟水位預估',
    '依目前使用量與日均成長，推算達到水位線與寫滿的時間，並反推擴充容量',
  ),
  AppLanguage.en: ToolText(
    'Disk Watermark Forecast',
    'Forecast when a volume hits its watermark or fills up, and size the expansion you need',
  ),
  AppLanguage.ja: ToolText(
    'ディスク水位予測',
    '現在の使用量と日次増加からしきい値到達・満杯時期を予測し、拡張容量を逆算',
  ),
  AppLanguage.es: ToolText(
    'Pronóstico de uso de disco',
    'Estima cuándo se alcanza el umbral o se llena y calcula la ampliación necesaria',
  ),
};
