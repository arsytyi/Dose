import 'dart:io';

import 'package:bady/l10n/app_localizations.dart';
import 'package:bady/ui/privacy_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('parsePolicy', () {
    test('reads meta, headings, bullets and paragraphs', () {
      final blocks = parsePolicy('''
> Effective date: today

Intro text.

## 1. Section
- first item
  - indented item
''');
      expect(blocks.map((b) => b.kind), [
        PolicyBlockKind.meta,
        PolicyBlockKind.paragraph,
        PolicyBlockKind.heading,
        PolicyBlockKind.bullet,
        PolicyBlockKind.bullet,
      ]);
      expect(blocks[2].text, '1. Section');
      expect(blocks[4].text, 'indented item');
    });
  });

  test('only published languages get their own text', () {
    expect(privacyAsset('uk'), 'assets/privacy/uk.txt');
    expect(privacyAsset('en'), 'assets/privacy/en.txt');
    expect(privacyAsset('ru'), 'assets/privacy/en.txt');
    expect(privacyAsset('es'), 'assets/privacy/en.txt');
  });

  for (final lang in ['en', 'uk']) {
    test('$lang policy has the same structure and contact', () {
      final blocks = parsePolicy(
        File('assets/privacy/$lang.txt').readAsStringSync(),
      );
      expect(blocks.first.kind, PolicyBlockKind.meta);
      expect(blocks.first.text, contains(supportEmail));
      expect(blocks.where((b) => b.kind == PolicyBlockKind.heading).length, 5);
      // The six permissions the Play build asks for.
      final text = blocks.map((b) => b.text).join('\n');
      for (final perm in [
        'POST_NOTIFICATIONS',
        'SCHEDULE_EXACT_ALARM',
        'RECEIVE_BOOT_COMPLETED',
        'VIBRATE',
        'BILLING',
        'ACCESS_NETWORK_STATE',
      ]) {
        expect(text, contains(perm), reason: perm);
      }
    });
  }

  Future<void> pump(WidgetTester tester, String locale) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PrivacyScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Ukrainian shows its own text without a note', (tester) async {
    await pump(tester, 'uk');
    expect(find.text('Політика конфіденційності'), findsOneWidget);
    expect(find.byIcon(Icons.translate), findsNothing);
  });

  testWidgets('Spanish says the text is English, address can be copied', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await pump(tester, 'es');
    expect(find.byIcon(Icons.translate), findsOneWidget);
    expect(find.text('1. Offline-Only Architecture'), findsOneWidget);

    final urlTile = find.widgetWithText(ListTile, privacyPolicyUrl);
    await tester.scrollUntilVisible(urlTile, 300);
    await tester.ensureVisible(urlTile);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: urlTile, matching: find.byTooltip('Copiar')),
    );
    await tester.pump();
    expect(copied, privacyPolicyUrl);
    expect(find.text('Copiado'), findsOneWidget);
  });
}
