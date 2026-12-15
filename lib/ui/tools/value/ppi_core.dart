import 'dart:math' as math;

/// PPI 值计算：分辨率（宽 × 高像素）+ 屏幕对角线尺寸（英寸）。
///
/// PPI = sqrt(宽² + 高²) / 对角线英寸。
/// PenTile 排列等效 PPI = RGB PPI × √(2/3) ≈ 0.8165。
class PpiParams {
  const PpiParams({
    required this.widthPx,
    required this.heightPx,
    required this.diagInch,
  });

  final double widthPx;
  final double heightPx;
  final double diagInch;
}

class PpiResult {
  const PpiResult({
    required this.ppi,
    required this.pentilePpi,
    required this.rgbSubpixelPpi,
    required this.pentileSubpixelPpi,
    required this.widthInch,
    required this.heightInch,
    required this.totalPx,
    required this.megapixel,
    required this.ratio,
  });

  final double ppi;
  final double pentilePpi;
  final double rgbSubpixelPpi;
  final double pentileSubpixelPpi;
  final double widthInch;
  final double heightInch;
  final double totalPx;
  final double megapixel;
  final String ratio;
}

double _round2(double x) => (x * 100).round() / 100;

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

/// 宽高比：最简整数比；简化后数值过大时退化为 `x.xx : 1`。
String ratioOf(int w, int h) {
  final g = _gcd(w, h);
  final a = w ~/ g;
  final b = h ~/ g;
  if (math.max(a, b) <= 100) return '$a:$b';
  final long = math.max(w, h);
  final short = math.min(w, h);
  return '${(long / short).toStringAsFixed(2)} : 1';
}

PpiResult calcPpi(PpiParams params) {
  final widthPx = params.widthPx;
  final heightPx = params.heightPx;
  final diagInch = params.diagInch;
  if (!widthPx.isFinite || !heightPx.isFinite || !diagInch.isFinite) {
    throw const FormatException('分辨率与尺寸必须为有效数字');
  }
  if (widthPx <= 0 || heightPx <= 0) {
    throw const FormatException('分辨率宽高必须为正整数');
  }
  if (diagInch <= 0) {
    throw const FormatException('屏幕尺寸必须大于 0 英寸');
  }

  final diagPx = math.sqrt(widthPx * widthPx + heightPx * heightPx);
  final ppi = diagPx / diagInch;
  const pentileFactor = 0.816496580927726; // sqrt(2 / 3)

  return PpiResult(
    ppi: _round2(ppi),
    pentilePpi: _round2(ppi * pentileFactor),
    rgbSubpixelPpi: _round2(ppi * 3),
    pentileSubpixelPpi: _round2(ppi * 2),
    widthInch: _round2(widthPx / ppi),
    heightInch: _round2(heightPx / ppi),
    totalPx: widthPx * heightPx,
    megapixel: _round2(widthPx * heightPx / 1e6),
    ratio: ratioOf(widthPx.round(), heightPx.round()),
  );
}

/// 常用屏幕预设。`kind` 用于界面按语言拼「手机 / 平板 / 笔记本 / 显示器」。
class ScreenPreset {
  const ScreenPreset({
    required this.key,
    required this.kind,
    required this.widthPx,
    required this.heightPx,
    required this.diagInch,
  });

  final String key;
  final String kind;
  final int widthPx;
  final int heightPx;
  final double diagInch;
}

const List<ScreenPreset> kScreenPresets = <ScreenPreset>[
  ScreenPreset(
    key: 'phone-1080x1920',
    kind: 'phone',
    widthPx: 1080,
    heightPx: 1920,
    diagInch: 5.5,
  ),
  ScreenPreset(
    key: 'phone-1080x2340',
    kind: 'phone',
    widthPx: 1080,
    heightPx: 2340,
    diagInch: 6.4,
  ),
  ScreenPreset(
    key: 'phone-1440x3120',
    kind: 'phone',
    widthPx: 1440,
    heightPx: 3120,
    diagInch: 6.7,
  ),
  ScreenPreset(
    key: 'phone-1170x2532',
    kind: 'phone',
    widthPx: 1170,
    heightPx: 2532,
    diagInch: 6.1,
  ),
  ScreenPreset(
    key: 'phone-1290x2796',
    kind: 'phone',
    widthPx: 1290,
    heightPx: 2796,
    diagInch: 6.7,
  ),
  ScreenPreset(
    key: 'pad-1640x2360',
    kind: 'pad',
    widthPx: 1640,
    heightPx: 2360,
    diagInch: 11,
  ),
  ScreenPreset(
    key: 'pad-2560x1600',
    kind: 'pad',
    widthPx: 2560,
    heightPx: 1600,
    diagInch: 10.5,
  ),
  ScreenPreset(
    key: 'nb-1920x1200',
    kind: 'laptop',
    widthPx: 1920,
    heightPx: 1200,
    diagInch: 14,
  ),
  ScreenPreset(
    key: 'nb-2560x1600',
    kind: 'laptop',
    widthPx: 2560,
    heightPx: 1600,
    diagInch: 16,
  ),
  ScreenPreset(
    key: 'mon-1920x1080',
    kind: 'monitor',
    widthPx: 1920,
    heightPx: 1080,
    diagInch: 24,
  ),
  ScreenPreset(
    key: 'mon-2560x1440',
    kind: 'monitor',
    widthPx: 2560,
    heightPx: 1440,
    diagInch: 27,
  ),
  ScreenPreset(
    key: 'mon-3840x2160',
    kind: 'monitor',
    widthPx: 3840,
    heightPx: 2160,
    diagInch: 27,
  ),
  ScreenPreset(
    key: 'mon-3440x1440',
    kind: 'ultrawide',
    widthPx: 3440,
    heightPx: 1440,
    diagInch: 34,
  ),
];
