import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';

class NvrCalcStrings {
  const NvrCalcStrings(this.language);

  final AppLanguage language;

  static NvrCalcStrings of(AppLanguage language) => NvrCalcStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '按码率估算录像容量：每小时每路 = 码率(Mbps) ÷ 8 × 3600 ÷ 1000 GB；容量采用硬盘厂商标称的十进制换算（1 TB = 1000 GB）。',
    '依碼率估算錄影容量：每小時每路 = 碼率(Mbps) ÷ 8 × 3600 ÷ 1000 GB；容量採用硬碟廠商標稱的十進位換算（1 TB = 1000 GB）。',
    'Capacity is estimated from bitrate: GB per camera per hour = Mbps ÷ 8 × 3600 ÷ 1000. Uses decimal disk labels (1 TB = 1000 GB).',
    'ビットレートから録画容量を概算します（1 カメラ 1 時間 = Mbps ÷ 8 × 3600 ÷ 1000 GB）。ディスク表記の 10 進換算（1 TB = 1000 GB）を使用。',
    'Capacidad estimada por bitrate: GB por cámara y hora = Mbps ÷ 8 × 3600 ÷ 1000. Usa etiquetas decimales de disco (1 TB = 1000 GB).',
  );
  String get inputTitle => _t(
    '录像参数',
    '錄影參數',
    'Recording parameters',
    '録画パラメータ',
    'Parámetros de grabación',
  );
  String get cameras =>
      _t('摄像头数量 (路)', '攝影機數量 (路)', 'Cameras', 'カメラ台数', 'Cámaras');
  String get bitrate => _t(
    '每路码率 (Mbps)',
    '每路碼率 (Mbps)',
    'Bitrate per camera (Mbps)',
    '1 台あたりのビットレート (Mbps)',
    'Bitrate por cámara (Mbps)',
  );
  String get hours => _t(
    '每天录像时长 (小时)',
    '每天錄影時長 (小時)',
    'Hours per day',
    '1 日の録画時間 (時間)',
    'Horas por día',
  );
  String get days =>
      _t('录像保存天数', '錄影保存天數', 'Retention days', '保存日数', 'Días de retención');
  String get overhead =>
      _t('冗余预留 (%)', '冗餘預留 (%)', 'Overhead (%)', 'オーバーヘッド (%)', 'Margen (%)');
  String get diskSize =>
      _t('单块硬盘容量', '單顆硬碟容量', 'Disk size', 'ディスク容量', 'Tamaño de disco');
  String get presets =>
      _t('快速示例', '快速範例', 'Quick examples', 'クイック例', 'Ejemplos rápidos');
  String get results => _t('估算结果', '估算結果', 'Estimate', '見積もり', 'Estimación');
  String get invalid => _t(
    '请输入有效参数：摄像头、码率、时长、天数需大于 0，每天时长不超过 24 小时，冗余预留 0–100',
    '請輸入有效參數：攝影機、碼率、時長、天數需大於 0，每天時長不超過 24 小時，冗餘預留 0–100',
    'Enter valid values: cameras, bitrate, hours, days must be > 0; hours ≤ 24; overhead 0–100',
    '有効な値を入力してください：カメラ・ビットレート・時間・日数は 0 より大きく、録画時間は 24 以内、オーバーヘッドは 0–100',
    'Introduce valores válidos: cámaras, bitrate, horas y días > 0; horas ≤ 24; margen 0–100',
  );
  String get hourLabel => _t(
    '单路每小时容量',
    '單路每小時容量',
    'Per camera per hour',
    '1 台 1 時間あたり',
    'Por cámara y hora',
  );
  String get dayLabel => _t(
    '单路每天容量',
    '單路每天容量',
    'Per camera per day',
    '1 台 1 日あたり',
    'Por cámara y día',
  );
  String get dayAllLabel => _t(
    '全部摄像头每天容量',
    '全部攝影機每天容量',
    'All cameras per day',
    '全カメラ 1 日あたり',
    'Todas las cámaras por día',
  );
  String get rawLabel => _t(
    '录像总容量 (不含冗余)',
    '錄影總容量 (不含冗餘)',
    'Raw capacity (no overhead)',
    '総容量 (冗餘なし)',
    'Capacidad bruta (sin margen)',
  );
  String get totalLabel => _t(
    '录像总容量 (含冗余)',
    '錄影總容量 (含冗餘)',
    'Total capacity (with overhead)',
    '総容量 (冗餘込み)',
    'Capacidad total (con margen)',
  );
  String get diskTotalLabel => _t(
    '硬盘总标称容量',
    '硬碟總標稱容量',
    'Total disk capacity',
    'ディスク合計容量',
    'Capacidad total de discos',
  );
  String get spareLabel =>
      _t('冗余余量', '冗餘餘量', 'Spare capacity', '余剰容量', 'Capacidad sobrante');
  String get disksLabel =>
      _t('所需硬盘数量', '所需硬碟數量', 'Disks required', '必要ディスク数', 'Discos necesarios');
  String get bitrateReference => _t(
    '常见分辨率码率参考 (Mbps)',
    '常見解析度碼率參考 (Mbps)',
    'Typical bitrates by resolution (Mbps)',
    '解像度別ビットレート目安 (Mbps)',
    'Bitrates típicos por resolución (Mbps)',
  );
  String get colResolution =>
      _t('分辨率', '解析度', 'Resolution', '解像度', 'Resolución');
  String get colPixels => _t('像素', '像素', 'Pixels', '画素数', 'Píxeles');
  String get h264 => 'H.264';
  String get h265 => 'H.265';
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');

  String presetName(String id) => switch (id) {
    'c4_1080' => _t(
      '4 路 1080P 全天录像',
      '4 路 1080P 全天錄影',
      '4× 1080P 24/7',
      '4 台 1080P 24 時間',
      '4× 1080P 24/7',
    ),
    'c8_4mp' => _t(
      '8 路 4MP 全天录像',
      '8 路 4MP 全天錄影',
      '8× 4MP 24/7',
      '8 台 4MP 24 時間',
      '8× 4MP 24/7',
    ),
    'c16_motion' => _t(
      '16 路移动侦测',
      '16 路移動偵測',
      '16× motion-triggered',
      '16 台 動体検知',
      '16× detección de movimiento',
    ),
    _ => _t(
      '4 路 4K 一周存储',
      '4 路 4K 一週儲存',
      '4× 4K, one week',
      '4 台 4K 1 週間',
      '4× 4K, una semana',
    ),
  };
}

NvrCalcStrings get nvrS => NvrCalcStrings.of(appLanguage);
