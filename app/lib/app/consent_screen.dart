import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repos/consent_repo.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'theme.dart';

/// First run: short terms + privacy notice, two ticks, Continue (#26).
///
/// PLACEHOLDER TEXT. A Kenyan data protection lawyer must review the
/// wording before any real user. Until then the screen shows a draft banner.
///
/// Saving the rows is all this screen does. StartGate watches the consent
/// table and moves on by itself, so there is no Navigator.push here.
class ConsentStep extends ConsumerStatefulWidget {
  const ConsentStep({super.key});

  @override
  ConsumerState<ConsentStep> createState() => _ConsentStepState();
}

class _ConsentStepState extends ConsumerState<ConsentStep> {
  bool _terms = false;
  bool _privacy = false;
  bool _saving = false;

  bool get _canContinue => _terms && _privacy && !_saving;

  Future<void> _accept() async {
    setState(() => _saving = true);
    try {
      // Before farm setup both are null and the rows are saved pending.
      final actor = ref.read(actorProvider);
      final farm = ref.read(farmProvider).value;
      await ConsentRepo(
        ref.read(databaseProvider),
        deviceId: ref.read(deviceIdProvider),
      ).acceptAll(by: actor, farmId: farm?.id);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).consentSaveError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                children: [
                  Text(l.consentTitle, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
                  const SizedBox(height: 12),
                  _DraftBanner(text: l.consentDraftBanner),
                  const SizedBox(height: 16),
                  Text(l.consentIntro, style: text.bodyLarge),
                  const SizedBox(height: 16),
                  _Section(
                    icon: Icons.handshake_outlined,
                    heading: l.consentTermsHeading,
                    subheading: l.consentTermsDuties,
                    points: [l.consentDutyPhone, l.consentDutyHonest, l.consentDutyVet],
                  ),
                  const SizedBox(height: 12),
                  _Section(
                    icon: Icons.lock_outline,
                    heading: l.consentPrivacyHeading,
                    points: [l.consentPrivacyKept, l.consentPrivacyWhere, l.consentPrivacyWho, l.consentPrivacyRights],
                  ),
                  const SizedBox(height: 8),
                  Text(l.consentVersion(currentConsentVersion), style: text.bodySmall),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Tick(
                    key: const Key('consentTerms'),
                    label: l.consentAgreeTerms,
                    value: _terms,
                    onChanged: _saving ? null : (v) => setState(() => _terms = v),
                  ),
                  _Tick(
                    key: const Key('consentPrivacy'),
                    label: l.consentAgreePrivacy,
                    value: _privacy,
                    onChanged: _saving ? null : (v) => setState(() => _privacy = v),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const Key('consentContinue'),
                    onPressed: _canContinue ? _accept : null,
                    icon: const Icon(Icons.check),
                    label: Text(l.consentContinue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Maize-and-rust warning so nobody mistakes the draft for final wording.
class _DraftBanner extends StatelessWidget {
  const _DraftBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: FarmColors.maize.withValues(alpha: 0.25),
        border: Border.all(color: FarmColors.alertDark),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: FarmColors.alertDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: FarmColors.alertDark)),
          ),
        ],
      ),
    );
  }
}

/// A white card with a heading and short bullet points.
class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.heading, required this.points, this.subheading});

  final IconData icon;
  final String heading;
  final String? subheading;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: FarmColors.leaf),
                const SizedBox(width: 8),
                Text(heading, style: text.titleLarge?.copyWith(color: FarmColors.leaf)),
              ],
            ),
            if (subheading != null) ...[const SizedBox(height: 8), Text(subheading!, style: text.titleSmall)],
            for (final p in points)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 9, right: 10),
                      child: Icon(Icons.circle, size: 7, color: FarmColors.leaf),
                    ),
                    Expanded(child: Text(p, style: text.bodyLarge)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A big tick box row. The whole row is the tap target, at least
/// [kTapHeight] tall, for wet or gloved hands.
class _Tick extends StatelessWidget {
  const _Tick({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kTapHeight),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
        title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: FarmColors.leaf,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
