/// 脚手架工程量（GB/T 50854-2024）。
///
/// 三类常见项：外脚手架、里脚手架、满堂脚手架。面积一律按 m² 计：
/// 外脚手架 = 外墙外边线长度 × 檐高（不扣门窗洞口），里脚手架 = 内墙净长 ×
/// 墙高（按墙面垂直投影面积），满堂脚手架 = 室内净面积 ×（1 + 增加层数）。
/// 钢管与扣件的单方用量随施工方案、当地定额变化，由界面传参。
/// 本文件不依赖 Flutter，便于单测。
library;

/// 页面上的 tab 数量（外脚手架 / 里脚手架 / 满堂脚手架）。
const int kScaffoldTabCount = 3;

/// 满堂脚手架基本层的层高上限（m）：不超过它只计基本层。
const double kFullHallBaseHeight = 5.2;

/// 满堂脚手架每超过 1.2 m 计一个增加层（m）。
const double kFullHallStepHeight = 1.2;

/// 不足这个高度（m）的尾数不计增加层，达到就按一层计。
const double kFullHallStepHalf = 0.6;

/// 钢管单方用量的参考默认值（kg/㎡），按双排落地式外脚手架取中值。
const double kDefaultScaffoldPipe = 12;

/// 扣件单方用量的参考默认值（个/㎡）。
const double kDefaultScaffoldClamp = 1.6;

/// 容差：输入是十进制小数，避免 1.2 / 1.2 = 0.999… 这类误差影响取整。
const double _eps = 1e-9;

/// 非正、NaN、无穷一律当 0，保证结果不会是负数或 NaN。
double _positive(double value) => value.isFinite && value > 0 ? value : 0;

/// 外脚手架面积（㎡）：S = 外墙外边线长度 × 檐高，不扣除门窗洞口。
double exteriorScaffoldArea({required double length, required double height}) =>
    _positive(length) * _positive(height);

/// 里脚手架面积（㎡）：S = 内墙净长 × 墙高（墙面垂直投影面积）。
double interiorScaffoldArea({required double length, required double height}) =>
    _positive(length) * _positive(height);

/// 满堂脚手架的「增加层」层数。
///
/// 层高不超过 [kFullHallBaseHeight]（5.2 m）时为 0；超过后每 1.2 m 计一个
/// 增加层，不足 0.6 m 的尾数不计，达到 0.6 m 按一层计。
int fullHallExtraLayers(double storeyHeight) {
  final over = _positive(storeyHeight) - kFullHallBaseHeight;
  if (over <= 0) return 0;
  final whole = (over / kFullHallStepHeight + _eps).floor();
  final rest = over - whole * kFullHallStepHeight;
  return rest >= kFullHallStepHalf - _eps ? whole + 1 : whole;
}

/// 满堂脚手架面积（㎡）：S = 室内净面积 ×（1 + 增加层数）。
double fullHallArea({required double netArea, required double storeyHeight}) =>
    _positive(netArea) * (1 + fullHallExtraLayers(storeyHeight));

/// 密目安全网面积（㎡）：按封闭面的垂直投影面积计（长度 × 高度）。
double safetyNetArea({required double length, required double height}) =>
    _positive(length) * _positive(height);

/// 钢管用量（kg）：G = 面积 × 单方用量。
double scaffoldPipeWeight({required double area, required double perArea}) =>
    _positive(area) * _positive(perArea);

/// 扣件数量（个）：N = 面积 × 单方用量，向上取整。
int scaffoldClampCount({required double area, required double perArea}) {
  final value = _positive(area) * _positive(perArea);
  if (value <= 0) return 0;
  return (value - _eps).ceil();
}
