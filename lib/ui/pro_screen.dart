import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../providers.dart';
import '../services/pro.dart';
import '../services/settings.dart';
import 'expressive.dart';
import 'theme.dart';

/// Runs [action] with Pro, otherwise opens the Pro page instead.
void withPro(BuildContext context, WidgetRef ref, VoidCallback action) {
  if (ref.read(isProProvider)) {
    action();
  } else {
    showPro(context);
  }
}

/// Honest note on "Today": the trial ends soon, or ended without a
/// purchase. Never covers the doses; reminders keep working either way.
class TrialBanner extends ConsumerStatefulWidget {
  const TrialBanner({super.key});

  /// Days before the end when the banner starts showing.
  static const warnDays = 3;

  @override
  ConsumerState<TrialBanner> createState() => _TrialBannerState();
}

class _TrialBannerState extends ConsumerState<TrialBanner> {
  @override
  Widget build(BuildContext context) {
    final pro = ref.watch(proProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final l = AppLocalizations.of(context);
    String? text;
    // The welcome note can be closed; the end-of-trial ones can't.
    var closable = false;
    if (pro.inTrial) {
      final left = Prefs.trialDaysLeft(prefs);
      if (left <= TrialBanner.warnDays) {
        text = l.proBannerEndsSoon(left);
      } else if (!(prefs.getBool(Prefs.trialWelcomeClosed) ?? false)) {
        // Says from day one what happens after the trial.
        text = l.proTrialWelcome;
        closable = true;
      }
    } else if (Prefs.trialEnded(prefs)) {
      text = pro.price == null
          ? l.proBannerEnded
          : l.proBannerCoffee(pro.price!);
    }
    if (text == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.lg, 0),
      child: Material(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(Radii.large),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.large),
          onTap: () => showPro(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.sm,
              Spacing.sm,
              Spacing.sm,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  color: scheme.onSecondaryContainer,
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                if (closable)
                  TextButton(
                    onPressed: () async {
                      await prefs.setBool(Prefs.trialWelcomeClosed, true);
                      if (mounted) setState(() {});
                    },
                    child: Text(l.proTrialWelcomeOk),
                  )
                else
                  TextButton(
                    onPressed: () => showPro(context),
                    child: Text(l.proBannerBuy),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showPro(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ProScreen()));

/// What Dose Pro adds, and the purchase through Google Play.
class ProScreen extends ConsumerStatefulWidget {
  const ProScreen({super.key});

  @override
  ConsumerState<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends ConsumerState<ProScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(proProvider.notifier).connect();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pro = ref.watch(proProvider);
    final busy = pro.status == ProStatus.buying;

    return Scaffold(
      appBar: AppBar(title: Text(l.proTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          Spacing.sm,
          Spacing.lg,
          Spacing.xxl,
        ),
        children: [
          // Soft hero block with the promise.
          Container(
            padding: const EdgeInsets.all(Spacing.xl),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  size: 48,
                  color: scheme.onSecondaryContainer,
                ),
                const SizedBox(height: Spacing.md),
                Text(
                  l.proTitleFull,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: Spacing.sm),
                Text(
                  l.proTagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
          if (pro.inTrial) ...[
            const SizedBox(height: Spacing.md),
            _TrialNote(end: pro.trialEnd!),
          ],
          const SizedBox(height: Spacing.lg),
          TileGroup(
            padding: EdgeInsets.zero,
            children: [
              _Feature(
                icon: Icons.medication_outlined,
                title: l.proFeatureMeds,
                subtitle: l.proFeatureMedsHint,
              ),
              _Feature(
                icon: Icons.bar_chart_outlined,
                title: l.proFeatureStats,
                subtitle: l.proFeatureStatsHint,
              ),
              _Feature(
                icon: Icons.insights_outlined,
                title: l.proFeatureAnalytics,
                subtitle: l.proFeatureAnalyticsHint,
              ),
              _Feature(
                icon: Icons.inventory_2_outlined,
                title: l.proFeatureStock,
                subtitle: l.proFeatureStockHint,
              ),
              _Feature(
                icon: Icons.menu_book_outlined,
                title: l.proFeatureGuide,
                subtitle: l.proFeatureGuideHint,
              ),
              _Feature(
                icon: Icons.music_note_outlined,
                title: l.proFeatureSounds,
                subtitle: l.proFeatureSoundsHint,
              ),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          // What stays free: an outlined note, lighter than a filled card.
          Container(
            padding: const EdgeInsets.all(Spacing.lg),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(Radii.large),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.alarm_on_outlined, color: scheme.primary),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Text(l.proFreeNote, style: theme.textTheme.bodyMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.xl),
          if (pro.purchased)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: scheme.primary),
                const SizedBox(width: Spacing.sm),
                Flexible(
                  child: Text(
                    l.proUnlockedThanks,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            )
          else ...[
            FilledButton(
              onPressed: busy
                  ? null
                  : () => ref.read(proProvider.notifier).buy(),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Text(
                      pro.price == null
                          ? l.proBuyNoPrice
                          : l.proBuy(pro.price!),
                    ),
            ),
            if (pro.status == ProStatus.pending) ...[
              const SizedBox(height: Spacing.md),
              Text(
                l.proPending,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
            if (pro.status == ProStatus.error) ...[
              const SizedBox(height: Spacing.md),
              Text(
                l.proError,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
            const SizedBox(height: Spacing.sm),
            TextButton(
              onPressed: busy
                  ? null
                  : () => ref.read(proProvider.notifier).restore(),
              child: Text(l.proRestore),
            ),
          ],
        ],
      ),
    );
  }
}

/// How long the free trial still runs.
class _TrialNote extends StatelessWidget {
  const _TrialNote({required this.end});

  final DateTime end;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(Radii.large),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.hourglass_top_outlined, color: scheme.onPrimaryContainer),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Text(
              l.proTrialUntil(DateFormat.MMMMd(locale).format(end)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: TonalIcon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
  );
}

/// Stands in for a Pro screen's content without Pro.
class ProLockedBody extends StatelessWidget {
  const ProLockedBody({super.key, required this.feature});

  /// What this screen would show, e.g. "Detailed analytics".
  final String feature;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.workspace_premium_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: Spacing.lg),
            Text(
              feature,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              l.proLocked,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: () => showPro(context),
              child: Text(l.proLearnMore),
            ),
          ],
        ),
      ),
    );
  }
}

/// A settings-style row for a Pro feature without Pro.
class ProLockedTile extends StatelessWidget {
  const ProLockedTile({super.key, required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(l.proLocked),
      trailing: const ProBadge(),
      onTap: () => showPro(context),
    );
  }
}

/// A small calm "Pro" label with a lock, for features that need Pro.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: AppLocalizations.of(context).proTitle,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.sm,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              size: 14,
              color: scheme.onSecondaryContainer,
            ),
            const SizedBox(width: 4),
            Text(
              'Pro',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
