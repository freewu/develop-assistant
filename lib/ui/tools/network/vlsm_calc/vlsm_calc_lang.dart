import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kVlsmCalcLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('VLSM 规划计算器', '按各子网主机数自动 VLSM 切分并校验容量。'),
  AppLanguage.zhHant: ToolText('VLSM 規劃計算器', '按各子網主機數自動 VLSM 切分並校驗容量。'),
  AppLanguage.en: ToolText(
    'VLSM Planner',
    'Automatically allocate VLSM subnets by host count and verify capacity.',
  ),
  AppLanguage.ja: ToolText(
    'VLSM 計算ツール',
    'サブネットごとのホスト数に応じて VLSM 分割を自動計算し、容量を検証します。',
  ),
  AppLanguage.es: ToolText(
    'Planificador VLSM',
    'Asigna subredes VLSM automáticamente según el número de hosts y verifica la capacidad.',
  ),
};
