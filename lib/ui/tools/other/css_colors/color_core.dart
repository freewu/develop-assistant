// 配色纯逻辑层：HEX 规范化、互补色、WCAG 对比度与多格式颜色字符串转换。

import 'dart:math' as math;

enum ColorType {
  hex1,
  hex,
  rgb,
  rgba,
  hsl,
  hsla,
  cmyk,
  hsv,
  lab,
  lch,
  xyz,
  text,
}

const kColorTypes = <ColorType>[
  ColorType.hex1,
  ColorType.hex,
  ColorType.rgb,
  ColorType.rgba,
  ColorType.hsl,
  ColorType.hsla,
  ColorType.cmyk,
  ColorType.hsv,
  ColorType.lab,
  ColorType.lch,
  ColorType.xyz,
  ColorType.text,
];

String colorTypeLabel(ColorType type) => switch (type) {
  ColorType.hex1 => '#HEX',
  ColorType.hex => 'HEX',
  ColorType.rgb => 'RGB',
  ColorType.rgba => 'RGBA',
  ColorType.hsl => 'HSL',
  ColorType.hsla => 'HSLA',
  ColorType.cmyk => 'CMYK',
  ColorType.hsv => 'HSV',
  ColorType.lab => 'LAB',
  ColorType.lch => 'LCH',
  ColorType.xyz => 'XYZ',
  ColorType.text => 'TEXT',
};

bool isOpacityType(ColorType type) =>
    type == ColorType.rgba || type == ColorType.hsla;

/// 规范化 hex：去掉 # / 首尾空格，三位简写展开为六位（#ABC => #AABBCC）。
String normalizeHex(String color) {
  var value = color.replaceAll('#', '').trim();
  if (RegExp(r'^[0-9a-fA-F]{3}$').hasMatch(value)) {
    value = value.split('').map((c) => '$c$c').join();
  }
  return value;
}

class Rgb {
  const Rgb(this.r, this.g, this.b);
  final int r;
  final int g;
  final int b;
}

Rgb hexToRgb(String color) {
  final h = normalizeHex(color);
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(h)) {
    throw FormatException('Invalid hex color: $color');
  }
  return Rgb(
    int.parse(h.substring(0, 2), radix: 16),
    int.parse(h.substring(2, 4), radix: 16),
    int.parse(h.substring(4, 6), radix: 16),
  );
}

String rgbToHex(int r, int g, int b) {
  String part(int v) => v.clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${part(r)}${part(g)}${part(b)}';
}

/// 传入 hex 的互补色（#FF0000 => #00FFFF）。
String calcComplementaryColor(String color) {
  final c = hexToRgb(color);
  return rgbToHex(255 - c.r, 255 - c.g, 255 - c.b);
}

double relativeLuminance(Rgb c) {
  double channel(int v) {
    final x = v / 255;
    return x <= 0.03928
        ? x / 12.92
        : math.pow((x + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// 两个颜色的 WCAG 2.x 对比度，取值 1 ~ 21。
double contrastRatio(Rgb a, Rgb b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final high = la > lb ? la : lb;
  final low = la > lb ? lb : la;
  return (high + 0.05) / (low + 0.05);
}

const kReadableContrast = 3.0;

/// 颜色块上的文字颜色：优先使用反色，反色对比度不足时回退黑/白。
String calcReadableTextColor(String color) {
  final bg = hexToRgb(color);
  final complementary = calcComplementaryColor(color);
  if (contrastRatio(bg, hexToRgb(complementary)) >= kReadableContrast) {
    return complementary;
  }
  final black = contrastRatio(bg, const Rgb(0, 0, 0));
  final white = contrastRatio(bg, const Rgb(255, 255, 255));
  return black >= white ? '#000000' : '#FFFFFF';
}

List<int> _rgbToHsl(Rgb c) {
  final r = c.r / 255;
  final g = c.g / 255;
  final b = c.b / 255;
  final max = math.max(r, math.max(g, b));
  final min = math.min(r, math.min(g, b));
  var h = 0.0;
  var s = 0.0;
  final l = (max + min) / 2;
  if (max != min) {
    final d = max - min;
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
    if (max == r) {
      h = (g - b) / d + (g < b ? 6 : 0);
    } else if (max == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    h *= 60;
  }
  return [h.round() % 360, (s * 100).round(), (l * 100).round()];
}

List<int> _rgbToHsv(Rgb c) {
  final r = c.r / 255;
  final g = c.g / 255;
  final b = c.b / 255;
  final max = math.max(r, math.max(g, b));
  final min = math.min(r, math.min(g, b));
  final d = max - min;
  var h = 0.0;
  if (max != min) {
    if (max == r) {
      h = (g - b) / d + (g < b ? 6 : 0);
    } else if (max == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    h *= 60;
  }
  final s = max == 0 ? 0.0 : d / max * 100;
  return [h.round() % 360, s.round(), (max * 100).round()];
}

List<int> _rgbToCmyk(Rgb c) {
  final r = c.r / 255;
  final g = c.g / 255;
  final b = c.b / 255;
  final k = 1 - math.max(r, math.max(g, b));
  if (k == 1) return const [0, 0, 0, 100];
  double calc(double v) => (1 - v - k) / (1 - k) * 100;
  return [calc(r).round(), calc(g).round(), calc(b).round(), (k * 100).round()];
}

List<double> _rgbToXyzRaw(Rgb c) {
  double linear(int v) {
    final x = v / 255;
    return x <= 0.04045
        ? x / 12.92
        : math.pow((x + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = linear(c.r);
  final g = linear(c.g);
  final b = linear(c.b);
  final x = (r * 0.4124564 + g * 0.3575761 + b * 0.1804375) * 100;
  final y = (r * 0.2126729 + g * 0.7151522 + b * 0.0721750) * 100;
  final z = (r * 0.0193339 + g * 0.1191920 + b * 0.9503041) * 100;
  return [x, y, z];
}

List<int> _rgbToXyz(Rgb c) =>
    _rgbToXyzRaw(c).map((v) => v.round()).toList(growable: false);

List<double> _rgbToLabRaw(Rgb c) {
  final xyz = _rgbToXyzRaw(c);
  double f(double t) {
    const delta = 6 / 29;
    if (t > delta * delta * delta) return math.pow(t, 1 / 3).toDouble();
    return t / (3 * delta * delta) + 4 / 29;
  }

  final fx = f(xyz[0] / 95.047);
  final fy = f(xyz[1] / 100.0);
  final fz = f(xyz[2] / 108.883);
  final l = 116 * fy - 16;
  final a = 500 * (fx - fy);
  final b = 200 * (fy - fz);
  return [l, a, b];
}

List<int> _rgbToLab(Rgb c) =>
    _rgbToLabRaw(c).map((v) => v.round()).toList(growable: false);

List<int> _rgbToLch(Rgb c) {
  final lab = _rgbToLabRaw(c);
  final l = lab[0];
  final a = lab[1];
  final b = lab[2];
  final chroma = math.sqrt(a * a + b * b);
  var hue = math.atan2(b, a) * 180 / math.pi;
  if (hue < 0) hue += 360;
  return [l.round(), chroma.round(), hue.round() % 360];
}

String _jsNumber(num n) {
  if (n is int) return '$n';
  if (n == n.roundToDouble()) return '${n.round()}';
  return n.toString();
}

/// 获取要写入剪贴板的颜色字符串。
String formatColorValue(
  String color,
  String label,
  ColorType type, {
  int opacity = 9,
}) {
  switch (type) {
    case ColorType.text:
      return label;
    case ColorType.hex1:
      return color;
    case ColorType.hex:
      return color.replaceAll('#', '');
    case ColorType.rgb:
      final c = hexToRgb(color);
      return 'rgb(${c.r}, ${c.g}, ${c.b})';
    case ColorType.rgba:
      final c = hexToRgb(color);
      return 'rgba(${c.r}, ${c.g}, ${c.b}, ${_jsNumber(opacity / 10)})';
    case ColorType.hsl:
      final v = _rgbToHsl(hexToRgb(color));
      return 'hsl(${v[0]}, ${v[1]}, ${v[2]})';
    case ColorType.hsla:
      final v = _rgbToHsl(hexToRgb(color));
      return 'hsla(${v[0]}, ${v[1]}, ${v[2]}, ${_jsNumber(opacity / 10)})';
    case ColorType.cmyk:
      final v = _rgbToCmyk(hexToRgb(color));
      return 'cmyk(${v[0]}, ${v[1]}, ${v[2]}, ${v[3]})';
    case ColorType.hsv:
      final v = _rgbToHsv(hexToRgb(color));
      return 'hsv(${v[0]}, ${v[1]}, ${v[2]})';
    case ColorType.lab:
      final v = _rgbToLab(hexToRgb(color));
      return 'lab(${v[0]}, ${v[1]}, ${v[2]})';
    case ColorType.lch:
      final v = _rgbToLch(hexToRgb(color));
      return 'lch(${v[0]}, ${v[1]}, ${v[2]})';
    case ColorType.xyz:
      final v = _rgbToXyz(hexToRgb(color));
      return 'xyz(${v[0]}, ${v[1]}, ${v[2]})';
  }
}
