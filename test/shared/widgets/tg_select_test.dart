import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tlbbtoolkit/app/theme/app_theme.dart';
import 'package:tlbbtoolkit/core/responsive/breakpoints.dart';
import 'package:tlbbtoolkit/shared/widgets/tg_select.dart';

Future<void> pumpSelect(
  WidgetTester tester, {
  required ValueChanged<String> onChanged,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: TgTheme.dark,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.only(top: 300, left: 24),
          child: Align(
            alignment: Alignment.topLeft,
            child: TgSelect(
              label: '门派',
              value: '',
              hint: '全部门派',
              options: [for (var i = 0; i < 20; i++) ('job$i', '门派 $i')],
              onChanged: onChanged,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('选项很多时菜单限制在底部 tabbar 上方，并可滚动选中最后一项', (tester) async {
    String? picked;
    await pumpSelect(tester, onChanged: (v) => picked = v);

    await tester.tap(find.byKey(const ValueKey('tg-select-门派')));
    await tester.pumpAndSettle();

    // 菜单整体（滚动视口）底边不能越过悬浮 tabbar 顶边。
    final menu = tester.getRect(find.byType(SingleChildScrollView).last);
    final tabbarTop = 844 - Breakpoints.tabbarOverlayHeight;
    expect(menu.bottom, lessThanOrEqualTo(tabbarTop));
    expect(menu.top, greaterThanOrEqualTo(300));

    // 滚到底后最后一项完整露出在菜单视口内，点击可回传。
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    final last = tester.getRect(find.text('门派 19'));
    expect(last.bottom, lessThanOrEqualTo(menu.bottom));
    expect(last.top, greaterThanOrEqualTo(menu.top));

    await tester.tap(find.text('门派 19'));
    await tester.pumpAndSettle();
    expect(picked, 'job19');
  });
}
