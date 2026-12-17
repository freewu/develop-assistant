import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';

/// 五语言选择助手：简体中文 / 繁體中文 / English / 日本語 / Español。
String netTr(
  AppLanguage language,
  String zh,
  String tw,
  String en,
  String ja,
  String es,
) => switch (language) {
  AppLanguage.zhHans => zh,
  AppLanguage.zhHant => tw,
  AppLanguage.en => en,
  AppLanguage.ja => ja,
  AppLanguage.es => es,
};

/// 网络工具公共文案。
class NetStrings {
  const NetStrings(this.language);

  final AppLanguage language;

  static NetStrings get current => NetStrings(appLanguage);

  String _t(String zh, String tw, String en, String ja, String es) =>
      netTr(language, zh, tw, en, ja, es);

  String get copied =>
      _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
  String get copy => _t('复制', '複製', 'Copy', 'コピー', 'Copiar');
  String get valid => _t('有效', '有效', 'Valid', '有効', 'Válido');
  String get invalid => _t('无效', '無效', 'Invalid', '無効', 'No válido');
  String get none => '—';
  String get yes => _t('是', '是', 'Yes', 'はい', 'Sí');
  String get no => _t('否', '否', 'No', 'いいえ', 'No');
  String get results =>
      _t('计算结果', '計算結果', 'Result', '計算結果', 'Resultado');
  String get presets => _t(
    '快速示例',
    '快速範例',
    'Quick examples',
    'クイック例',
    'Ejemplos rápidos',
  );
  String get exportCsv =>
      _t('导出 CSV', '匯出 CSV', 'Export CSV', 'CSV エクスポート', 'Exportar CSV');
  String get invalidLines =>
      _t('无效行', '無效行', 'Invalid lines', '無効な行', 'Líneas no válidas');
  String get summary => _t('统计', '統計', 'Summary', '集計', 'Resumen');
  String get clear => _t('清空', '清空', 'Clear', 'クリア', 'Limpiar');
  String get copiedConfig => _t(
    '已复制配置',
    '已複製設定',
    'Config copied',
    '設定をコピーしました',
    'Configuración copiada',
  );
  String get copiedResult => _t(
    '已复制结果',
    '已複製結果',
    'Result copied',
    '結果をコピーしました',
    'Resultado copiado',
  );
  String get copiedCsv => _t(
    '已复制 CSV',
    '已複製 CSV',
    'CSV copied',
    'CSV をコピーしました',
    'CSV copiado',
  );
}

NetStrings get netS => NetStrings.current;
