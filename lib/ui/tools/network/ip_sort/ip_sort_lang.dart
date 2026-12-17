import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kIpSortLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IP 地址排序', '批量按 IPv4 数值顺序排序，方便整理地址清单。'),
  AppLanguage.zhHant: ToolText('IP 位址排序', '批次依 IPv4 數值順序排序，方便整理位址清單。'),
  AppLanguage.en: ToolText(
    'IP Address Sorter',
    'Sort IPv4 addresses numerically in batch to tidy address lists.',
  ),
  AppLanguage.ja: ToolText(
    'IP アドレス並び替え',
    'IPv4 アドレスを数値順に一括並び替えして、アドレス一覧を整理。',
  ),
  AppLanguage.es: ToolText(
    'Ordenador de direcciones IP',
    'Ordena direcciones IPv4 por valor numérico en lote para ordenar listas.',
  ),
};
