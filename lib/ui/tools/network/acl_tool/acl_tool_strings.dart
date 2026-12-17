import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class AclToolStrings {
  const AclToolStrings(this.language);

  final AppLanguage language;

  static AclToolStrings get current => AclToolStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '每行一条 Cisco 风格 ACL（permit|deny 协议 源 目的 [eq|neq|gt|lt|range 端口]），地址支持 any / host IP / IP 通配符。',
    '每行一條 Cisco 風格 ACL（permit|deny 協議 來源 目的 [eq|neq|gt|lt|range 埠]），位址支援 any / host IP / IP 萬用字元。',
    'One Cisco-style ACL per line (permit|deny proto source destination [eq|neq|gt|lt|range port]); addresses support any / host IP / IP wildcard.',
    '1 行につき 1 件の Cisco 風 ACL（permit|deny プロトコル 送信元 送信先 [eq|neq|gt|lt|range ポート]）。アドレスは any / host IP / IP ワイルドカードに対応。',
    'Una ACL estilo Cisco por línea (permit|deny protocolo origen destino [eq|neq|gt|lt|range puerto]); las direcciones admiten any / host IP / IP comodín.',
  );
  String get inputLabel => _t('ACL 规则', 'ACL 規則', 'ACL rules', 'ACL ルール', 'Reglas ACL');
  String get rules => _t('解析结果', '解析結果', 'Parsed rules', '解析結果', 'Reglas analizadas');
  String get errors => _t('解析错误', '解析錯誤', 'Parse errors', '解析エラー', 'Errores de análisis');
  String get conflicts => _t('规则冲突', '規則衝突', 'Rule conflicts', 'ルール競合', 'Conflictos de reglas');
  String get config => _t('配置参考', '設定參考', 'Config reference', '設定例', 'Configuración de referencia');
  String get verify => _t('校验', '校驗', 'Verify', '検証', 'Verificar');
  String get line => _t('行', '行', 'Line', '行', 'Línea');
  String get action => _t('动作', '動作', 'Action', 'アクション', 'Acción');
  String get protocol => _t('协议', '協議', 'Protocol', 'プロトコル', 'Protocolo');
  String get src => _t('源地址', '來源位址', 'Source', '送信元', 'Origen');
  String get dst => _t('目的地址', '目的位址', 'Destination', '送信先', 'Destino');
  String get port => _t('端口', '埠', 'Port', 'ポート', 'Puerto');
  String get cidr => _t('CIDR', 'CIDR', 'CIDR', 'CIDR', 'CIDR');
  String get vendorCisco => 'Cisco';
  String get vendorHuawei => _t('华为', '華為', 'Huawei', 'Huawei', 'Huawei');
  String get copyConfig => _t('复制配置', '複製設定', 'Copy config', '設定をコピー', 'Copiar configuración');
  String get noRules => _t('暂无有效规则', '暫無有效規則', 'No valid rules', '有効なルールなし', 'Sin reglas válidas');
  String get noErrors => _t('无解析错误', '無解析錯誤', 'No parse errors', '解析エラーなし', 'Sin errores de análisis');
  String get noConflicts => _t('未发现相互冲突的规则', '未發現相互衝突的規則', 'No conflicting rules found', '競合するルールは見つかりませんでした', 'No se encontraron reglas en conflicto');
  String conflictText(int a, int b) => _t(
    '第 $a 行与第 $b 行：源/目的地址范围重叠且动作相反（permit/deny 冲突）',
    '第 $a 行與第 $b 行：來源/目的位址範圍重疊且動作相反（permit/deny 衝突）',
    'Line $a and line $b: source/destination ranges overlap with opposite actions (permit/deny conflict)',
    '$a 行目と $b 行目：送信元/送信先レンジが重複し、アクションが逆です（permit/deny 競合）',
    'Línea $a y línea $b: los rangos de origen/destino se solapan con acciones opuestas (conflicto permit/deny)',
  );
  String errorText(String code) => switch (code) {
    'invalidAction' => _t('规则需以 permit 或 deny 开头', '規則需以 permit 或 deny 開頭', 'Rule must start with permit or deny', 'ルールは permit または deny で始まる必要があります', 'La regla debe empezar por permit o deny'),
    'missingProtocol' => _t('缺少协议（ip/tcp/udp/icmp 等）', '缺少協議（ip/tcp/udp/icmp 等）', 'Missing protocol (ip/tcp/udp/icmp)', 'プロトコルが不足しています（ip/tcp/udp/icmp など）', 'Falta el protocolo (ip/tcp/udp/icmp)'),
    'invalidSrc' => _t('无法解析源地址', '無法解析來源位址', 'Cannot parse source address', '送信元アドレスを解析できません', 'No se puede analizar la dirección de origen'),
    'invalidDst' => _t('无法解析目的地址', '無法解析目的位址', 'Cannot parse destination address', '送信先アドレスを解析できません', 'No se puede analizar la dirección de destino'),
    'rangeNeedsTwoPorts' => _t('range 需要两个端口', 'range 需要兩個埠', 'range needs two ports', 'range には 2 つのポートが必要です', 'range requiere dos puertos'),
    'missingPort' => _t('操作符后缺少端口号', '運算子後缺少埠號', 'Missing port after operator', '演算子の後にポート番号がありません', 'Falta el puerto tras el operador'),
    'unknownTail' => _t('存在无法识别的内容', '存在無法識別的內容', 'Unrecognized trailing content', '認識できない内容があります', 'Contenido final no reconocido'),
    _ => code,
  };
}

AclToolStrings get aclS => AclToolStrings.current;
