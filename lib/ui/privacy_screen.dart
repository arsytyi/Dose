import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'expressive.dart';
import 'theme.dart';

/// Public page with the same policy, also given in Play Console.
const privacyPolicyUrl = 'https://arsytyi.github.io/dose-privacy/';
const supportEmail = 'arsytyisupport@gmail.com';

/// Languages the policy is published in. Others get the English text, word
/// for word as published, rather than an unofficial translation.
const _publishedLanguages = {'en', 'uk'};

String privacyLanguage(String localeName) {
  final lang = localeName.split(RegExp('[-_]')).first;
  return _publishedLanguages.contains(lang) ? lang : 'en';
}

String privacyAsset(String localeName) =>
    'assets/privacy/${privacyLanguage(localeName)}.txt';

enum PolicyBlockKind { meta, heading, paragraph, bullet }

typedef PolicyBlock = ({PolicyBlockKind kind, String text});

/// Reads the policy text: `> ` meta line, `## ` heading, `- ` list item,
/// any other non-empty line is a paragraph.
List<PolicyBlock> parsePolicy(String source) => [
  for (final raw in source.split('\n'))
    if (raw.trim() case final line when line.isNotEmpty)
      if (line.startsWith('> '))
        (kind: PolicyBlockKind.meta, text: line.substring(2))
      else if (line.startsWith('## '))
        (kind: PolicyBlockKind.heading, text: line.substring(3))
      else if (line.startsWith('- '))
        (kind: PolicyBlockKind.bullet, text: line.substring(2))
      else
        (kind: PolicyBlockKind.paragraph, text: line),
];

/// The privacy policy, readable offline. Dose has no way to open web
/// pages, so the address and the e-mail can be copied instead.
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  Future<String>? _text;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _text ??= rootBundle.loadString(
      privacyAsset(AppLocalizations.of(context).localeName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.privacyPolicy)),
      body: FutureBuilder<String>(
        future: _text,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final translated =
              privacyLanguage(l.localeName) != l.localeName.split('_').first;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              // Long text stays readable on tablets and in landscape.
              constraints: const BoxConstraints(maxWidth: 640),
              child: SelectionArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Spacing.lg,
                    Spacing.sm,
                    Spacing.lg,
                    Spacing.xxl,
                  ),
                  children: [
                    if (translated) ...[
                      _Note(l.privacyLanguageNote),
                      const SizedBox(height: Spacing.lg),
                    ],
                    for (final b in parsePolicy(snap.data!)) _Block(b),
                    const SizedBox(height: Spacing.xl),
                    TileGroup(
                      padding: EdgeInsets.zero,
                      children: [
                        _CopyTile(
                          icon: Icons.public,
                          label: l.privacyWebPage,
                          value: privacyPolicyUrl,
                        ),
                        _CopyTile(
                          icon: Icons.mail_outline,
                          label: l.privacyContact,
                          value: supportEmail,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block(this.block);

  final PolicyBlock block;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge?.copyWith(height: 1.5);
    return switch (block.kind) {
      PolicyBlockKind.meta => Padding(
        padding: const EdgeInsets.only(bottom: Spacing.lg),
        child: Text(
          block.text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ),
      PolicyBlockKind.heading => Padding(
        padding: const EdgeInsets.only(top: Spacing.lg, bottom: Spacing.sm),
        child: Semantics(
          header: true,
          child: Text(
            block.text,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      PolicyBlockKind.paragraph => Padding(
        padding: const EdgeInsets.only(bottom: Spacing.md),
        child: Text(block.text, style: body),
      ),
      PolicyBlockKind.bullet => Padding(
        padding: const EdgeInsets.only(left: Spacing.xs, bottom: Spacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Text('•  ', style: body)),
            Expanded(child: Text(block.text, style: body)),
          ],
        ),
      ),
    };
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(Radii.large),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.translate, color: scheme.onSecondaryContainer),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyTile extends StatelessWidget {
  const _CopyTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).copied)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: TonalIcon(icon),
      title: Text(label),
      subtitle: Text(value),
      trailing: IconButton(
        tooltip: l.copy,
        icon: const Icon(Icons.copy),
        onPressed: () => _copy(context),
      ),
      onTap: () => _copy(context),
    );
  }
}
