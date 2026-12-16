import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kRaidCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText(
    'RAID 容量计算',
    '计算 RAID0/1/5/6/10/50/60/JBOD 的可用容量、利用率与容错能力',
  ),
  AppLanguage.zhHant: ToolText(
    'RAID 容量計算',
    '計算 RAID0/1/5/6/10/50/60/JBOD 的可用容量、使用率與容錯能力',
  ),
  AppLanguage.en: ToolText(
    'RAID Capacity Calculator',
    'Usable capacity, utilization and fault tolerance for RAID0/1/5/6/10/50/60/JBOD',
  ),
  AppLanguage.ja: ToolText(
    'RAID 容量計算',
    'RAID0/1/5/6/10/50/60/JBOD の利用可能容量・使用率・耐障害性を計算',
  ),
  AppLanguage.es: ToolText(
    'Calculadora de capacidad RAID',
    'Capacidad usable, utilización y tolerancia para RAID0/1/5/6/10/50/60/JBOD',
  ),
};
