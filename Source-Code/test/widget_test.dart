import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Smartly home screen renders overview and navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    expect(find.text('Smartly'), findsOneWidget);
    expect(find.text('Estimate your rainwater potential'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Smart Insights'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsWidgets);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Guide'), findsWidgets);
  });
}
