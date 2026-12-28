import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kBackupWindowLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    '备份窗口与 RPO/RTO 计算器',
    '按数据量、备份策略、压缩去重与带宽，估算备份窗口、实际 RPO/RTO、恢复链与保留容量',
  ),
  AppLanguage.zhHant: ToolText(
    '備份視窗與 RPO/RTO 計算器',
    '依資料量、備份策略、壓縮去重與頻寬，估算備份視窗、實際 RPO/RTO、復原鏈與保留容量',
  ),
  AppLanguage.en: ToolText(
    'Backup Window & RPO/RTO Calculator',
    'Estimate backup window, actual RPO/RTO, restore chain and retention capacity from data size, policy, compression/dedup and bandwidth',
  ),
  AppLanguage.ja: ToolText(
    'バックアップウィンドウ・RPO/RTO 計算',
    'データ量・方針・圧縮/重複排除・帯域から、ウィンドウ、実際の RPO/RTO、復元チェーン、保持容量を見積もり',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de ventana de respaldo y RPO/RTO',
    'Estima ventana, RPO/RTO real, cadena de restauración y retención según volumen, política, compresión/dedup y ancho de banda',
  ),
};
