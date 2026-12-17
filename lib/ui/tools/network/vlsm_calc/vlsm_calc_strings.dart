import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class VlsmCalcStrings {
  const VlsmCalcStrings(this.language);

  final AppLanguage language;

  static VlsmCalcStrings get current => VlsmCalcStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '输入基础网段与各子网需求（每行 "名称 主机数" 或仅主机数），按主机数从大到小自动分配 VLSM 地址块，列出可用范围与剩余空洞，容量不足会明确报错。',
    '輸入基礎網段與各子網需求（每行 "名稱 主機數" 或僅主機數），按主機數從大到小自動分配 VLSM 位址塊，列出可用範圍與剩餘空洞，容量不足會明確報錯。',
    'Enter a base network and subnet requirements ("name hosts" or hosts only per line). Allocates VLSM blocks largest-first, lists usable ranges and remaining gaps, and reports capacity errors.',
    'ベースネットワークと各サブネットの要件（1 行に "名前 ホスト数" またはホスト数のみ）を入力すると、ホスト数の多い順に VLSM ブロックを自動割り当てし、利用可能範囲と残りの空き、容量不足のエラーを表示します。',
    'Introduce la red base y los requisitos ("nombre hosts" o solo hosts por línea). Asigna bloques VLSM de mayor a menor, lista rangos usables y huecos libres, e informa errores de capacidad.',
  );
  String get baseLabel => _t('基础网段', '基礎網段', 'Base network', 'ベースネットワーク', 'Red base');
  String get demandLabel => _t('子网需求（名称 主机数）', '子網需求（名稱 主機數）', 'Subnet demands (name hosts)', 'サブネット要件（名前 ホスト数）', 'Demandas (nombre hosts)');
  String get result => _t('分配结果', '分配結果', 'Allocations', '割り当て結果', 'Asignaciones');
  String get freeSpace => _t('剩余可用空间', '剩餘可用空間', 'Free space', '残りの空き領域', 'Espacio libre');
  String get name => _t('名称', '名稱', 'Name', '名前', 'Nombre');
  String get hosts => _t('需求主机数', '需求主機數', 'Hosts needed', '必要ホスト数', 'Hosts necesarios');
  String get cidr => 'CIDR';
  String get mask => _t('掩码', '遮罩', 'Mask', 'マスク', 'Máscara');
  String get range => _t('可用范围', '可用範圍', 'Usable range', '利用可能範囲', 'Rango usable');
  String get broadcast => _t('广播地址', '廣播位址', 'Broadcast', 'ブロードキャスト', 'Difusión');
  String get usable => _t('可用数', '可用數', 'Usable', '利用可能数', 'Usables');
  String get freeTotal => _t('地址数', '位址數', 'Addresses', 'アドレス数', 'Direcciones');
  String get summary => _t('分配概览', '分配概覽', 'Summary', '概要', 'Resumen');
  String summaryText(String base, int rows, int free) => _t(
    '$base 分配了 $rows 个子网，剩余 $free 个空闲块',
    '$base 分配了 $rows 個子網，剩餘 $free 個空閒塊',
    '$base allocated $rows subnets, $free free blocks remain',
    '$base で $rows サブネットを割り当て、空きブロックが $free 個残っています',
    '$base asignó $rows subredes, quedan $free bloques libres',
  );
  String get invalidCidr => _t('基础网段无法解析', '基礎網段無法解析', 'Cannot parse base network', 'ベースネットワークを解析できません', 'No se puede analizar la red base');
  String get empty => _t('请输入至少一条子网需求', '請輸入至少一條子網需求', 'Enter at least one subnet demand', 'サブネット要件を 1 件以上入力してください', 'Introduce al menos una demanda de subred');
  String get invalidRequest => _t('存在无效的子网需求', '存在無效的子網需求', 'Invalid subnet demand', '無効なサブネット要件があります', 'Demanda de subred no válida');
  String get tooLarge => _t('单个子网需求超过基础网段容量', '單個子網需求超過基礎網段容量', 'A subnet demand exceeds the base network size', '1 つのサブネット要件がベースネットワーク容量を超えています', 'Una demanda supera el tamaño de la red base');
  String get noSpace => _t('基础网段地址空间不足，无法继续分配', '基礎網段位址空間不足，無法繼續分配', 'Base network address space is exhausted', 'ベースネットワークのアドレス空間が不足しています', 'El espacio de direcciones de la red base se agotó');
  String get invalidLines => _t('无法解析的行', '無法解析的行', 'Unparsed lines', '解析できない行', 'Líneas no analizables');
  String get noFree => _t('无剩余空间', '無剩餘空間', 'No free space', '空き領域なし', 'Sin espacio libre');
  String get copyText => _t('复制结果', '複製結果', 'Copy result', '結果をコピー', 'Copiar resultado');
}

VlsmCalcStrings get vlsmS => VlsmCalcStrings.current;
