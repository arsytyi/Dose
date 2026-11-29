import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import 'store.dart';

/// Preference keys and defaults shared by the UI and the background isolate.
abstract final class Prefs {
  static const locale = 'locale';
  static const snoozeMinutes = 'snoozeMinutes';
  static const repeatReminders = 'repeatReminders';
  static const themeMode = 'themeMode';
  static const autoUpdateCheck = 'autoUpdateCheck';
  static const lastUpdateCheck = 'lastUpdateCheck';

  /// Set once Google Play confirms the Dose Pro purchase.
  static const proUnlocked = 'proUnlocked';

  /// When the free Pro trial started (milliseconds since epoch).
  static const proTrialStart = 'proTrialStart';

  /// Whether the first-days note about the trial was closed on Today.
  static const trialWelcomeClosed = 'trialWelcomeClosed';

  /// Whether the "trial has ended" notice was shown.
  static const proTrialEndShown = 'proTrialEndShown';

  /// Every new install of the Play build gets full Pro for this long.
  static const trialDays = 14;

  /// Whether the first-run request for exact reminders was shown.
  static const exactAlarmAsked = 'exactAlarmAsked';

  /// Format of the reminders stored by the notification plugin.
  static const reminderStoreVersion = 'reminderStoreVersion';

  /// JSON map of notification id to signature, from the last reminder sync.
  static const scheduledReminders = 'scheduledReminders';

  /// Notification sound: null for the phone default, `raw:<name>` for a
  /// sound bundled with the app, or a content URI picked on the phone.
  static const sound = 'sound';
  static const soundTitle = 'soundTitle';

  /// Sounds in android/app/src/main/res/raw.
  static const builtInSounds = [
    'bady_chime',
    'bady_bell',
    'bady_soft',
    'bady_pulse',
  ];

  static const snoozeChoices = [5, 10, 15, 30];
  static const defaultSnooze = 10;
  static const followUpMinutes = [15, 30];

  static int snooze(SharedPreferences p) =>
      p.getInt(snoozeMinutes) ?? defaultSnooze;

  static bool repeat(SharedPreferences p) => p.getBool(repeatReminders) ?? true;

  /// Pro features are open in builds that don't sell Pro, and in the Play
  /// build during the free trial and after the purchase.
  static bool pro(SharedPreferences p, {DateTime? now}) =>
      !Store.sellsPro || purchased(p) || inTrial(p, now: now);

  static bool purchased(SharedPreferences p) => p.getBool(proUnlocked) ?? false;

  /// Starts the free trial on the first launch of the Play build. Medication
  /// count is never limited: the trial is how people try Pro.
  static Future<void> startTrialOnce(SharedPreferences p, DateTime now) async {
    if (!Store.sellsPro || p.getInt(proTrialStart) != null) return;
    await p.setInt(proTrialStart, now.millisecondsSinceEpoch);
  }

  /// When the trial ends, or null if it never started.
  static DateTime? trialEnd(SharedPreferences p) {
    final start = p.getInt(proTrialStart);
    if (start == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(start)
        .add(const Duration(days: trialDays));
  }

  static bool inTrial(SharedPreferences p, {DateTime? now}) {
    final start = p.getInt(proTrialStart);
    if (start == null) return false;
    final t = now ?? DateTime.now();
    // A clock set back before the start doesn't stretch the trial.
    if (t.millisecondsSinceEpoch < start) return false;
    return t.isBefore(trialEnd(p)!);
  }

  /// Until when Pro stays open: null when it doesn't end (bought, or a
  /// build that doesn't sell Pro), the trial's end during the trial.
  static DateTime? proUntil(SharedPreferences p, {DateTime? now}) {
    if (!Store.sellsPro || purchased(p)) return null;
    return inTrial(p, now: now) ? trialEnd(p) : null;
  }

  /// Whole days left in the trial, counting a started day as one.
  static int trialDaysLeft(SharedPreferences p, {DateTime? now}) {
    final end = trialEnd(p);
    if (end == null || !inTrial(p, now: now)) return 0;
    final left = end.difference(now ?? DateTime.now());
    return (left.inMinutes / Duration.minutesPerDay).ceil();
  }

  /// The trial ran out without a purchase.
  static bool trialEnded(SharedPreferences p, {DateTime? now}) =>
      Store.sellsPro &&
      !purchased(p) &&
      p.getInt(proTrialStart) != null &&
      !inTrial(p, now: now);

  /// A chosen sound is a Pro feature; without Pro the phone default plays.
  static String? soundKey(SharedPreferences p) =>
      pro(p) ? p.getString(sound) : null;

  static Locale? chosenLocale(SharedPreferences p) {
    final code = p.getString(locale);
    return code == null ? null : Locale(code);
  }
}

/// The language actually in use (setting, else system, else English).
Locale effectiveLocale(Locale? chosen) {
  if (chosen != null) return chosen;
  for (final l in PlatformDispatcher.instance.locales) {
    if (AppLocalizations.supportedLocales.any(
      (s) => s.languageCode == l.languageCode,
    )) {
      return Locale(l.languageCode);
    }
  }
  return const Locale('en');
}

AppLocalizations localizationsFor(SharedPreferences p) =>
    lookupAppLocalizations(effectiveLocale(Prefs.chosenLocale(p)));
