import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class IpProtocolStrings {
  const IpProtocolStrings(this.language);

  final AppLanguage language;

  static IpProtocolStrings get current => IpProtocolStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '按协议号或名称双向查询 IANA 协议表与对应 RFC，输入为空时显示全部。',
    '依協定號或名稱雙向查詢 IANA 協定表與對應 RFC，輸入為空時顯示全部。',
    'Search the IANA protocol table and RFCs by protocol number or name. Empty input shows all.',
    'プロトコル番号または名前から IANA プロトコル表と RFC を検索できます。空欄なら全て表示します。',
    'Busca por número o nombre en la tabla IANA de protocolos y RFC. Si está vacío, muestra todo.',
  );
  String get searchLabel =>
      _t('搜索协议号或名称', '搜尋協定號或名稱', 'Search protocol number or name', 'プロトコル番号または名前で検索', 'Buscar número o nombre');
  String get searchHint => _t('如 6、TCP、icmp', '如 6、TCP、icmp', 'e.g. 6, TCP, icmp', '例: 6、TCP、icmp', 'p. ej. 6, TCP, icmp');
  String get number => _t('协议号', '協定號', 'Number', '番号', 'Número');
  String get keyword => _t('关键字', '關鍵字', 'Keyword', 'キーワード', 'Palabra clave');
  String get name => _t('名称', '名稱', 'Name', '名前', 'Nombre');
  String matches(int n) => _t('匹配 $n 条', '符合 $n 筆', '$n matches', '$n 件一致', '$n coincidencias');
  String get empty => _t('未找到匹配的协议', '找不到符合的協定', 'No matching protocol found', '一致するプロトコルなし', 'Ningún protocolo coincide');
  String get quick => _t('快速查询：', '快速查詢：', 'Quick search:', 'クイック検索:', 'Búsqueda rápida:');
}

IpProtocolStrings get ipProtocolS => IpProtocolStrings.current;
