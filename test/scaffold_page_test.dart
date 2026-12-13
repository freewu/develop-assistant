import 'package:develop_assistant/ui/tools/scaffold/scaffold_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 脚手架页的冒烟测试：默认参数下的三个 tab 与结果数值。
void main() {
  testWidgets('脚手架页：默认参数给出面积与材料用量', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ScaffoldPage()));
    await tester.pumpAndSettle();

    // 外脚手架：120 m × 18 m = 2160 ㎡，密目网同面积；钢管 2160 × 12 = 25920 kg，
    // 扣件 2160 × 1.6 = 3456 个。
    expect(find.byKey(const Key('scaffold-exterior')), findsOneWidget);
    expect(find.text('2160 m²'), findsNWidgets(2));
    expect(find.text('25920 kg'), findsOneWidget);
    expect(find.text('3456 个'), findsOneWidget);

    // 切到里脚手架：80 m × 3 m = 240 ㎡，钢管 240 × 6 = 1440 kg。
    await tester.tap(find.text('里脚手架'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scaffold-interior')), findsOneWidget);
    expect(find.text('240 m²'), findsOneWidget);
    expect(find.text('1440 kg'), findsOneWidget);

    // 切到满堂脚手架：净面积 200 ㎡、层高 6 m → 超出 0.8 m 计 1 个增加层，
    // 面积 200 × 2 = 400 ㎡；钢管 400 × 10 = 4000 kg。
    await tester.tap(find.text('满堂脚手架'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scaffold-fullhall')), findsOneWidget);
    expect(find.text('400 m²'), findsOneWidget);
    expect(find.text('4000 kg'), findsOneWidget);
  });
}
