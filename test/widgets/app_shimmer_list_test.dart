import 'package:farabi_booking_app/utils/color/app_colors.dart';
import 'package:farabi_booking_app/widgets/common/app_state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';

Future<Shimmer> _pump(WidgetTester tester, Brightness brightness) async {
  await tester.pumpWidget(
    Sizer(
      builder: (_, __, ___) => MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: const Scaffold(body: AppShimmerList(itemCount: 2)),
      ),
    ),
  );
  return tester.widget<Shimmer>(find.byType(Shimmer));
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('skeleton loader is silver in ${brightness.name} mode', (
      tester,
    ) async {
      final shimmer = await _pump(tester, brightness);
      final gradient = shimmer.gradient as LinearGradient;

      expect(gradient.colors.first, AppColors.gray200);
      expect(gradient.colors.contains(AppColors.gray100), isTrue);

      final boxes = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.color)
          .whereType<Color>();
      expect(boxes, isNotEmpty);
      expect(boxes.every((c) => c == AppColors.gray200), isTrue);
    });
  }
}
