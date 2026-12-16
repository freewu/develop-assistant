import '../../../../l10n/app_i18n.dart';
import '../../../../l10n/app_language.dart';
import 'color_convert_core.dart';

class ColorConvertStrings {
  const ColorConvertStrings(this.language);

  final AppLanguage language;

  static ColorConvertStrings of(AppLanguage language) =>
      ColorConvertStrings(language);

  String _t(String zh, String tw, String en, String ja, String es) =>
      switch (language) {
        AppLanguage.zhHans => zh,
        AppLanguage.zhHant => tw,
        AppLanguage.en => en,
        AppLanguage.ja => ja,
        AppLanguage.es => es,
      };

  String get banner => _t(
    '选择输入格式或使用自动识别，输入 / 选取颜色后实时得到各种格式与 7 组配色方案；点击结果即可复制。',
    '選擇輸入格式或使用自動識別，輸入 / 選取顏色後即時得到各種格式與 7 組配色方案；點擊結果即可複製。',
    'Choose an input format or let it auto-detect, then type or pick a color to get every format and 7 color schemes live. Click any result to copy.',
    '入力形式を選ぶか自動識別を使い、色を入力・選択すると各形式と 7 種類の配色スキームをリアルタイム表示。結果クリックでコピーできます。',
    'Elige un formato o usa la detección automática; escribe o elige un color para ver todos los formatos y 7 esquemas en vivo. Haz clic en un resultado para copiarlo.',
  );
  String get inputTitle =>
      _t('输入与选项', '輸入與選項', 'Input & options', '入力とオプション', 'Entrada y opciones');
  String get inputLabel =>
      _t('颜色值', '顏色值', 'Color value', '色の値', 'Valor de color');
  String get clear => _t('清除', '清除', 'Clear', 'クリア', 'Limpiar');
  String get copied => _t('已复制', '已複製', 'Copied', 'コピーしました', 'Copiado');
  String get copyOk => _t(
    '复制到剪贴板成功',
    '複製到剪貼簿成功',
    'Copied to clipboard',
    'クリップボードにコピーしました',
    'Copiado al portapapeles',
  );
  String get upperLabel => _t(
    '大写字符显示',
    '大寫字元顯示',
    'Uppercase letters',
    '大文字で表示',
    'Mostrar en mayúsculas',
  );
  String get pickColor =>
      _t('取色器', '取色器', 'Color picker', 'カラーピッカー', 'Selector de color');
  String get pickerTitle =>
      _t('选择颜色', '選擇顏色', 'Pick a color', '色を選択', 'Elegir un color');
  String get pickerHue => _t('色相', '色相', 'Hue', '色相', 'Tono');
  String get pickerSaturation =>
      _t('饱和度', '飽和度', 'Saturation', '彩度', 'Saturación');
  String get pickerValue => _t('明度', '明度', 'Value', '明度', 'Brillo');
  String get pickerOk => _t('确定', '確定', 'OK', 'OK', 'Aceptar');
  String get pickerCancel => _t('取消', '取消', 'Cancel', 'キャンセル', 'Cancelar');
  String get autoTag =>
      _t('自动识别', '自動識別', 'Auto-detected', '自動識別', 'Detectado automáticamente');
  String get resultsTitle =>
      _t('转换结果', '轉換結果', 'Results', '変換結果', 'Resultados');
  String get tabFormat => _t('格式', '格式', 'Formats', '形式', 'Formatos');
  String get tabScheme => _t('配色方案', '配色方案', 'Schemes', '配色スキーム', 'Esquemas');
  String get lblColor => _t('颜色', '顏色', 'Color', '色', 'Color');
  String get lblComp => _t('互补色', '互補色', 'Complement', '補色', 'Complementario');
  String get emptyHint => _t(
    '输入有效颜色后显示各格式结果',
    '輸入有效顏色後顯示各格式結果',
    'Enter a valid color to see conversions',
    '有効な色を入力すると各形式の結果が表示されます',
    'Introduce un color válido para ver las conversiones',
  );
  String get schemeHint => _t(
    '输入有效颜色后，自动生成相似 / 分离 / 三角 / 四角 / 方形 / 复合 / 双分离配色',
    '輸入有效顏色後，自動產生相似 / 分離 / 三角 / 四角 / 方形 / 複合 / 雙分離配色',
    'Enter a valid color to auto-generate analogous / split / triadic / tetradic / square / compound / double-split schemes',
    '有効な色を入力すると、類似 / 分裂 / 三色 / 四色 / 方形 / 複合 / 二重分裂の配色を自動生成します',
    'Introduce un color válido para generar esquemas análogo / dividido / tríada / tétrada / cuadrado / compuesto / doble dividido',
  );
  String get siA => _t('基于主色 ', '基於主色 ', 'Based on ', 'ベースカラー ', 'Basado en ');
  String get siB => _t(
    ' 的色相旋转生成，点击色块复制 HEX；',
    ' 的色相旋轉產生，點擊色塊複製 HEX；',
    ' hue rotations — click a swatch to copy HEX. ',
    ' の色相回転で生成。スウォッチをクリックで HEX をコピー。',
    ' y sus giros de tono; haz clic en una muestra para copiar el HEX. ',
  );
  String get siGray => _t(
    '若主色为灰色（无彩色），各方案颜色相同属正常现象',
    '若主色為灰色（無彩色），各方案顏色相同屬正常現象',
    'If the main color is gray (achromatic), all schemes look identical — that is expected.',
    'ベースカラーが無彩色（グレー）の場合、各スキームが同じ色になるのは正常です。',
    'Si el color principal es gris (acromático), todos los esquemas serán iguales; es normal.',
  );
  String get schemeMain => _t('主色', '主色', 'Main', 'ベース', 'Principal');
  String get mkMain => _t('(主)', '(主)', '(M)', '(主)', '(P)');
  String get mkComp => _t('(补)', '(補)', '(C)', '(補)', '(C)');
  String get titleMain => _t('(主色)', '(主色)', '(main)', '(ベース)', '(principal)');
  String get titleComp =>
      _t('(互补)', '(互補)', '(complement)', '(補色)', '(complementario)');
  String get clickHex => _t(
    ' · 点击复制 HEX',
    ' · 點擊複製 HEX',
    ' · click to copy HEX',
    ' · クリックで HEX をコピー',
    ' · clic para copiar HEX',
  );

  String typeLabel(String type) {
    if (type == kColorAuto) {
      return _t('自动识别', '自動識別', 'Auto', '自動識別', 'Automático');
    }
    return type;
  }

  String placeholder(String type) {
    switch (type) {
      case kColorAuto:
        return _t(
          '自动识别颜色格式: 支持 HEX / RGB / HSL / HSV / CMYK / LAB / LCH / XYZ (带前缀或 (a,b,c) 元组; 取色器默认按 HEX)',
          '自動識別顏色格式: 支援 HEX / RGB / HSL / HSV / CMYK / LAB / LCH / XYZ (帶前綴或 (a,b,c) 元組; 取色器預設按 HEX)',
          'Auto-detect the color format: supports HEX / RGB / HSL / HSV / CMYK / LAB / LCH / XYZ (prefixed or (a,b,c) tuples; the color picker defaults to HEX)',
          '色形式を自動識別: HEX / RGB / HSL / HSV / CMYK / LAB / LCH / XYZ（接頭辞付きまたは (a,b,c) タプル、ピッカーは HEX 既定）',
          'Detección automática: admite HEX / RGB / HSL / HSV / CMYK / LAB / LCH / XYZ (con prefijo o tuplas (a,b,c); el selector usa HEX por defecto)',
        );
      case kColorHex:
        return _t(
          '输入 #RRGGBB / #RGB / RRGGBB 格式字符串',
          '輸入 #RRGGBB / #RGB / RRGGBB 格式字串',
          'Enter #RRGGBB / #RGB / RRGGBB string',
          '#RRGGBB / #RGB / RRGGBB 形式の文字列を入力',
          'Introduce una cadena #RRGGBB / #RGB / RRGGBB',
        );
      case kColorRgb:
        return _t(
          '输入 RGB(R,G,B)  / RGBA(R,G,B,A) / (R,G,B) / (R,G,B,A) 格式字符串',
          '輸入 RGB(R,G,B)  / RGBA(R,G,B,A) / (R,G,B) / (R,G,B,A) 格式字串',
          'Enter RGB(R,G,B) / RGBA(R,G,B,A) / (R,G,B) / (R,G,B,A) string',
          'RGB(R,G,B) / RGBA(R,G,B,A) / (R,G,B) / (R,G,B,A) 形式の文字列を入力',
          'Introduce una cadena RGB(R,G,B) / RGBA(R,G,B,A) / (R,G,B) / (R,G,B,A)',
        );
      case kColorHsl:
        return _t(
          '输入 HSL(H,S,L)  / HSLA(H,S,L,A) / (H,S,L) / (H,S,L,A) 格式字符串',
          '輸入 HSL(H,S,L)  / HSLA(H,S,L,A) / (H,S,L) / (H,S,L,A) 格式字串',
          'Enter HSL(H,S,L) / HSLA(H,S,L,A) / (H,S,L) / (H,S,L,A) string',
          'HSL(H,S,L) / HSLA(H,S,L,A) / (H,S,L) / (H,S,L,A) 形式の文字列を入力',
          'Introduce una cadena HSL(H,S,L) / HSLA(H,S,L,A) / (H,S,L) / (H,S,L,A)',
        );
      case kColorCmyk:
        return _t(
          '输入 CMYK(C,M,Y,K) / (C,M,Y,K) 格式字符串',
          '輸入 CMYK(C,M,Y,K) / (C,M,Y,K) 格式字串',
          'Enter CMYK(C,M,Y,K) / (C,M,Y,K) string',
          'CMYK(C,M,Y,K) / (C,M,Y,K) 形式の文字列を入力',
          'Introduce una cadena CMYK(C,M,Y,K) / (C,M,Y,K)',
        );
      case kColorHsv:
        return _t(
          '输入 HSV(H,S,V) / (H,S,V) 格式字符串',
          '輸入 HSV(H,S,V) / (H,S,V) 格式字串',
          'Enter HSV(H,S,V) / (H,S,V) string',
          'HSV(H,S,V) / (H,S,V) 形式の文字列を入力',
          'Introduce una cadena HSV(H,S,V) / (H,S,V)',
        );
      case kColorLab:
        return _t(
          '输入 LAB(L,A,B) / (L,A,B) 格式字符串',
          '輸入 LAB(L,A,B) / (L,A,B) 格式字串',
          'Enter LAB(L,A,B) / (L,A,B) string',
          'LAB(L,A,B) / (L,A,B) 形式の文字列を入力',
          'Introduce una cadena LAB(L,A,B) / (L,A,B)',
        );
      case kColorLch:
        return _t(
          '输入 LCH(L,C,H) / (L,C,H) 格式字符串',
          '輸入 LCH(L,C,H) / (L,C,H) 格式字串',
          'Enter LCH(L,C,H) / (L,C,H) string',
          'LCH(L,C,H) / (L,C,H) 形式の文字列を入力',
          'Introduce una cadena LCH(L,C,H) / (L,C,H)',
        );
      case kColorXyz:
      default:
        return _t(
          '输入 XYZ(X,Y,Z) / (X,Y,Z) 格式字符串',
          '輸入 XYZ(X,Y,Z) / (X,Y,Z) 格式字串',
          'Enter XYZ(X,Y,Z) / (X,Y,Z) string',
          'XYZ(X,Y,Z) / (X,Y,Z) 形式の文字列を入力',
          'Introduce una cadena XYZ(X,Y,Z) / (X,Y,Z)',
        );
    }
  }

  String schemeLabel(String key) => switch (key) {
    'analogous' => _t('相似色', '相似色', 'Analogous', '類似色', 'Análogo'),
    'split' => _t('分离色', '分離色', 'Split-complementary', '分裂補色', 'Dividido'),
    'triadic' => _t('三角色', '三角色', 'Triadic', '三色', 'Tríada'),
    'tetradic' => _t('四角色', '四角色', 'Tetradic', '四色', 'Tétrada'),
    'square' => _t('方形色', '方形色', 'Square', '方形', 'Cuadrado'),
    'compound' => _t('复合色', '複合色', 'Compound', '複合', 'Compuesto'),
    'doubleSplit' => _t(
      '双分离色',
      '雙分離色',
      'Double split',
      '二重分裂',
      'Doble dividido',
    ),
    _ => key,
  };

  String schemeDesc(String key) => switch (key) {
    'analogous' => _t(
      '主色在色轮上相邻 ±30° 的颜色, 过渡柔和统一',
      '主色在色輪上相鄰 ±30° 的顏色, 過渡柔和統一',
      'Colors ±30° from the main color on the color wheel — soft, harmonious transition',
      '色相環でベースカラーに隣接する ±30° の色。やわらかく統一感のある変化',
      'Colores a ±30° del principal en el círculo cromático: transición suave y armoniosa',
    ),
    'split' => _t(
      '主色与互补色两侧 30° 的颜色 (150°/210°), 对比强烈不失柔和',
      '主色與互補色兩側 30° 的顏色 (150°/210°), 對比強烈不失柔和',
      'Colors 30° on both sides of the complement (150°/210°) — strong contrast yet soft',
      '補色の両側 30° の色 (150°/210°)。強いコントラストとやわらかさを両立',
      'Colores a 30° a ambos lados del complementario (150°/210°): contraste fuerte pero suave',
    ),
    'triadic' => _t(
      '色轮上相隔 120° 的三色 (0°/120°/240°), 均衡活泼',
      '色輪上相隔 120° 的三色 (0°/120°/240°), 均衡活潑',
      'Three colors 120° apart (0°/120°/240°) — balanced and lively',
      '色相環で 120° 間隔の三色 (0°/120°/240°)。バランスが良く活発',
      'Tres colores separados 120° (0°/120°/240°): equilibrado y vivo',
    ),
    'tetradic' => _t(
      '两组互补色错开 60° 的矩形四色 (0°/60°/180°/240°)',
      '兩組互補色錯開 60° 的矩形四色 (0°/60°/180°/240°)',
      'Two complementary pairs offset by 60° in a rectangle (0°/60°/180°/240°)',
      '2 組の補色を 60° ずらした矩形の四色 (0°/60°/180°/240°)',
      'Dos pares complementarios desplazados 60° en un rectángulo (0°/60°/180°/240°)',
    ),
    'square' => _t(
      '色轮上 90° 等距的四色 (0°/90°/180°/270°)',
      '色輪上 90° 等距的四色 (0°/90°/180°/270°)',
      'Four colors evenly spaced 90° apart (0°/90°/180°/270°)',
      '色相環を 90° ずつ等分した四色 (0°/90°/180°/270°)',
      'Cuatro colores espaciados 90° (0°/90°/180°/270°)',
    ),
    'compound' => _t(
      '主色、互补色及各自的邻近过渡色 (Adobe Compound 风格)',
      '主色、互補色及各自的鄰近過渡色 (Adobe Compound 風格)',
      'Main, complement and their neighboring transition colors (Adobe Compound style)',
      'ベースカラー・補色とそれぞれの隣接色 (Adobe Compound 風)',
      'Principal, complementario y sus colores de transición vecinos (estilo Adobe Compound)',
    ),
    'doubleSplit' => _t(
      '主色两侧相似色与其互补两侧的组合 (5 色)',
      '主色兩側相似色與其互補兩側的組合 (5 色)',
      'Analogous colors of the main color plus both sides of its complement (5 colors)',
      'ベースカラーの類似色と補色の両側を組み合わせた 5 色',
      'Análogos del principal más ambos lados de su complementario (5 colores)',
    ),
    _ => '',
  };
}

ColorConvertStrings get colorS => ColorConvertStrings.of(appLanguage);
