import '../../../../l10n/app_language.dart';
import '../../../../l10n/app_i18n.dart';

class CssColorsStrings {
  const CssColorsStrings(this.language);

  final AppLanguage language;

  static CssColorsStrings of(AppLanguage language) =>
      CssColorsStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '选择颜色格式与色板，单击色块即可复制对应颜色值（RGBA/HSLA 可调不透明度）。',
    '選擇顏色格式與色板，點擊色塊即可複製對應顏色值（RGBA/HSLA 可調不透明度）。',
    'Pick a color format and palette; click a swatch to copy its value (RGBA/HSLA support opacity).',
    '色形式とパレットを選び、色見本をクリックすると値をコピーします（RGBA/HSLA は不透明度対応）。',
    'Elige formato y paleta; haz clic en una muestra para copiar su valor (RGBA/HSLA admiten opacidad).',
  );
  String get paletteLabel => _t('色板', '色板', 'Palette', 'パレット', 'Paleta');
  String get searchLabel => _t('搜索', '搜尋', 'Search', '検索', 'Buscar');
  String get searchHint => _t(
    '按名称、色号或说明搜索当前色板',
    '依名稱、色號或說明搜尋目前色板',
    'Search current palette by name, code or description',
    '現在のパレットを名前・色番号・説明で検索',
    'Buscar en la paleta por nombre, código o descripción',
  );
  String get searchEmpty => _t(
    '没有匹配的颜色',
    '沒有符合的顏色',
    'No matching colors',
    '一致する色がありません',
    'No hay colores coincidentes',
  );
  String get typeLabel =>
      _t('颜色格式', '顏色格式', 'Color format', '色形式', 'Formato de color');
  String get textName =>
      _t('颜色名称', '顏色名稱', 'Color name', '色名', 'Nombre del color');
  String get opacityLabel => _t('不透明度', '不透明度', 'Opacity', '不透明度', 'Opacidad');
  String get copied => _t(
    '复制到粘贴板成功',
    '已複製到剪貼簿',
    'Copied to clipboard',
    'クリップボードにコピーしました',
    'Copiado al portapapeles',
  );
  String get clickTip => _t(
    '单击色块复制',
    '點擊色塊複製',
    'Click a swatch to copy',
    'クリックでコピー',
    'Haz clic para copiar',
  );
  String shownCount(int shown, int total) => _t(
    '显示 $shown / $total 种颜色',
    '顯示 $shown / $total 種顏色',
    'Showing $shown of $total colors',
    '$total 色中 $shown 色を表示',
    'Mostrando $shown de $total colores',
  );

  String paletteName(String key) => switch (key) {
    'chinese-traditional' => _t(
      '中国传统色彩',
      '中國傳統色彩',
      'Chinese Traditional Colors',
      '中国の伝統色',
      'Colores tradicionales chinos',
    ),
    'chinese-painting' => _t(
      '国画常用色彩',
      '國畫常用色彩',
      'Chinese Painting Colors',
      '中国画の常用色',
      'Colores de pintura china',
    ),
    'japanese-color' => _t(
      '日式配色',
      '日式配色',
      'Japanese Color Scheme',
      '和色',
      'Colores japoneses',
    ),
    'ral-classic' => _t(
      'RAL Classic 色卡',
      'RAL Classic 色卡',
      'RAL Classic',
      'RAL Classic',
      'RAL Classic',
    ),
    'css-color' => _t(
      'CSS 颜色表',
      'CSS 顏色表',
      'CSS Named Colors',
      'CSS 色名表',
      'Colores CSS',
    ),
    'hks-color' => _t(
      'HKS Color 色卡',
      'HKS Color 色卡',
      'HKS Color',
      'HKS Color',
      'HKS Color',
    ),
    'normal-rgb-color' => _t(
      '标准 RGB 颜色',
      '標準 RGB 顏色',
      'Standard RGB Colors',
      '標準 RGB 色',
      'Colores RGB estándar',
    ),
    'mard' => _t(
      'MARD 221 拼豆',
      'MARD 221 拼豆',
      'MARD 221 Beads',
      'MARD 221 ビーズ',
      'Cuentas MARD 221',
    ),
    'coco' => _t(
      'COCO 291 拼豆',
      'COCO 291 拼豆',
      'COCO 291 Beads',
      'COCO 291 ビーズ',
      'Cuentas COCO 291',
    ),
    'artkal' => _t(
      'Artkal 拼豆',
      'Artkal 拼豆',
      'Artkal Beads',
      'Artkal ビーズ',
      'Cuentas Artkal',
    ),
    'artkal-mini' => _t(
      'Artkal Mini 拼豆',
      'Artkal Mini 拼豆',
      'Artkal Mini Beads',
      'Artkal Mini ビーズ',
      'Cuentas Artkal Mini',
    ),
    'perler' => _t(
      'Perler 拼豆',
      'Perler 拼豆',
      'Perler Beads',
      'Perler ビーズ',
      'Cuentas Perler',
    ),
    'hama' => _t(
      'Hama 拼豆',
      'Hama 拼豆',
      'Hama Beads',
      'Hama ビーズ',
      'Cuentas Hama',
    ),
    _ => _t('DMC 绣线', 'DMC 繡線', 'DMC Floss', 'DMC 刺繍糸', 'Hilo DMC'),
  };
}

CssColorsStrings get colorsS => CssColorsStrings.of(appLanguage);
