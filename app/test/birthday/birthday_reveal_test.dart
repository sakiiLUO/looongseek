import 'package:dsh_app/ui/birthday/birthday_reveal_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shell/golden_harness.dart';

/// The letter arrives on its own and must be gettable past exactly once:
/// anything that leaves without marking it seen would show it again forever.
void main() {
  testWidgets('the letter fits a phone and is dated the day it was opened', (tester) async {
    var done = 0;
    usePhoneSurface(tester);
    await tester.pumpWidget(
      goldenApp(
        home: BirthdayRevealPage(openedOn: DateTime(2026, 11, 15), onDone: () async => done++),
        brightness: Brightness.light,
      ),
    );
    expect(find.text('to 冯长志：'), findsOneWidget);
    expect(find.text('2026年11月15日'), findsOneWidget);
    // A letter this long must still fit without an overflow.
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(done, 1);
  });

  testWidgets('the whole letter scrolls, and the skip button also hands over', (tester) async {
    var done = 0;
    usePhoneSurface(tester);
    await tester.pumpWidget(
      goldenApp(
        home: BirthdayRevealPage(openedOn: DateTime(2026, 3, 9), onDone: () async => done++),
        brightness: Brightness.dark,
      ),
    );
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -600));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(TextButton).first);
    await tester.pump();

    expect(done, 1);
  });
}
