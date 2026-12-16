import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';

class BdpCalcStrings {
  const BdpCalcStrings(this.language);

  final AppLanguage language;

  static BdpCalcStrings of(AppLanguage language) => BdpCalcStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    'BDP（带宽时延积）= 带宽 × 往返时延，表示链路上已发出但确认未回的数据量；建议 TCP 窗口约为 2 × BDP。',
    'BDP（頻寬延遲積）= 頻寬 × 往返延遲，表示鏈路上已送出但確認未回的資料量；建議 TCP 視窗約為 2 × BDP。',
    'BDP = bandwidth × RTT: the data already in flight awaiting ACKs. A good TCP window is about 2 × BDP.',
    'BDP（帯域遅延積）= 帯域幅 × RTT。まだ ACK が返ってこない送信済みデータ量です。推奨 TCP ウィンドウは約 2 × BDP。',
    'BDP = ancho de banda × RTT: datos enviados a la espera de ACK. La ventana TCP recomendada es ~2 × BDP.',
  );
  String get bandwidth => _t('带宽', '頻寬', 'Bandwidth', '帯域幅', 'Ancho de banda');
  String get rtt => _t(
    '往返时延 RTT (ms)',
    '往返延遲 RTT (ms)',
    'Round-trip time RTT (ms)',
    '往復遅延 RTT (ms)',
    'Tiempo de ida y vuelta RTT (ms)',
  );
  String get inputTitle => _t(
    '链路参数',
    '鏈路參數',
    'Link parameters',
    'リンクパラメータ',
    'Parámetros del enlace',
  );
  String get presets =>
      _t('快速示例', '快速範例', 'Quick examples', 'クイック例', 'Ejemplos rápidos');
  String get results => _t('计算结果', '計算結果', 'Result', '計算結果', 'Resultado');
  String get invalid => _t(
    '请输入大于 0 的带宽与 RTT',
    '請輸入大於 0 的頻寬與 RTT',
    'Enter a bandwidth and RTT greater than 0',
    '帯域幅と RTT は 0 より大きい値を入力してください',
    'Introduce ancho de banda y RTT mayores que 0',
  );
  String get bandwidthLabel => _t(
    '链路带宽',
    '鏈路頻寬',
    'Link bandwidth',
    'リンク帯域幅',
    'Ancho de banda del enlace',
  );
  String get bdpBits =>
      _t('BDP (bit)', 'BDP (bit)', 'BDP (bits)', 'BDP (bit)', 'BDP (bits)');
  String get bdpBytes =>
      _t('BDP (byte)', 'BDP (byte)', 'BDP (bytes)', 'BDP (バイト)', 'BDP (bytes)');
  String get inFlight => _t(
    '在途数据包 (按 MSS 1460 折算)',
    '在途封包 (以 MSS 1460 換算)',
    'In-flight packets (MSS 1460)',
    '未確認パケット数 (MSS 1460)',
    'Paquetes en vuelo (MSS 1460)',
  );
  String get recommendWindow => _t(
    '建议 TCP 窗口 (2 × BDP)',
    '建議 TCP 視窗 (2 × BDP)',
    'Recommended TCP window (2 × BDP)',
    '推奨 TCP ウィンドウ (2 × BDP)',
    'Ventana TCP recomendada (2 × BDP)',
  );
  String get needScale => _t(
    '是否需要窗口缩放',
    '是否需要視窗縮放',
    'Window scaling needed',
    'ウィンドウスケーリング要否',
    '¿Necesita escalado de ventana?',
  );
  String get scaleFactor => _t(
    '建议窗口缩放系数',
    '建議視窗縮放係數',
    'Suggested window scale',
    '推奨ウィンドウスケール',
    'Factor de escala sugerido',
  );
  String get yes => _t('需要', '需要', 'Yes', '必要', 'Sí');
  String get no => _t('不需要', '不需要', 'No', '不要', 'No');
  String get rttReference => _t(
    '典型 RTT 参考值',
    '典型 RTT 參考值',
    'Typical RTT values',
    'RTT の目安',
    'Valores RTT típicos',
  );
  String get bandwidthReference => _t(
    '典型带宽参考值',
    '典型頻寬參考值',
    'Typical bandwidth values',
    '帯域幅の目安',
    'Valores de ancho de banda típicos',
  );
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');

  String presetName(String id) => switch (id) {
    'broadband' => _t(
      '100M 宽带 / 40ms',
      '100M 寬頻 / 40ms',
      '100M broadband / 40ms',
      '100M ブロードバンド / 40ms',
      'Banda ancha 100M / 40ms',
    ),
    'lan' => _t(
      '千兆局域网 / 1ms',
      '千兆區域網路 / 1ms',
      '1G LAN / 1ms',
      '1G LAN / 1ms',
      'LAN 1G / 1ms',
    ),
    'ocean' => _t(
      '跨洋链路 / 150ms',
      '跨洋鏈路 / 150ms',
      'Transoceanic link / 150ms',
      '大陸間リンク / 150ms',
      'Enlace transoceánico / 150ms',
    ),
    _ => _t(
      '卫星链路 / 500ms',
      '衛星鏈路 / 500ms',
      'Satellite link / 500ms',
      '衛星リンク / 500ms',
      'Enlace satelital / 500ms',
    ),
  };

  List<(String, String, String)> get rttRows => switch (language) {
    AppLanguage.zhHans => const [
      ('局域网 / 数据中心', '交换以太网，本地子网', '< 1 ms'),
      ('城域 / ISP', '本地对等互联，地区服务器', '1–10 ms'),
      ('同国家跨地区', '跨地区陆地光纤', '10–40 ms'),
      ('跨大陆 / 洲际', '例如美国–欧洲、美国–亚洲', '80–150 ms'),
      ('地球同步卫星', '约 36,000 公里单跳往返', '500–700 ms'),
    ],
    AppLanguage.zhHant => const [
      ('區域網路 / 資料中心', '交換乙太網路，本地子網', '< 1 ms'),
      ('城域 / ISP', '本地對等互連，地區伺服器', '1–10 ms'),
      ('同國家跨地區', '跨地區陸地光纖', '10–40 ms'),
      ('跨大陸 / 洲際', '例如美國–歐洲、美國–亞洲', '80–150 ms'),
      ('地球同步衛星', '約 36,000 公里單跳往返', '500–700 ms'),
    ],
    AppLanguage.en => const [
      ('LAN / Data center', 'Switched Ethernet, local subnet', '< 1 ms'),
      ('Metro / ISP', 'Local peering, regional servers', '1–10 ms'),
      (
        'Same country, long haul',
        'Terrestrial fiber across regions',
        '10–40 ms',
      ),
      ('Intercontinental', 'e.g. US–Europe, US–Asia', '80–150 ms'),
      (
        'Geostationary satellite',
        'One-hop round trip ~36,000 km',
        '500–700 ms',
      ),
    ],
    AppLanguage.ja => const [
      ('LAN / データセンター', 'スイッチドイーサネット、ローカルサブネット', '< 1 ms'),
      ('メトロ / ISP', 'ローカルピアリング、地域サーバー', '1–10 ms'),
      ('国内長距離', '地域間の地上光ファイバー', '10–40 ms'),
      ('大陸間 / 国際', '例: 米国–欧州、米国–アジア', '80–150 ms'),
      ('静止衛星', '約 36,000 km の片道 1 ホップ往復', '500–700 ms'),
    ],
    AppLanguage.es => const [
      ('LAN / Centro de datos', 'Ethernet conmutada, subred local', '< 1 ms'),
      ('Metro / ISP', 'Interconexión local, servidores regionales', '1–10 ms'),
      (
        'Mismo país, larga distancia',
        'Fibra terrestre entre regiones',
        '10–40 ms',
      ),
      ('Intercontinental', 'p. ej. EE. UU.–Europa, EE. UU.–Asia', '80–150 ms'),
      (
        'Satélite geoestacionario',
        'Ida y vuelta de un salto ~36.000 km',
        '500–700 ms',
      ),
    ],
  };

  List<(String, String, String)> get bandwidthRows => switch (language) {
    AppLanguage.zhHans => const [
      ('ADSL', 'xDSL 铜线接入', '5–24 Mbit/s'),
      ('VDSL / 固定无线', '短距铜线 / 无线接入', '25–100 Mbit/s'),
      ('有线电视 (DOCSIS)', 'HFC 同轴接入', '100–1000 Mbit/s'),
      ('光纤到户 (FTTH)', 'GPON / XGS-PON', '100 Mbit/s – 10 Gbit/s'),
      ('4G LTE', '移动蜂窝', '10–100 Mbit/s'),
      ('5G', '移动蜂窝', '100 Mbit/s – 1 Gbit/s+'),
      ('千兆以太网', '数据中心 / 园区网', '1 Gbit/s'),
      ('10 千兆以太网', '数据中心骨干', '10 Gbit/s'),
    ],
    AppLanguage.zhHant => const [
      ('ADSL', 'xDSL 銅線接入', '5–24 Mbit/s'),
      ('VDSL / 固定無線', '短距銅線 / 無線接入', '25–100 Mbit/s'),
      ('有線電視 (DOCSIS)', 'HFC 同軸接入', '100–1000 Mbit/s'),
      ('光纖到府 (FTTH)', 'GPON / XGS-PON', '100 Mbit/s – 10 Gbit/s'),
      ('4G LTE', '行動蜂巢', '10–100 Mbit/s'),
      ('5G', '行動蜂巢', '100 Mbit/s – 1 Gbit/s+'),
      ('千兆乙太網路', '資料中心 / 園區網路', '1 Gbit/s'),
      ('10 千兆乙太網路', '資料中心骨幹', '10 Gbit/s'),
    ],
    AppLanguage.en => const [
      ('ADSL', 'xDSL copper access', '5–24 Mbit/s'),
      (
        'VDSL / Fixed wireless',
        'Short copper / wireless access',
        '25–100 Mbit/s',
      ),
      ('Cable (DOCSIS)', 'HFC coax access', '100–1000 Mbit/s'),
      ('Fiber to the home (FTTH)', 'GPON / XGS-PON', '100 Mbit/s – 10 Gbit/s'),
      ('4G LTE', 'Mobile cellular', '10–100 Mbit/s'),
      ('5G', 'Mobile cellular', '100 Mbit/s – 1 Gbit/s+'),
      ('Gigabit Ethernet', 'Data center / campus', '1 Gbit/s'),
      ('10 Gigabit Ethernet', 'Data center backbone', '10 Gbit/s'),
    ],
    AppLanguage.ja => const [
      ('ADSL', 'xDSL 銅線アクセス', '5–24 Mbit/s'),
      ('VDSL / 固定無線', '短距離銅線 / 無線アクセス', '25–100 Mbit/s'),
      ('ケーブルテレビ (DOCSIS)', 'HFC 同軸アクセス', '100–1000 Mbit/s'),
      ('光ファイバー (FTTH)', 'GPON / XGS-PON', '100 Mbit/s – 10 Gbit/s'),
      ('4G LTE', 'モバイルセルラー', '10–100 Mbit/s'),
      ('5G', 'モバイルセルラー', '100 Mbit/s – 1 Gbit/s+'),
      ('ギガビットイーサネット', 'データセンター / キャンパス', '1 Gbit/s'),
      ('10 ギガビットイーサネット', 'データセンターバックボーン', '10 Gbit/s'),
    ],
    AppLanguage.es => const [
      ('ADSL', 'Acceso de cobre xDSL', '5–24 Mbit/s'),
      (
        'VDSL / Inalámbrico fijo',
        'Cobre corto / acceso inalámbrico',
        '25–100 Mbit/s',
      ),
      ('Cable (DOCSIS)', 'Acceso coaxial HFC', '100–1000 Mbit/s'),
      (
        'Fibra hasta el hogar (FTTH)',
        'GPON / XGS-PON',
        '100 Mbit/s – 10 Gbit/s',
      ),
      ('4G LTE', 'Celular móvil', '10–100 Mbit/s'),
      ('5G', 'Celular móvil', '100 Mbit/s – 1 Gbit/s+'),
      ('Gigabit Ethernet', 'Centro de datos / campus', '1 Gbit/s'),
      ('10 Gigabit Ethernet', 'Backbone del centro de datos', '10 Gbit/s'),
    ],
  };
}

BdpCalcStrings get bdpS => BdpCalcStrings.of(appLanguage);
