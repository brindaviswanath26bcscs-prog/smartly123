import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
}

void main() {
  testWidgets('Smartly home screen renders overview, sentence box, rewrite actions, and navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp());

    expect(find.text('Smartly'), findsOneWidget);
    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to light mode'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
    expect(find.text('Estimate your rainwater potential'), findsOneWidget);
    expect(find.text('Quick Note'), findsOneWidget);
    expect(find.text('English (US)'), findsOneWidget);
    expect(find.text('Rewrite History'), findsOneWidget);
    expect(find.text('No rewrites yet. Try any rewrite option above to save it here.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Simple English'), findsOneWidget);
    expect(find.text('Formal'), findsOneWidget);
    expect(find.text('Professional'), findsOneWidget);
    expect(find.text('Casual'), findsOneWidget);
    expect(find.text('Creative'), findsOneWidget);
    expect(find.text('Friendly'), findsOneWidget);
    expect(find.text('Concise'), findsOneWidget);
    expect(find.text('Detailed'), findsOneWidget);
    expect(find.text('Fix Grammar'), findsOneWidget);
    expect(find.text('Fix Spelling'), findsOneWidget);
    expect(find.text('Enhance Vocab'), findsOneWidget);
    expect(find.text('Summarize'), findsOneWidget);
    expect(find.text('Expand'), findsOneWidget);
    expect(find.text('Synonyms'), findsOneWidget);
    expect(find.text('Natural'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('AI Rephrase'), findsOneWidget);
    expect(find.text('Regenerate'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Smart Insights'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'need to check roof gutters');
    await tester.pump();
    expect(find.text('need to check roof gutters'), findsOneWidget);

    await _tapVisible(tester, find.text('AI Rephrase'));
    await tester.pump();
    expect(find.text('Rephrasing...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Should review roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Simple English'));
    await tester.pump();
    expect(find.text('Simplifying...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Need to check roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Formal'));
    await tester.pump();
    expect(find.text('Refining...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Must inspect roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Professional'));
    await tester.pump();
    expect(find.text('Polishing...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Should review roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Casual'));
    await tester.pump();
    expect(find.text('Relaxing...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Should check out roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Creative'));
    await tester.pump();
    expect(find.text('Crafting...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Should explore roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Friendly'));
    await tester.pump();
    expect(find.text('Warming up...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Let us take a look at roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Concise'));
    await tester.pump();
    expect(find.text('Shortening...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Check roof gutters.'), findsWidgets);

    await _tapVisible(tester, find.text('Detailed'));
    await tester.pump();
    expect(find.text('Expanding...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Thoroughly inspect and verify roof gutters.'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'i cant seperate alot of rainwater');
    await tester.pump();
    await _tapVisible(tester, find.text('Fix Grammar'));
    await tester.pump();
    expect(find.text('Checking...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text("I can't separate a lot of rainwater."), findsWidgets);

    await tester.enterText(find.byType(TextField), 'check teh guters tommorow becuase of rain');
    await tester.pump();
    await _tapVisible(tester, find.text('Fix Spelling'));
    await tester.pump();
    expect(find.text('Fixing...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Check the gutters tomorrow because of rain.'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'collect and save good rainwater');
    await tester.pump();
    await _tapVisible(tester, find.text('Enhance Vocab'));
    await tester.pump();
    expect(find.text('Enriching...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Harvest and conserve exceptional rainwater.'), findsWidgets);

    await tester.enterText(
      find.byType(TextField),
      'Please note that we should clean the roof gutters before rain. Also check the storage tank.',
    );
    await tester.pump();
    await _tapVisible(tester, find.text('Summarize'));
    await tester.pump();
    expect(find.text('Summarizing...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Summary: We should clean the roof gutters before rain.'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'Clean roof gutters');
    await tester.pump();
    await _tapVisible(tester, find.text('Expand'));
    await tester.pump();
    expect(find.text('Elaborating...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Clean roof gutters to ensure clarity and consistent progress.'), findsWidgets);

    await _tapVisible(tester, find.text('Copy'));
    await tester.pump();
    expect(find.text('Copied to clipboard'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'clean roof tank');
    await tester.pump();
    await _tapVisible(tester, find.text('Synonyms'));
    await tester.pump();
    expect(find.text('Swapping...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Wash rooftop reservoir.'), findsWidgets);

    await tester.enterText(
      find.byType(TextField),
      'It is necessary to utilize rainwater prior to summer.',
    );
    await tester.pump();
    await _tapVisible(tester, find.text('Natural'));
    await tester.pump();
    expect(find.text('Smoothing...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('We need to use rainwater before summer.'), findsWidgets);
    expect(find.text('From: It is necessary to utilize rainwater prior to summer.'), findsOneWidget);
    expect(find.text('Clear all'), findsOneWidget);

    await _tapVisible(tester, find.text('English (US)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English (UK)').last);
    await tester.pumpAndSettle();
    expect(find.text('English (UK)'), findsOneWidget);

    await _tapVisible(tester, find.text('Regenerate'));
    await tester.pump();
    expect(find.text('Generating...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('We need to use rainwater before summer.'), findsWidgets);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calculate'), findsWidgets);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Guide'), findsWidgets);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Writing & Language'), findsOneWidget);
    expect(find.text('Save rewrite history'), findsOneWidget);
    expect(find.text('Offline & Private'), findsOneWidget);
  });
}
