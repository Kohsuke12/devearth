import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:devearth/src/app.dart';

void main() {
  testWidgets('devearth app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DevEarthApp()));

    expect(find.text('devearth'), findsOneWidget);
  });
}
