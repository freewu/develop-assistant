import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class DhcpPoolStrings {
  const DhcpPoolStrings(this.language);

  final AppLanguage language;

  static DhcpPoolStrings get current => DhcpPoolStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入子网、网关、地址池起止与排除地址（单 IP 或 CIDR，每行一个），校验网关/范围合法性并计算排除后的可用地址数。',
    '輸入子網、閘道、位址池起止與排除位址（單 IP 或 CIDR，每行一個），校驗閘道/範圍合法性並計算排除後的可用位址數。',
    'Enter the subnet, gateway, pool start/end and excluded addresses (single IP or CIDR, one per line) to validate and count usable addresses after exclusions.',
    'サブネット、ゲートウェイ、プール開始/終了、除外アドレス（単一 IP または CIDR、1 行 1 件）を入力し、妥当性を検証して除外的な利用可能アドレス数を計算します。',
    'Introduce subred, puerta de enlace, inicio/fin del pool y direcciones excluidas (IP única o CIDR, una por línea) para validar y contar direcciones usables.',
  );
  String get cidrLabel => _t('子网 CIDR', '子網 CIDR', 'Subnet CIDR', 'サブネット CIDR', 'CIDR de subred');
  String get gatewayLabel => _t('网关地址', '閘道位址', 'Gateway', 'ゲートウェイ', 'Puerta de enlace');
  String get startLabel => _t('地址池起始 IP', '位址池起始 IP', 'Pool start IP', 'プール開始 IP', 'IP inicial del pool');
  String get endLabel => _t('地址池结束 IP', '位址池結束 IP', 'Pool end IP', 'プール終了 IP', 'IP final del pool');
  String get excludedLabel => _t('排除地址（每行一个 IP 或 CIDR）', '排除位址（每行一個 IP 或 CIDR）', 'Excluded addresses (IP or CIDR per line)', '除外アドレス（1 行に 1 IP または CIDR）', 'Direcciones excluidas (IP o CIDR por línea)');
  String get summary => _t('规划结果', '規劃結果', 'Plan result', '計画結果', 'Resultado del plan');
  String get subnet => _t('子网', '子網', 'Subnet', 'サブネット', 'Subred');
  String get network => _t('网络地址', '網路位址', 'Network', 'ネットワークアドレス', 'Red');
  String get broadcast => _t('广播地址', '廣播位址', 'Broadcast', 'ブロードキャスト', 'Difusión');
  String get subnetSize => _t('子网地址数', '子網位址數', 'Subnet size', 'サブネットのアドレス数', 'Tamaño de subred');
  String get gateway => _t('网关', '閘道', 'Gateway', 'ゲートウェイ', 'Puerta de enlace');
  String get poolRange => _t('地址池范围', '位址池範圍', 'Pool range', 'プール範囲', 'Rango del pool');
  String get poolSize => _t('池内地址数', '池內位址數', 'Pool size', 'プール内アドレス数', 'Tamaño del pool');
  String get reservedInPool => _t('池内已保留（网关+排除）', '池內已保留（閘道+排除）', 'Reserved inside pool (gateway + exclusions)', 'プール内予約（ゲートウェイ＋除外）', 'Reservado en el pool (puerta + exclusiones)');
  String get usable => _t('可用地址数', '可用位址數', 'Usable addresses', '利用可能アドレス数', 'Direcciones usables');
  String get reservedList => _t('保留 / 排除明细', '保留 / 排除明細', 'Reserved / excluded details', '予約 / 除外の明細', 'Detalles de reservados / excluidos');
  String get errors => _t('错误', '錯誤', 'Errors', 'エラー', 'Errores');
  String get warnings => _t('警告', '警告', 'Warnings', '警告', 'Avisos');
  String get label => _t('项目', '項目', 'Item', '項目', 'Elemento');
  String get range => _t('范围', '範圍', 'Range', '範囲', 'Rango');
  String get count => _t('数量', '數量', 'Count', '数', 'Cantidad');
  String get inPool => _t('在池内', '在池內', 'In pool', 'プール内', 'En el pool');
  String get outside => _t('不在池内', '不在池內', 'Outside pool', 'プール外', 'Fuera del pool');
  String get valid => _t('有效', '有效', 'Valid', '有効', 'Válido');
  String get invalid => _t('非法', '非法', 'Invalid', '無効', 'No válido');
  String get noReserved => _t('无保留项', '無保留項', 'No reserved items', '予約項目なし', 'Sin elementos reservados');
  String summaryLine(int usable, int reserved, int pool) => _t(
    '池 $pool 个地址，已保留 $reserved，可用 $usable',
    '池 $pool 個位址，已保留 $reserved，可用 $usable',
    'Pool $pool addresses, $reserved reserved, $usable usable',
    'プール $pool アドレス、予約 $reserved、利用可能 $usable',
    'Pool $pool direcciones, $reserved reservadas, $usable usables',
  );

  String errorText(String code) => switch (code) {
    'invalidCidr' => _t('网段非法', '網段非法', 'Invalid CIDR', 'CIDR が不正', 'CIDR no válido'),
    'invalidGateway' => _t('网关不在网段内', '閘道不在網段內', 'Gateway is outside the subnet', 'ゲートウェイがサブネット外です', 'La puerta de enlace está fuera de la subred'),
    'gatewayIsNetworkOrBroadcast' => _t('网关不能是网络地址或广播地址', '閘道不能是網路位址或廣播位址', 'Gateway cannot be the network or broadcast address', 'ゲートウェイはネットワーク/ブロードキャストアドレスにできません', 'La puerta de enlace no puede ser la dirección de red o difusión'),
    'invalidRange' => _t('地址池起止地址非法', '位址池起止位址非法', 'Invalid pool start/end address', 'プール開始/終了アドレスが不正', 'Dirección inicial/final del pool no válida'),
    'rangeReversed' => _t('起始地址不能大于结束地址', '起始位址不能大於結束位址', 'Start address cannot exceed end address', '開始アドレスは終了アドレスより大きくできません', 'La dirección inicial no puede superar la final'),
    'rangeOutsideSubnet' => _t('地址池范围超出子网', '位址池範圍超出子網', 'Pool range is outside the subnet', 'プール範囲がサブネット外です', 'El rango del pool está fuera de la subred'),
    'poolIncludesNetworkOrBroadcast' => _t('地址池不应包含网络地址或广播地址', '位址池不應包含網路位址或廣播位址', 'Pool should not include the network or broadcast address', 'プールにネットワーク/ブロードキャストアドレスを含めないでください', 'El pool no debe incluir la dirección de red o difusión'),
    'emptyPool' => _t('地址池为空', '位址池為空', 'Pool is empty', 'プールが空です', 'El pool está vacío'),
    _ => code,
  };

  String warningText(String code) {
    if (code == 'smallSubnet') {
      return _t('前缀 /31 或 /32 的子网没有常规可用主机地址', '前綴 /31 或 /32 的子網沒有常規可用主機位址', '/31 or /32 subnet has no regular usable host addresses', '/31 または /32 のサブネットには通常の利用可能ホストがありません', 'Una subred /31 o /32 no tiene hosts usables regulares');
    }
    if (code.startsWith('exclusionOutsideSubnet:')) {
      final tok = code.substring('exclusionOutsideSubnet:'.length);
      return _t('排除项 $tok 超出子网范围，已忽略', '排除項 $tok 超出子網範圍，已忽略', 'Exclusion $tok is outside the subnet and was ignored', '除外 $tok はサブネット外のため無視されました', 'La exclusión $tok está fuera de la subred y se ignoró');
    }
    return code;
  }
}

DhcpPoolStrings get dhcpS => DhcpPoolStrings.current;
