import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kDiskIopsLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '磁盘 IOPS / RAID 性能估算器',
    '按磁盘类型、RAID 级别与读写比例，估算随机 IOPS、顺序带宽、写惩罚与阵列重建时间',
  ),
  AppLanguage.zhHant: ToolText(
    '磁碟 IOPS / RAID 效能估算器',
    '依磁碟類型、RAID 級別與讀寫比例，估算隨機 IOPS、順序頻寬、寫入懲罰與陣列重建時間',
  ),
  AppLanguage.en: ToolText(
    'Disk IOPS / RAID Performance Estimator',
    'Estimate random IOPS, sequential bandwidth, write penalty and rebuild time from disk type, RAID level and read/write ratio',
  ),
  AppLanguage.ja: ToolText(
    'ディスク IOPS / RAID 性能推定',
    'ディスク種別・RAID レベル・読み書き比率から、ランダム IOPS、シーケンシャル帯域、書き込みペナルティ、再構築時間を推定',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de IOPS de disco / rendimiento RAID',
    'Estima IOPS aleatorios, ancho de banda secuencial, penalización de escritura y tiempo de reconstrucción según disco, RAID y proporción lectura/escritura',
  ),
};
