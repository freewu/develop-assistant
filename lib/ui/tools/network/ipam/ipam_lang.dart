import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kIpamLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IPAM 地址规划器', '管理基础网段内的子网分配，检测重叠并寻找下一个可用子网。'),
  AppLanguage.zhHant: ToolText('IPAM 位址規劃器', '管理基礎網段內的子網分配，檢測重疊並尋找下一個可用子網。'),
  AppLanguage.en: ToolText(
    'IPAM Planner',
    'Track subnet allocations inside a base block, detect overlaps and find the next free subnet.',
  ),
  AppLanguage.ja: ToolText(
    'IPAM アドレスプランナー',
    'ベースネットワーク内のサブネット割り当てを管理し、重複を検出して次の空きサブネットを探索します。',
  ),
  AppLanguage.es: ToolText(
    'Planificador IPAM',
    'Gestiona asignaciones de subredes dentro de un bloque base, detecta solapamientos y busca la próxima subred libre.',
  ),
};
