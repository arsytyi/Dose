import 'package:bady/data/database.dart';
import 'package:bady/providers.dart';
import 'package:bady/services/settings.dart';
import 'package:bady/services/store.dart';
import 'package:bady/ui/guide_widgets.dart';
import 'package:bady/ui/pro_screen.dart';
import 'package:bady/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => Store.debugSellsPro = null);

  group('Prefs.pro', () {
    test('open in builds that do not sell Pro', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      expect(Prefs.pro(prefs), isTrue);
    });

    test('locked in the Play build until bought', () async {
      Store.debugSellsPro = true;
      SharedPreferences.setMockInitialValues({'sound': 'raw:bady_bell'});
      final prefs = await SharedPreferences.getInstance();
      expect(Prefs.pro(prefs), isFalse);
      // Without Pro the phone's default sound plays.
      expect(Prefs.soundKey(prefs), isNull);

      await prefs.setBool(Prefs.proUnlocked, true);
      expect(Prefs.pro(prefs), isTrue);
      expect(Prefs.soundKey(prefs), 'raw:bady_bell');
    });
  });

  group('free trial', () {
    final start = DateTime(2026, 12, 1, 9);

    test('starts once, only in the Play build', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await Prefs.startTrialOnce(prefs, start);
      expect(prefs.getInt(Prefs.proTrialStart), isNull);

      Store.debugSellsPro = true;
      await Prefs.startTrialOnce(prefs, start);
      await Prefs.startTrialOnce(prefs, start.add(const Duration(days: 5)));
      expect(prefs.getInt(Prefs.proTrialStart), start.millisecondsSinceEpoch);
    });

    test('opens Pro for 14 days, then closes it', () async {
      Store.debugSellsPro = true;
      SharedPreferences.setMockInitialValues({'sound': 'raw:bady_bell'});
      final prefs = await SharedPreferences.getInstance();
      await Prefs.startTrialOnce(prefs, start);

      final day3 = start.add(const Duration(days: 2, hours: 3));
      expect(Prefs.pro(prefs, now: day3), isTrue);
      expect(Prefs.inTrial(prefs, now: day3), isTrue);
      expect(Prefs.trialDaysLeft(prefs, now: day3), 12);
      expect(
        Prefs.proUntil(prefs, now: day3),
        start.add(const Duration(days: 14)),
      );
      expect(Prefs.trialEnded(prefs, now: day3), isFalse);

      final lastMinute = start.add(const Duration(days: 14, minutes: -1));
      expect(Prefs.pro(prefs, now: lastMinute), isTrue);
      expect(Prefs.trialDaysLeft(prefs, now: lastMinute), 1);

      final after = start.add(const Duration(days: 14));
      expect(Prefs.pro(prefs, now: after), isFalse);
      expect(Prefs.trialEnded(prefs, now: after), isTrue);
      expect(Prefs.proUntil(prefs, now: after), isNull);
      expect(Prefs.trialDaysLeft(prefs, now: after), 0);
    });

    test('a clock set back before the start does not reopen it', () async {
      Store.debugSellsPro = true;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await Prefs.startTrialOnce(prefs, start);
      expect(
        Prefs.pro(prefs, now: start.subtract(const Duration(days: 1))),
        isFalse,
      );
    });

    test('buying keeps Pro open with no end', () async {
      Store.debugSellsPro = true;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await Prefs.startTrialOnce(prefs, start);
      await prefs.setBool(Prefs.proUnlocked, true);
      final later = start.add(const Duration(days: 40));
      expect(Prefs.pro(prefs, now: later), isTrue);
      expect(Prefs.proUntil(prefs, now: start), isNull);
      expect(Prefs.trialEnded(prefs, now: later), isFalse);
    });
  });

  testWidgets('the guide shows the Pro offer without Pro', (tester) async {
    Store.debugSellsPro = true;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: GuideListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ProLockedBody), findsOneWidget);
    expect(find.text('Available after buying Dose Pro'), findsOneWidget);

    await tester.tap(find.text('About Dose Pro'));
    await tester.pumpAndSettle();
    expect(find.byType(ProScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Restore purchase'), 200);
    expect(find.text('Buy Dose forever'), findsOneWidget);
    expect(find.text('Restore purchase'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await db.close();
  });

  testWidgets('during the trial Pro is open and says until when', (
    tester,
  ) async {
    Store.debugSellsPro = true;
    final start = DateTime.now().subtract(const Duration(days: 2));
    SharedPreferences.setMockInitialValues({
      Prefs.proTrialStart: start.millisecondsSinceEpoch,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: GuideListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The guide is open during the trial.
    expect(find.byType(ProLockedBody), findsNothing);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ProScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final note = find.textContaining('free trial runs until');
    await tester.scrollUntilVisible(note, 200);
    expect(note, findsOneWidget);
    await tester.scrollUntilVisible(find.text('Restore purchase'), 200);
    expect(find.text('Buy Dose forever'), findsOneWidget);
    expect(find.text('Dose Pro is active. Thank you!'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await db.close();
  });
}
