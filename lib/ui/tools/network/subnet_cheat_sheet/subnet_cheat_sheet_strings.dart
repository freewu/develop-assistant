import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class SubnetCheatSheetStrings {
  const SubnetCheatSheetStrings(this.language);

  final AppLanguage language;

  static SubnetCheatSheetStrings get current =>
      SubnetCheatSheetStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '按前缀速查子网掩码、通配符掩码与地址数，支持按前缀筛选并导出 CSV。',
    '依前綴速查子網路遮罩、萬用字元遮罩與位址數，支援篩選並匯出 CSV。',
    'Look up subnet mask, wildcard mask and address counts by prefix. Filter and export to CSV.',
    'プレフィックスごとにサブネットマスク・ワイルドカード・アドレス数を確認し、絞り込みや CSV 出力ができます。',
    'Consulta máscara de subred, máscara comodín y cantidad de direcciones por prefijo. Filtra y exporta a CSV.',
  );
  String get prefix => _t('前缀', '前綴', 'Prefix', 'プレフィックス', 'Prefijo');
  String get mask => _t('子网掩码', '子網路遮罩', 'Subnet mask', 'サブネットマスク', 'Máscara de subred');
  String get wildcard => _t('通配符掩码', '萬用字元遮罩', 'Wildcard mask', 'ワイルドカードマスク', 'Máscara comodín');
  String get total => _t('地址总数', '位址總數', 'Total addresses', '総アドレス数', 'Total de direcciones');
  String get usable => _t('可用主机数', '可用主機數', 'Usable hosts', '利用可能ホスト数', 'Hosts usables');
  String get binary => _t('二进制掩码', '二進位遮罩', 'Binary mask', 'バイナリマスク', 'Máscara binaria');
  String get filterLabel =>
      _t('筛选前缀（如 24）', '篩選前綴（如 24）', 'Filter prefix (e.g. 24)', 'プレフィックスで絞り込み（例: 24）', 'Filtrar prefijo (p. ej. 24)');
  String get filterHint => _t('输入前缀数字，留空显示全部', '輸入前綴數字，留空顯示全部', 'Enter prefix digits, leave empty for all', 'プレフィックス数字を入力（空で全て）', 'Introduce el prefijo; vacío para todo');
  String get all => _t('全部', '全部', 'All', 'すべて', 'Todos');
  String get noMatch => _t('没有匹配的前缀', '沒有符合的前綴', 'No matching prefix', '一致するプレフィックスなし', 'Ningún prefijo coincide');
}

SubnetCheatSheetStrings get cheatS => SubnetCheatSheetStrings.current;
