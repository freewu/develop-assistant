import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';

class CidrCalcStrings {
  const CidrCalcStrings(this.language);

  final AppLanguage language;

  static CidrCalcStrings of(AppLanguage language) => CidrCalcStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '输入 IPv4 地址或 CIDR，例如 192.168.1.0/24；不带斜杠时按 /32 单主机处理。',
    '輸入 IPv4 位址或 CIDR，例如 192.168.1.0/24；不帶斜線時按 /32 單主機處理。',
    'Enter an IPv4 address or CIDR, e.g. 192.168.1.0/24. Without a slash it is treated as /32.',
    'IPv4 アドレスまたは CIDR（例: 192.168.1.0/24）を入力します。スラッシュ省略時は /32 として扱います。',
    'Introduce una dirección IPv4 o CIDR, p. ej. 192.168.1.0/24. Sin barra se trata como /32.',
  );
  String get inputLabel =>
      _t('CIDR 地址', 'CIDR 位址', 'CIDR address', 'CIDR アドレス', 'Dirección CIDR');
  String get hint => _t(
    '如 192.168.1.0/24',
    '如 192.168.1.0/24',
    'e.g. 192.168.1.0/24',
    '例: 192.168.1.0/24',
    'ej. 192.168.1.0/24',
  );
  String get presets =>
      _t('快速示例', '快速範例', 'Quick examples', 'クイック例', 'Ejemplos rápidos');
  String get invalid => _t(
    'CIDR 格式不正确，请输入 IPv4 地址或 地址/前缀（0-32）',
    'CIDR 格式不正確，請輸入 IPv4 位址或 位址/前綴（0-32）',
    'Invalid CIDR. Enter an IPv4 address or address/prefix (0-32)',
    'CIDR の形式が正しくありません。IPv4 アドレスまたは アドレス/プレフィックス（0-32）を入力してください',
    'CIDR no válido. Introduce una dirección IPv4 o dirección/prefijo (0-32)',
  );
  String get results => _t('计算结果', '計算結果', 'Result', '計算結果', 'Resultado');
  String get address => _t('地址', '位址', 'Address', 'アドレス', 'Dirección');
  String get prefix => _t('前缀', '前綴', 'Prefix', 'プレフィックス', 'Prefijo');
  String get mask =>
      _t('子网掩码', '子網路遮罩', 'Subnet mask', 'サブネットマスク', 'Máscara de subred');
  String get wildcard =>
      _t('通配符掩码', '萬用字元遮罩', 'Wildcard mask', 'ワイルドカードマスク', 'Máscara comodín');
  String get network =>
      _t('网络地址', '網路位址', 'Network', 'ネットワークアドレス', 'Dirección de red');
  String get broadcast =>
      _t('广播地址', '廣播位址', 'Broadcast', 'ブロードキャスト', 'Difusión');
  String get totalHosts =>
      _t('地址总数', '位址總數', 'Total addresses', '総アドレス数', 'Total de direcciones');
  String get usableHosts =>
      _t('可用主机数', '可用主機數', 'Usable hosts', '利用可能ホスト数', 'Hosts utilizables');
  String get firstHost =>
      _t('首个可用地址', '首個可用位址', 'First host', '最初のホスト', 'Primer host');
  String get lastHost =>
      _t('最后一个可用地址', '最後一個可用位址', 'Last host', '最後のホスト', 'Último host');
  String get nature =>
      _t('地址性质', '位址性質', 'Address class', 'アドレス種別', 'Tipo de dirección');
  String get none => '—';
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');

  String presetName(String label) => switch (label) {
    'A' => _t(
      'A 类私网',
      'A 類私網',
      'Class A private',
      'クラス A プライベート',
      'Privada clase A',
    ),
    'B' => _t(
      'B 类私网',
      'B 類私網',
      'Class B private',
      'クラス B プライベート',
      'Privada clase B',
    ),
    'C' => _t(
      'C 类私网',
      'C 類私網',
      'Class C private',
      'クラス C プライベート',
      'Privada clase C',
    ),
    'Host' => _t('单主机', '單主機', 'Single host', '単一ホスト', 'Host único'),
    'P2P' => _t('点对点', '點對點', 'Point-to-point', 'ポイントツーポイント', 'Punto a punto'),
    _ => label,
  };

  String natureText(String code) => switch (code) {
    'private10' => _t(
      '私有地址 (RFC 1918, 10.0.0.0/8)',
      '私有位址 (RFC 1918, 10.0.0.0/8)',
      'Private address (RFC 1918, 10.0.0.0/8)',
      'プライベートアドレス (RFC 1918, 10.0.0.0/8)',
      'Dirección privada (RFC 1918, 10.0.0.0/8)',
    ),
    'private172' => _t(
      '私有地址 (RFC 1918, 172.16.0.0/12)',
      '私有位址 (RFC 1918, 172.16.0.0/12)',
      'Private address (RFC 1918, 172.16.0.0/12)',
      'プライベートアドレス (RFC 1918, 172.16.0.0/12)',
      'Dirección privada (RFC 1918, 172.16.0.0/12)',
    ),
    'private192' => _t(
      '私有地址 (RFC 1918, 192.168.0.0/16)',
      '私有位址 (RFC 1918, 192.168.0.0/16)',
      'Private address (RFC 1918, 192.168.0.0/16)',
      'プライベートアドレス (RFC 1918, 192.168.0.0/16)',
      'Dirección privada (RFC 1918, 192.168.0.0/16)',
    ),
    'loopback' => _t(
      '环回地址 (Loopback 127.0.0.0/8)',
      '迴路位址 (Loopback 127.0.0.0/8)',
      'Loopback address (127.0.0.0/8)',
      'ループバックアドレス (127.0.0.0/8)',
      'Dirección de bucle local (127.0.0.0/8)',
    ),
    'linkLocal' => _t(
      '链路本地地址 (Link-Local 169.254.0.0/16)',
      '鏈路本地位址 (Link-Local 169.254.0.0/16)',
      'Link-local address (169.254.0.0/16)',
      'リンクローカルアドレス (169.254.0.0/16)',
      'Dirección de enlace local (169.254.0.0/16)',
    ),
    'cgnat' => _t(
      '运营商级 NAT 共享地址 (CGNAT 100.64.0.0/10)',
      '電信級 NAT 共享位址 (CGNAT 100.64.0.0/10)',
      'Carrier-grade NAT (CGNAT 100.64.0.0/10)',
      'キャリアグレード NAT (CGNAT 100.64.0.0/10)',
      'NAT de operador (CGNAT 100.64.0.0/10)',
    ),
    'testNet1' => 'TEST-NET-1 (192.0.2.0/24, RFC 5737)',
    'testNet2' => 'TEST-NET-2 (198.51.100.0/24, RFC 5737)',
    'testNet3' => 'TEST-NET-3 (203.0.113.0/24, RFC 5737)',
    'multicast' => _t(
      '组播地址 (Multicast 224.0.0.0/4)',
      '群播位址 (Multicast 224.0.0.0/4)',
      'Multicast address (224.0.0.0/4)',
      'マルチキャストアドレス (224.0.0.0/4)',
      'Dirección de multidifusión (224.0.0.0/4)',
    ),
    'reserved' => _t(
      '保留地址 (Reserved 240.0.0.0/4)',
      '保留位址 (Reserved 240.0.0.0/4)',
      'Reserved address (240.0.0.0/4)',
      '予約アドレス (240.0.0.0/4)',
      'Dirección reservada (240.0.0.0/4)',
    ),
    'broadcast' => _t(
      '受限广播地址 (255.255.255.255)',
      '受限廣播位址 (255.255.255.255)',
      'Limited broadcast (255.255.255.255)',
      'リミテッドブロードキャスト (255.255.255.255)',
      'Difusión limitada (255.255.255.255)',
    ),
    _ => _t(
      '公网地址 (Global Unicast)',
      '公網位址 (Global Unicast)',
      'Public address (Global Unicast)',
      'パブリックアドレス (Global Unicast)',
      'Dirección pública (Global Unicast)',
    ),
  };
}

CidrCalcStrings get cidrS => CidrCalcStrings.of(appLanguage);
