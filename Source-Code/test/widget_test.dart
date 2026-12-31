import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Smartly home screen renders overview, sentence box, and navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    expect(find.text('Smartly'), findsOneWidget);
    expect(find.text('Estimate your rainwater potential'), findsOneWidget);
    expect(find.text('Quick Note'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Smart Insights'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Collect rainwater from the east roof.');
    await tester.pump();
    expect(find.text('Collect rainwater from the east roof.'), findsOneWidget);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsWidgets);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Guide'), findsWidgets);
  });
}
