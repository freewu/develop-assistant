import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kNvrCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('NVR 存储计算', '按路数、码率与保存天数估算监控录像容量和硬盘数量'),
  AppLanguage.zhHant: ToolText('NVR 儲存計算', '依路數、碼率與保存天數估算監控錄影容量與硬碟數量'),
  AppLanguage.en: ToolText(
    'NVR Storage Calculator',
    'Estimate surveillance recording capacity and disks from cameras, bitrate and days',
  ),
  AppLanguage.ja: ToolText('NVR ストレージ計算', 'カメラ数・ビットレート・保存日数から録画容量とディスク数を概算'),
  AppLanguage.es: ToolText(
    'Calculadora de almacenamiento NVR',
    'Estima la capacidad de grabación y discos según cámaras, bitrate y días',
  ),
};
