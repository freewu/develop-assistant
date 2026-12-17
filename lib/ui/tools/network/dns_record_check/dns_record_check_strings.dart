import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class DnsRecordCheckStrings {
  const DnsRecordCheckStrings(this.language);

  final AppLanguage language;

  static DnsRecordCheckStrings get current => DnsRecordCheckStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '每行一条 zone 记录（name [ttl] type value），支持 A / AAAA / CNAME / MX / TXT / NS / PTR；# 与 ; 开头的行会被忽略。',
    '每行一條 zone 記錄（name [ttl] type value），支援 A / AAAA / CNAME / MX / TXT / NS / PTR；# 與 ; 開頭的行會被忽略。',
    'One zone record per line (name [ttl] type value), supporting A / AAAA / CNAME / MX / TXT / NS / PTR. Lines starting with # or ; are ignored.',
    '1 行につき 1 件のゾーンレコード（name [ttl] type value）を入力。A / AAAA / CNAME / MX / TXT / NS / PTR に対応し、# と ; で始まる行は無視されます。',
    'Un registro de zona por línea (name [ttl] type value), compatible con A / AAAA / CNAME / MX / TXT / NS / PTR. Las líneas que empiezan por # o ; se ignoran.',
  );
  String get inputLabel => _t('Zone 记录', 'Zone 記錄', 'Zone records', 'ゾーンレコード', 'Registros de zona');
  String get records => _t('记录明细', '記錄明細', 'Records', 'レコード', 'Registros');
  String get issues => _t('问题列表', '問題清單', 'Issues', '問題一覧', 'Problemas');
  String get line => _t('行', '行', 'Line', '行', 'Línea');
  String get name => _t('名称', '名稱', 'Name', '名前', 'Nombre');
  String get ttl => _t('TTL', 'TTL', 'TTL', 'TTL', 'TTL');
  String get type => _t('类型', '類型', 'Type', 'タイプ', 'Tipo');
  String get value => _t('值', '值', 'Value', '値', 'Valor');
  String get status => _t('状态', '狀態', 'Status', '状態', 'Estado');
  String get ok => _t('正常', '正常', 'OK', '正常', 'Correcto');
  String get warning => _t('警告', '警告', 'Warning', '警告', 'Aviso');
  String get error => _t('错误', '錯誤', 'Error', 'エラー', 'Error');
  String summaryText(int total, int ok, int warning, int error) => _t(
    '共 $total 行：正常 $ok，警告 $warning，错误 $error',
    '共 $total 行：正常 $ok，警告 $warning，錯誤 $error',
    'Total $total: $ok OK, $warning warning, $error error',
    '合計 $total 行：正常 $ok、警告 $warning、エラー $error',
    'Total $total: $ok correctos, $warning avisos, $error errores',
  );
  String get noIssues => _t('未发现问题', '未發現問題', 'No issues found', '問題は見つかりませんでした', 'No se encontraron problemas');
  String get empty => _t('暂无记录', '暫無記錄', 'No records', 'レコードなし', 'Sin registros');

  String issueText(String code) => switch (code) {
    'invalidFormat' => _t('记录格式非法', '記錄格式非法', 'Invalid record format', 'レコード形式が不正', 'Formato de registro no válido'),
    'invalidType' => _t('不支持的记录类型', '不支援的記錄類型', 'Unsupported record type', '未対応のレコードタイプ', 'Tipo de registro no compatible'),
    'invalidName' => _t('域名格式非法', '網域格式非法', 'Invalid domain name', 'ドメイン名が不正', 'Nombre de dominio no válido'),
    'invalidTtl' => _t('TTL 非法', 'TTL 非法', 'Invalid TTL', 'TTL が不正', 'TTL no válido'),
    'invalidIpv4' => _t('IPv4 地址非法', 'IPv4 位址非法', 'Invalid IPv4 address', 'IPv4 アドレスが不正', 'Dirección IPv4 no válida'),
    'invalidIpv6' => _t('IPv6 地址非法', 'IPv6 位址非法', 'Invalid IPv6 address', 'IPv6 アドレスが不正', 'Dirección IPv6 no válida'),
    'invalidHost' => _t('目标域名格式非法', '目標網域格式非法', 'Invalid target hostname', '対象ホスト名が不正', 'Host objetivo no válido'),
    'invalidPriority' => _t('MX 优先级非法', 'MX 優先級非法', 'Invalid MX priority', 'MX 優先度が不正', 'Prioridad MX no válida'),
    'invalidMx' => _t('MX 记录格式非法', 'MX 記錄格式非法', 'Invalid MX record format', 'MX レコード形式が不正', 'Formato de registro MX no válido'),
    'emptyValue' => _t('记录值不能为空', '記錄值不能為空', 'Record value is empty', 'レコード値が空です', 'El valor del registro está vacío'),
    'duplicate' => _t('记录重复', '記錄重複', 'Duplicate record', 'レコードが重複', 'Registro duplicado'),
    'cnameConflict' => _t('CNAME 不能与其他记录共存', 'CNAME 不能與其他記錄共存', 'CNAME cannot coexist with other records', 'CNAME は他のレコードと共存できません', 'CNAME no puede coexistir con otros registros'),
    'cnameMultiple' => _t('同一名称存在多条 CNAME', '同一名稱存在多條 CNAME', 'Multiple CNAMEs for the same name', '同じ名前の CNAME が複数あります', 'Varios CNAME para el mismo nombre'),
    _ => code,
  };
}

DnsRecordCheckStrings get dnsCheckS => DnsRecordCheckStrings.current;
