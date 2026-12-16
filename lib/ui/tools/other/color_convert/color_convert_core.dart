// 颜色格式转换纯逻辑层：移植 color-convert 所需转换，支持 AUTO 识别与配色方案。

import 'dart:math' as math;

import 'color_names.dart';

/// 输入颜色类型（AUTO 为自动识别）。
const String kColorAuto = 'AUTO';
const String kColorHex = 'HEX';
const String kColorRgb = 'RGB';
const String kColorHsl = 'HSL';
const String kColorCmyk = 'CMYK';
const String kColorHsv = 'HSV';
const String kColorLab = 'LAB';
const String kColorLch = 'LCH';
const String kColorXyz = 'XYZ';

const List<String> kColorInputTypes = <String>[
  kColorAuto,
  kColorHex,
  kColorRgb,
  kColorHsl,
  kColorCmyk,
  kColorHsv,
  kColorLab,
  kColorLch,
  kColorXyz,
];

/// 输出颜色格式。
const String kColorKeyword = 'KEYWORD';
const String kColorComplementary = 'ComplementaryColor';

/// 与 JS `Math.round` 一致（0.5 向 +∞ 取整）。
int _jsRound(num value) => (value + 0.5).floor();

double _orZero(double value) => (value.isNaN || value == 0) ? 0.0 : value;

// ==================== color-convert 基础转换 ====================

List<int> _hexToRgb(String hex) {
  final match = RegExp(
    r'[a-f0-9]{6}|[a-f0-9]{3}',
    caseSensitive: false,
  ).firstMatch(hex);
  if (match == null) return <int>[0, 0, 0];
  var colorString = match[0]!;
  if (colorString.length == 3) {
    colorString = colorString.split('').map((c) => '$c$c').join();
  }
  final integer = int.parse(colorString, radix: 16);
  return <int>[(integer >> 16) & 0xFF, (integer >> 8) & 0xFF, integer & 0xFF];
}

String _rgbToHex(List<double> rgb) {
  final integer =
      ((_jsRound(rgb[0]) & 0xFF) << 16) +
      ((_jsRound(rgb[1]) & 0xFF) << 8) +
      (_jsRound(rgb[2]) & 0xFF);
  final string = integer.toRadixString(16).toUpperCase();
  return '000000'.substring(string.length) + string;
}

List<double> _rgbToHsl(List<double> rgb) {
  final r = rgb[0] / 255;
  final g = rgb[1] / 255;
  final b = rgb[2] / 255;
  final min = math.min(r, math.min(g, b));
  final max = math.max(r, math.max(g, b));
  final delta = max - min;
  var h = 0.0;
  var s = 0.0;
  if (max == min) {
    h = 0;
  } else if (r == max) {
    h = (g - b) / delta;
  } else if (g == max) {
    h = 2 + (b - r) / delta;
  } else {
    h = 4 + (r - g) / delta;
  }
  h = math.min(h * 60, 360).toDouble();
  if (h < 0) h += 360;

  final l = (min + max) / 2;
  if (max == min) {
    s = 0;
  } else if (l <= 0.5) {
    s = delta / (max + min);
  } else {
    s = delta / (2 - max - min);
  }
  return <double>[h, s * 100, l * 100];
}

List<double> _rgbToHsv(List<double> rgb) {
  final r = rgb[0] / 255;
  final g = rgb[1] / 255;
  final b = rgb[2] / 255;
  final v = math.max(r, math.max(g, b));
  final diff = v - math.min(r, math.min(g, b));
  double diffc(double c) => (v - c) / 6 / diff + 1 / 2;
  var h = 0.0;
  var s = 0.0;
  if (diff == 0) {
    h = 0;
    s = 0;
  } else {
    s = diff / v;
    final rdif = diffc(r);
    final gdif = diffc(g);
    final bdif = diffc(b);
    if (r == v) {
      h = bdif - gdif;
    } else if (g == v) {
      h = (1 / 3) + rdif - bdif;
    } else {
      h = (2 / 3) + gdif - rdif;
    }
    if (h < 0) {
      h += 1;
    } else if (h > 1) {
      h -= 1;
    }
  }
  return <double>[h * 360, s * 100, v * 100];
}

List<double> _rgbToCmyk(List<double> rgb) {
  final r = rgb[0] / 255;
  final g = rgb[1] / 255;
  final b = rgb[2] / 255;
  final k = math.min(1 - r, math.min(1 - g, 1 - b));
  final c = _orZero((1 - r - k) / (1 - k));
  final m = _orZero((1 - g - k) / (1 - k));
  final y = _orZero((1 - b - k) / (1 - k));
  return <double>[c * 100, m * 100, y * 100, k * 100];
}

List<double> _rgbToXyz(List<double> rgb) {
  var r = rgb[0] / 255;
  var g = rgb[1] / 255;
  var b = rgb[2] / 255;
  r = r > 0.04045 ? math.pow((r + 0.055) / 1.055, 2.4).toDouble() : r / 12.92;
  g = g > 0.04045 ? math.pow((g + 0.055) / 1.055, 2.4).toDouble() : g / 12.92;
  b = b > 0.04045 ? math.pow((b + 0.055) / 1.055, 2.4).toDouble() : b / 12.92;
  final x = r * 0.4124 + g * 0.3576 + b * 0.1805;
  final y = r * 0.2126 + g * 0.7152 + b * 0.0722;
  final z = r * 0.0193 + g * 0.1192 + b * 0.9505;
  return <double>[x * 100, y * 100, z * 100];
}

List<double> _rgbToLab(List<double> rgb) {
  final xyz = _rgbToXyz(rgb);
  var x = xyz[0] / 95.047;
  var y = xyz[1] / 100;
  var z = xyz[2] / 108.883;
  double f(double v) =>
      v > 0.008856 ? math.pow(v, 1 / 3).toDouble() : 7.787 * v + 16 / 116;
  x = f(x);
  y = f(y);
  z = f(z);
  return <double>[116 * y - 16, 500 * (x - y), 200 * (y - z)];
}

List<double> _hslToRgb(List<double> hsl) {
  final h = hsl[0] / 360;
  final s = hsl[1] / 100;
  final l = hsl[2] / 100;
  if (s == 0) {
    final val = l * 255;
    return <double>[val, val, val];
  }
  final t2 = l < 0.5 ? l * (1 + s) : l + s - l * s;
  final t1 = 2 * l - t2;
  final rgb = <double>[0, 0, 0];
  for (var i = 0; i < 3; i++) {
    var t3 = h + 1 / 3 * -(i - 1);
    if (t3 < 0) t3 += 1;
    if (t3 > 1) t3 -= 1;
    final double val;
    if (6 * t3 < 1) {
      val = t1 + (t2 - t1) * 6 * t3;
    } else if (2 * t3 < 1) {
      val = t2;
    } else if (3 * t3 < 2) {
      val = t1 + (t2 - t1) * (2 / 3 - t3) * 6;
    } else {
      val = t1;
    }
    rgb[i] = val * 255;
  }
  return rgb;
}

List<double> _hsvToRgb(List<double> hsv) {
  final h = hsv[0] / 60;
  final s = hsv[1] / 100;
  var v = hsv[2] / 100;
  final hi = h.floor() % 6;
  final f = h - h.floor();
  final p = 255 * v * (1 - s);
  final q = 255 * v * (1 - (s * f));
  final t = 255 * v * (1 - (s * (1 - f)));
  v *= 255;
  switch (hi) {
    case 0:
      return <double>[v, t, p];
    case 1:
      return <double>[q, v, p];
    case 2:
      return <double>[p, v, t];
    case 3:
      return <double>[p, q, v];
    case 4:
      return <double>[t, p, v];
    default:
      return <double>[v, p, q];
  }
}

List<double> _cmykToRgb(List<double> cmyk) {
  final c = cmyk[0] / 100;
  final m = cmyk[1] / 100;
  final y = cmyk[2] / 100;
  final k = cmyk[3] / 100;
  final r = 1 - math.min(1, c * (1 - k) + k);
  final g = 1 - math.min(1, m * (1 - k) + k);
  final b = 1 - math.min(1, y * (1 - k) + k);
  return <double>[r * 255, g * 255, b * 255];
}

List<double> _xyzToRgb(List<double> xyz) {
  final x = xyz[0] / 100;
  final y = xyz[1] / 100;
  final z = xyz[2] / 100;
  var r = x * 3.2406 + y * -1.5372 + z * -0.4986;
  var g = x * -0.9689 + y * 1.8758 + z * 0.0415;
  var b = x * 0.0557 + y * -0.2040 + z * 1.0570;
  r = r > 0.0031308
      ? 1.055 * math.pow(r, 1.0 / 2.4).toDouble() - 0.055
      : r * 12.92;
  g = g > 0.0031308
      ? 1.055 * math.pow(g, 1.0 / 2.4).toDouble() - 0.055
      : g * 12.92;
  b = b > 0.0031308
      ? 1.055 * math.pow(b, 1.0 / 2.4).toDouble() - 0.055
      : b * 12.92;
  r = math.min(math.max(0, r), 1);
  g = math.min(math.max(0, g), 1);
  b = math.min(math.max(0, b), 1);
  return <double>[r * 255, g * 255, b * 255];
}

List<double> _labToXyz(List<double> lab) {
  final l = lab[0];
  final a = lab[1];
  final b = lab[2];
  var y = (l + 16) / 116;
  var x = a / 500 + y;
  var z = y - b / 200;
  final y2 = y * y * y;
  final x2 = x * x * x;
  final z2 = z * z * z;
  y = y2 > 0.008856 ? y2 : (y - 16 / 116) / 7.787;
  x = x2 > 0.008856 ? x2 : (x - 16 / 116) / 7.787;
  z = z2 > 0.008856 ? z2 : (z - 16 / 116) / 7.787;
  return <double>[x * 95.047, y * 100, z * 108.883];
}

List<double> _labToLch(List<double> lab) {
  final l = lab[0];
  final a = lab[1];
  final b = lab[2];
  var h = math.atan2(b, a) * 360 / 2 / math.pi;
  if (h < 0) h += 360;
  final c = math.sqrt(a * a + b * b);
  return <double>[l, c, h];
}

List<double> _lchToLab(List<double> lch) {
  final l = lch[0];
  final c = lch[1];
  final h = lch[2];
  final hr = h / 360 * 2 * math.pi;
  return <double>[l, c * math.cos(hr), c * math.sin(hr)];
}

final Map<String, String> _reverseKeywords = () {
  final map = <String, String>{};
  for (final entry in kCssColorNames.entries) {
    final v = entry.value;
    map['${v[0]},${v[1]},${v[2]}'] = entry.key;
  }
  return map;
}();

String _rgbToKeyword(List<double> rgb) {
  final key = '${rgb[0].toInt()},${rgb[1].toInt()},${rgb[2].toInt()}';
  final reversed = _reverseKeywords[key];
  if (reversed != null) return reversed;
  var closest = double.infinity;
  var keyword = '';
  for (final entry in kCssColorNames.entries) {
    final value = entry.value;
    final dr = rgb[0] - value[0];
    final dg = rgb[1] - value[1];
    final db = rgb[2] - value[2];
    final distance = dr * dr + dg * dg + db * db;
    if (distance < closest) {
      closest = distance;
      keyword = entry.key;
    }
  }
  return keyword;
}

List<int> _rounded(List<double> values) =>
    values.map((v) => _jsRound(v)).toList(growable: false);

// ==================== 对外：生成颜色字符串 ====================

String _stripHexMark(String color) => color.replaceFirst('#', '');

/// 由 HEX 值生成指定格式的字符串（大小写由调用方统一处理）。
String formatColorString(String color, String colorType) {
  final clean = _stripHexMark(color);
  switch (colorType) {
    case kColorKeyword:
      return _rgbToKeyword(_hexToRgb(clean).map((e) => e.toDouble()).toList());
    case kColorHex:
      return '#$clean';
    case kColorRgb:
      final rgb = _hexToRgb(clean);
      return 'rgb(${rgb[0]}, ${rgb[1]}, ${rgb[2]})';
    case kColorHsl:
      final hsl = _rounded(
        _rgbToHsl(_hexToRgb(clean).map((e) => e.toDouble()).toList()),
      );
      return 'hsl(${hsl[0]}, ${hsl[1]}, ${hsl[2]})';
    case kColorHsv:
      final hsv = _rounded(
        _rgbToHsv(_hexToRgb(clean).map((e) => e.toDouble()).toList()),
      );
      return 'hsv(${hsv[0]}, ${hsv[1]}, ${hsv[2]})';
    case kColorCmyk:
      final cmyk = _rounded(
        _rgbToCmyk(_hexToRgb(clean).map((e) => e.toDouble()).toList()),
      );
      return 'cmyk(${cmyk[0]}, ${cmyk[1]}, ${cmyk[2]}, ${cmyk[3]})';
    case kColorLab:
      final lab = _rounded(
        _rgbToLab(_hexToRgb(clean).map((e) => e.toDouble()).toList()),
      );
      return 'lab(${lab[0]}, ${lab[1]}, ${lab[2]})';
    case kColorLch:
      final rgb = _hexToRgb(clean).map((e) => e.toDouble()).toList();
      final lch = _rounded(_labToLch(_rgbToLab(rgb)));
      return 'lch(${lch[0]}, ${lch[1]}, ${lch[2]})';
    case kColorXyz:
      final xyz = _rounded(
        _rgbToXyz(_hexToRgb(clean).map((e) => e.toDouble()).toList()),
      );
      return 'xyz(${xyz[0]}, ${xyz[1]}, ${xyz[2]})';
    case kColorComplementary:
      return calcComplementaryColorHex(clean);
  }
  return clean;
}

/// 自动识别输入文本的颜色格式，无法识别返回空串。
String detectColorType(String color) {
  final s = color.trim();
  if (s.isEmpty) return '';
  final lower = s.toLowerCase();
  if (RegExp(r'^rgba?\(').hasMatch(lower)) return kColorRgb;
  if (RegExp(r'^hsla?\(').hasMatch(lower)) return kColorHsl;
  if (RegExp(r'^hsv\(').hasMatch(lower)) return kColorHsv;
  if (RegExp(r'^cmyk\(').hasMatch(lower)) return kColorCmyk;
  if (RegExp(r'^lab\(').hasMatch(lower)) return kColorLab;
  if (RegExp(r'^lch\(').hasMatch(lower)) return kColorLch;
  if (RegExp(r'^xyz\(').hasMatch(lower)) return kColorXyz;

  if (RegExp(r'^\(?\s*-?\d[^()]*\)?$').hasMatch(s) && s.contains(',')) {
    final channels = s.split(',').length;
    if (channels == 4) return kColorCmyk;
    if (channels == 3) return s.contains('%') ? kColorHsl : kColorRgb;
  }

  if (s.startsWith('#') ||
      RegExp(r'^[0-9a-fA-F]{3}$').hasMatch(s) ||
      RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(s)) {
    return kColorHex;
  }
  return '';
}

/// 把指定格式的颜色文本转换成 HEX（RGB/HSL 等返回 6 位大写 HEX，不带 #）。
String translateToHex(String color, String colorType) {
  if (colorType == kColorAuto) {
    final detected = detectColorType(color);
    return detected.isEmpty ? '' : translateToHex(color, detected);
  }
  var cleaned = color.replaceAll(' ', '').replaceAll('%', '');
  final chan = r'(-?\d+(?:\.\d+)?)';
  final re3 = RegExp('\\($chan,$chan,$chan\\)');
  final re4 = RegExp('\\($chan,$chan,$chan,$chan\\)');
  double toNum(String s) => double.parse(s);

  switch (colorType) {
    case kColorHex:
      return cleaned;
    case kColorRgb:
      var m = re3.firstMatch(cleaned);
      m ??= re4.firstMatch(cleaned);
      if (m != null) {
        return _rgbToHex(<double>[toNum(m[1]!), toNum(m[2]!), toNum(m[3]!)]);
      }
      break;
    case kColorHsl:
      var m = re3.firstMatch(cleaned);
      m ??= re4.firstMatch(cleaned);
      if (m != null) {
        return _rgbToHex(
          _hslToRgb(<double>[toNum(m[1]!), toNum(m[2]!), toNum(m[3]!)]),
        );
      }
      break;
    case kColorHsv:
      final m = re3.firstMatch(cleaned);
      if (m != null) {
        return _rgbToHex(
          _hsvToRgb(<double>[toNum(m[1]!), toNum(m[2]!), toNum(m[3]!)]),
        );
      }
      break;
    case kColorCmyk:
      final m = re4.firstMatch(cleaned);
      if (m != null) {
        return _rgbToHex(
          _cmykToRgb(<double>[
            toNum(m[1]!),
            toNum(m[2]!),
            toNum(m[3]!),
            toNum(m[4]!),
          ]),
        );
      }
      break;
    case kColorLab:
      final m = re3.firstMatch(cleaned);
      if (m != null) {
        return _rgbToHex(
          _xyzToRgb(
            _labToXyz(<double>[toNum(m[1]!), toNum(m[2]!), toNum(m[3]!)]),
          ),
        );
      }
      break;
    case kColorLch:
      final m = re3.firstMatch(cleaned);
      if (m != null) {
        return _rgbToHex(
          _xyzToRgb(
            _labToXyz(
              _lchToLab(<double>[toNum(m[1]!), toNum(m[2]!), toNum(m[3]!)]),
            ),
          ),
        );
      }
      break;
    case kColorXyz:
      final m = re3.firstMatch(cleaned);
      if (m != null) {
        return _rgbToHex(
          _xyzToRgb(<double>[toNum(m[1]!), toNum(m[2]!), toNum(m[3]!)]),
        );
      }
      break;
  }
  return '';
}

/// 9 个输入类型（含 AUTO）中取 HEX 的便捷封装（取色器 / 预览使用）。
String colorTypeOrHex(String? type) {
  if (type == null || type.isEmpty || type == kColorAuto) return kColorHex;
  return type;
}

/// 解析 HEX 为 [r, g, b]（兼容 3 / 6 位与有无 #）。
List<int> colorHexToRgb(String hex) => _hexToRgb(_stripHexMark(hex));

/// 由 0-360 色相、0-100 饱和度 / 明度生成小写 `#rrggbb`。
String hsvToHex(num h, num s, num v) {
  final rgb = _hsvToRgb(<double>[h.toDouble(), s.toDouble(), v.toDouble()]);
  return '#${_rgbToHex(rgb).toLowerCase()}';
}

/// 由 HEX 生成互补色（大写 `#RRGGBB`）。
String calcComplementaryColorHex(String color) {
  final clean = _stripHexMark(color).trim();
  final channels = _hexToRgb(clean);
  return '#${_rgbToHex(<double>[(255 - channels[0]).toDouble(), (255 - channels[1]).toDouble(), (255 - channels[2]).toDouble()])}';
}

/// 单个输出格式的转换结果。
class ColorResult {
  const ColorResult({
    required this.hex,
    required this.rgb,
    required this.hsl,
    required this.cmyk,
    required this.hsv,
    required this.lab,
    required this.lch,
    required this.xyz,
    required this.keyword,
    required this.complementaryColor,
  });

  static const ColorResult empty = ColorResult(
    hex: '',
    rgb: '',
    hsl: '',
    cmyk: '',
    hsv: '',
    lab: '',
    lch: '',
    xyz: '',
    keyword: '',
    complementaryColor: '',
  );

  final String hex;
  final String rgb;
  final String hsl;
  final String cmyk;
  final String hsv;
  final String lab;
  final String lch;
  final String xyz;
  final String keyword;
  final String complementaryColor;

  bool get isEmpty => hex.isEmpty;
}

String _applyCase(String value, bool upper) =>
    upper ? value.toUpperCase() : value.toLowerCase();

/// 由 HEX 生成全部输出行；[upper] 控制字母大小写（默认小写，与 magic-tools 一致）。
ColorResult buildColorResult(String inputHex, {bool upper = false}) {
  final hex = inputHex.trim();
  if (hex.isEmpty) return ColorResult.empty;
  String out(String type) => _applyCase(formatColorString(hex, type), upper);
  return ColorResult(
    hex: out(kColorHex),
    rgb: out(kColorRgb),
    hsl: out(kColorHsl),
    cmyk: out(kColorCmyk),
    hsv: out(kColorHsv),
    lab: out(kColorLab),
    lch: out(kColorLch),
    xyz: out(kColorXyz),
    keyword: out(kColorKeyword),
    complementaryColor: out(kColorComplementary),
  );
}

// ==================== 配色方案 ====================

/// 配色方案中的单个颜色。
class SchemeColor {
  const SchemeColor({
    required this.hex,
    required this.offset,
    required this.isMain,
    required this.isComplement,
  });

  final String hex;
  final int offset;
  final bool isMain;
  final bool isComplement;
}

/// 一组配色方案。
class ColorScheme {
  const ColorScheme({required this.key, required this.colors});

  final String key;
  final List<SchemeColor> colors;
}

class _SchemeDef {
  const _SchemeDef(this.key, this.offsets);
  final String key;
  final List<int> offsets;
}

const List<_SchemeDef> _schemeDefs = <_SchemeDef>[
  _SchemeDef('analogous', <int>[0, -30, 30]),
  _SchemeDef('split', <int>[0, 150, 210]),
  _SchemeDef('triadic', <int>[0, 120, 240]),
  _SchemeDef('tetradic', <int>[0, 60, 180, 240]),
  _SchemeDef('square', <int>[0, 90, 180, 270]),
  _SchemeDef('compound', <int>[0, 30, 150, 180]),
  _SchemeDef('doubleSplit', <int>[0, -30, 30, 150, 210]),
];

/// 根据主色 HEX 计算 7 组配色方案；空串 / 非法值返回空列表。
List<ColorScheme> calcColorSchemes(String color) {
  final hexStr = color.replaceFirst('#', '').trim();
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hexStr)) return <ColorScheme>[];
  final hsl = _rounded(
    _rgbToHsl(_hexToRgb(hexStr).map((e) => e.toDouble()).toList()),
  );
  final h = hsl[0];
  final s = hsl[1];
  final l = hsl[2];
  String norm(int offset) {
    final hh = (((h + offset) % 360) + 360) % 360;
    return '#${_rgbToHex(_hslToRgb(<double>[hh.toDouble(), s.toDouble(), l.toDouble()]))}';
  }

  return <ColorScheme>[
    for (final def in _schemeDefs)
      ColorScheme(
        key: def.key,
        colors: <SchemeColor>[
          for (final offset in def.offsets)
            SchemeColor(
              hex: norm(offset),
              offset: offset,
              isMain: offset == 0,
              isComplement: offset == 180 || offset == -180,
            ),
        ],
      ),
  ];
}
