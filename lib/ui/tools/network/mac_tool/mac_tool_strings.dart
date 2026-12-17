import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import '../net_strings.dart';

class MacToolStrings {
  const MacToolStrings(this.language);

  final AppLanguage language;

  static MacToolStrings get current => MacToolStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get banner => _t(
    '每行一个 MAC 地址，支持冒号、连字符、思科点分、纯 12 位十六进制写法；输出四种格式，并识别组播位、本地管理位、广播与全零地址及 OUI。',
    '每行一個 MAC 位址，支援冒號、連字號、Cisco 點分、純 12 位十六進位寫法；輸出四種格式，並識別群播位、本地管理位、廣播與全零位址及 OUI。',
    'One MAC address per line in colon, hyphen, Cisco dotted or plain 12-hex forms; outputs four formats and flags multicast, locally administered, broadcast, zero and OUI.',
    '1 行に 1 件の MAC アドレスを入力。コロン、ハイフン、Cisco ドット、12 桁 16 進に対応し、4 形式を出力し、マルチキャスト・ローカル管理・ブロードキャスト・全ゼロ・OUI を判定します。',
    'Una dirección MAC por línea en formato dos puntos, guion, puntos Cisco o 12 hex; genera cuatro formatos e indica multicast, administración local, difusión, todo ceros y OUI.',
  );
  String get inputLabel => _t('MAC 地址列表', 'MAC 位址清單', 'MAC addresses', 'MAC アドレス一覧', 'Direcciones MAC');
  String get input => _t('输入', '輸入', 'Input', '入力', 'Entrada');
  String get colon => _t('冒号格式', '冒號格式', 'Colon', 'コロン', 'Dos puntos');
  String get hyphen => _t('连字符格式', '連字號格式', 'Hyphen', 'ハイフン', 'Guion');
  String get cisco => _t('思科格式', 'Cisco 格式', 'Cisco', 'Cisco', 'Cisco');
  String get plain => _t('纯十六进制', '純十六進位', 'Plain', '16 進のみ', 'Sin separadores');
  String get oui => 'OUI';
  String get flags => _t('标志', '標誌', 'Flags', 'フラグ', 'Indicadores');
  String get invalid => _t('非法', '非法', 'Invalid', '無効', 'No válida');
  String get multicast => _t('组播', '群播', 'Multicast', 'マルチキャスト', 'Multicast');
  String get local => _t('本地管理', '本地管理', 'Local', 'ローカル管理', 'Administrada local');
  String get broadcast => _t('广播', '廣播', 'Broadcast', 'ブロードキャスト', 'Difusión');
  String get zero => _t('全零', '全零', 'Zero', '全ゼロ', 'Todo ceros');
  String summary(int total, int valid) => _t(
    '共 $total 个地址，有效 $valid 个',
    '共 $total 個位址，有效 $valid 個',
    '$total addresses, $valid valid',
    '合計 $total 件、有効 $valid 件',
    '$total direcciones, $valid válidas',
  );
  String get empty => _t('暂无地址', '暫無位址', 'No addresses', 'アドレスなし', 'Sin direcciones');
}

MacToolStrings get macS => MacToolStrings.current;
