import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kLvmCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'LVM 规划计算器',
    '按磁盘数量与 PE 大小规划 VG 容量，拆分 LV 并生成 pvcreate / vgcreate / lvcreate 命令',
  ),
  AppLanguage.zhHant: ToolText(
    'LVM 規劃計算器',
    '依磁碟數量與 PE 大小規劃 VG 容量，拆分 LV 並產生 pvcreate / vgcreate / lvcreate 指令',
  ),
  AppLanguage.en: ToolText(
    'LVM Planner',
    'Plan VG capacity from disk count and PE size, split LVs and generate pvcreate / vgcreate / lvcreate commands',
  ),
  AppLanguage.ja: ToolText(
    'LVM プランナー',
    'ディスク数と PE サイズから VG 容量を計画し、LV を分割して pvcreate / vgcreate / lvcreate コマンドを生成',
  ),
  AppLanguage.es: ToolText(
    'Planificador LVM',
    'Planifica la capacidad del VG según discos y PE, divide LV y genera comandos pvcreate / vgcreate / lvcreate',
  ),
};
