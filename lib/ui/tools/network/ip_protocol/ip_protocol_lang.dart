import '../../../../l10n/app_language.dart';
import '../../tool_info.dart';

const Map<AppLanguage, ToolText> kIpProtocolLang = <AppLanguage, ToolText>{
  AppLanguage.zhHans: ToolText('IP 协议号查询', '按协议号或名称双向查 IANA 协议表与 RFC。'),
  AppLanguage.zhHant: ToolText('IP 協定號查詢', '依協定號或名稱雙向查 IANA 協定表與 RFC。'),
  AppLanguage.en: ToolText(
    'IP Protocol Lookup',
    'Search the IANA protocol table and RFCs by protocol number or name.',
  ),
  AppLanguage.ja: ToolText(
    'IP プロトコル番号検索',
    'プロトコル番号または名前から IANA プロトコル表と RFC を検索。',
  ),
  AppLanguage.es: ToolText(
    'Consulta de protocolos IP',
    'Busca por número o nombre en la tabla IANA de protocolos y RFC.',
  ),
};
