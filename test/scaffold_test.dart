import 'package:develop_assistant/ui/tools/scaffold/scaffold.dart';
import 'package:flutter_test/flutter_test.dart';

/// 脚手架工程量计算的单元测试：面积、增加层数与材料用量。
void main() {
  group('脚手架面积', () {
    test('外脚手架 = 外墙外边线长度 × 檐高', () {
      expect(exteriorScaffoldArea(length: 120, height: 18), 2160);
    });

    test('里脚手架 = 内墙净长 × 墙高', () {
      expect(interiorScaffoldArea(length: 80, height: 3), 240);
    });

    test('负数、NaN、无穷按 0 处理，结果不会是负值', () {
      expect(exteriorScaffoldArea(length: -120, height: 18), 0);
      expect(interiorScaffoldArea(length: 80, height: double.nan), 0);
      expect(exteriorScaffoldArea(length: double.infinity, height: 18), 0);
    });

    test('密目安全网按同一封闭面计（长度 × 高度）', () {
      expect(safetyNetArea(length: 120, height: 18), 2160);
    });
  });

  group('满堂脚手架增加层', () {
    test('层高不超过 5.2 m 只计基本层', () {
      expect(fullHallExtraLayers(4.5), 0);
      expect(fullHallExtraLayers(kFullHallBaseHeight), 0);
    });

    test('超过部分不足 0.6 m 不计，达到 0.6 m 计一层', () {
      expect(fullHallExtraLayers(5.5), 0); // 超 0.3 m
      expect(fullHallExtraLayers(5.8), 1); // 超 0.6 m
      expect(fullHallExtraLayers(6.4), 1); // 超 1.2 m
      expect(fullHallExtraLayers(6.5), 1); // 超 1.3 m，尾数 0.1 m
      expect(fullHallExtraLayers(7.0), 2); // 超 1.8 m，尾数 0.6 m
    });

    test('面积 = 室内净面积 ×（1 + 增加层数）', () {
      expect(fullHallArea(netArea: 200, storeyHeight: 4.8), 200);
      expect(fullHallArea(netArea: 200, storeyHeight: 6.4), 400);
      expect(fullHallArea(netArea: 200, storeyHeight: 7.0), 600);
    });
  });

  group('材料用量', () {
    test('钢管用量 = 面积 × 单方用量', () {
      expect(scaffoldPipeWeight(area: 2160, perArea: 12), 25920);
    });

    test('扣件数量向上取整且不受浮点误差影响', () {
      expect(scaffoldClampCount(area: 100, perArea: 1.6), 160);
      expect(scaffoldClampCount(area: 2160, perArea: 1.6), 3456);
      expect(scaffoldClampCount(area: 10.1, perArea: 1.6), 17);
    });

    test('面积为 0 时用量为 0', () {
      expect(scaffoldPipeWeight(area: 0, perArea: 12), 0);
      expect(scaffoldClampCount(area: 0, perArea: 1.6), 0);
    });
  });
}
