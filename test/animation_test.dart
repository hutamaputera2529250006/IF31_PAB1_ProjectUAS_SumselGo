import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:if31_pab1_projectuas_sumselgo/widgets/pulsing_heart.dart';

Widget hati(bool favorit) {
  return MaterialApp(
    home: Scaffold(body: PulsingHeart(isFavorite: favorit)),
  );
}

double skala(WidgetTester tester) {
  return tester
      .widget<Transform>(
        find.byKey(const ValueKey<String>('pulsing-heart-scale')),
      )
      .transform
      .getMaxScaleOnAxis();
}

void main() {
  testWidgets('hati membesar lalu kembali saat menjadi favorit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(hati(false));
    expect(skala(tester), closeTo(1, 0.001));

    await tester.pumpWidget(hati(true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(skala(tester), greaterThan(1));

    await tester.pumpAndSettle();
    expect(skala(tester), closeTo(1, 0.001));
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('hati tidak beranimasi saat favorit dihapus', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(hati(true));
    await tester.pumpWidget(hati(false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(skala(tester), closeTo(1, 0.001));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
}
