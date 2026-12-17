import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class PortDuplexStrings {
  const PortDuplexStrings(this.language);

  final AppLanguage language;

  static PortDuplexStrings get current => PortDuplexStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '每行写一个端口（"端口 速率 双工"，如 Gi0/1 1000 full），设定期望速率后，标出半双工（警告）与速率不匹配（错误）。',
    '每行寫一個連接埠（"連接埠 速率 雙工"，如 Gi0/1 1000 full），設定期望速率後，標出半雙工（警告）與速率不匹配（錯誤）。',
    'One port per line ("port speed duplex", e.g. Gi0/1 1000 full). Set the expected speed to flag half-duplex (warning) and speed mismatch (error).',
    '1 行に 1 ポート（"ポート 速度 デュプレックス"、例: Gi0/1 1000 full）を入力し、期待速度を設定すると半二重（警告）と速度不一致（エラー）を指摘します。',
    'Un puerto por línea ("puerto velocidad dúplex", p. ej. Gi0/1 1000 full). Define la velocidad esperada para marcar half-duplex (aviso) y desajuste (error).',
  );
  String get inputLabel => _t('端口列表', '連接埠清單', 'Ports', 'ポート一覧', 'Puertos');
  String get expectedLabel => _t('期望速率', '期望速率', 'Expected speed', '期待速度', 'Velocidad esperada');
  String get port => _t('端口', '連接埠', 'Port', 'ポート', 'Puerto');
  String get speed => _t('速率', '速率', 'Speed', '速度', 'Velocidad');
  String get duplex => _t('双工', '雙工', 'Duplex', 'デュプレックス', 'Dúplex');
  String get status => _t('状态', '狀態', 'Status', '状態', 'Estado');
  String get full => _t('全双工', '全雙工', 'Full', '全二重', 'Full');
  String get half => _t('半双工', '半雙工', 'Half', '半二重', 'Half');
  String get ok => _t('正常', '正常', 'OK', '正常', 'Correcto');
  String get warning => _t('半双工', '半雙工', 'Half-duplex', '半二重', 'Half-duplex');
  String get error => _t('速率不匹配', '速率不匹配', 'Speed mismatch', '速度不一致', 'Velocidad no coincide');
  String get invalid => _t('无法解析的行', '無法解析的行', 'Unparsed lines', '解析できない行', 'Líneas no analizables');
  String summary(int total, int ok, int half, int mismatch) => _t(
    '共 $total 个端口：正常 $ok，半双工 $half，速率不匹配 $mismatch',
    '共 $total 個連接埠：正常 $ok，半雙工 $half，速率不匹配 $mismatch',
    '$total ports: $ok OK, $half half-duplex, $mismatch speed mismatch',
    '合計 $total ポート：正常 $ok、半二重 $half、速度不一致 $mismatch',
    '$total puertos: $ok correctos, $half half-duplex, $mismatch desajuste',
  );
  String get empty => _t('暂无端口', '暫無連接埠', 'No ports', 'ポートなし', 'Sin puertos');
}

PortDuplexStrings get portDuplexS => PortDuplexStrings.current;
