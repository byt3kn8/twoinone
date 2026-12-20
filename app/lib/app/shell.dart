import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'my_flock.dart';
import 'rounds/evening_round_screen.dart';
import 'rounds/morning_round_tab.dart';
import 'theme.dart';
import 'worker_home.dart';

/// One bottom bar tab.
typedef _Tab = ({IconData icon, String label, Widget page});

/// The worker's app: Home, Flock, Round, Evening. No money anywhere.
class WorkerShell extends StatelessWidget {
  const WorkerShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _TabShell(
      tabs: [
        (icon: Icons.home_outlined, label: l.navHome, page: const WorkerHome()),
        (icon: Icons.egg_outlined, label: l.navFlock, page: const MyFlockScreen()),
        (icon: Icons.wb_sunny_outlined, label: l.navRound, page: const MorningRoundTab()),
        (icon: Icons.nightlight_outlined, label: l.navEvening, page: const EveningRoundScreen()),
      ],
    );
  }
}

/// The owner's app: Today, Dashboard, Rounds, Money.
/// All four are "coming soon" this sprint.
class OwnerShell extends StatelessWidget {
  const OwnerShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _TabShell(
      tabs: [
        (icon: Icons.today_outlined, label: l.navToday, page: _ComingSoon(title: l.navToday)),
        (icon: Icons.insights_outlined, label: l.navDashboard, page: _ComingSoon(title: l.navDashboard)),
        (icon: Icons.checklist_outlined, label: l.navRounds, page: _ComingSoon(title: l.navRounds)),
        (icon: Icons.payments_outlined, label: l.navMoney, page: _ComingSoon(title: l.navMoney)),
      ],
    );
  }
}

/// Switches the bottom bar to tab [index], from any page inside it.
/// Example: the Home round buttons open the Round tab.
void openTab(BuildContext context, int index) => context.findAncestorStateOfType<_TabShellState>()?.select(index);

/// Bottom bar plus the page for the chosen tab. IndexedStack keeps each
/// tab's state (scroll position, half-filled forms) when you switch away.
class _TabShell extends StatefulWidget {
  const _TabShell({required this.tabs});

  final List<_Tab> tabs;

  @override
  State<_TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<_TabShell> {
  int _index = 0;

  void select(int i) {
    if (i >= 0 && i < widget.tabs.length) setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tabs[_index];
    return Scaffold(
      appBar: AppBar(title: Text(tab.label), actions: [if (kDebugMode) const _DebugMemberSwitch()]),
      body: IndexedStack(index: _index, children: [for (final t in widget.tabs) t.page]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: select,
        destinations: [for (final t in widget.tabs) NavigationDestination(icon: Icon(t.icon), label: t.label)],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: text.headlineSmall?.copyWith(color: FarmColors.leaf)),
            const SizedBox(height: 8),
            Text(l.comingSoon, style: text.bodyLarge),
          ],
        ),
      ),
    );
  }
}

/// DEBUG ONLY: pick which farm member is "signed in", to try the owner and
/// worker apps on one phone. Sign-in replaces this in Sprint 4.
class _DebugMemberSwitch extends ConsumerWidget {
  const _DebugMemberSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final members = ref.watch(membersProvider).value ?? const [];
    return PopupMenuButton<String>(
      key: const Key('debugMemberSwitch'),
      icon: const Icon(Icons.switch_account_outlined),
      tooltip: l.debugSwitchPerson,
      onSelected: (id) => ref.read(debugMemberIdProvider.notifier).pick(id),
      itemBuilder: (context) => [
        for (final m in members)
          PopupMenuItem(value: m.id, child: Text(l.memberWithRole(m.displayName, _roleName(l, m.role)))),
      ],
    );
  }
}

String _roleName(AppLocalizations l, MemberRole role) => switch (role) {
  MemberRole.owner => l.roleOwner,
  MemberRole.supervisor => l.roleSupervisor,
  MemberRole.worker => l.roleWorker,
};
