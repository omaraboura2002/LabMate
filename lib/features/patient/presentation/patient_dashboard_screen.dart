import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_localizations.dart';
import '../../auth/application/auth_controller.dart';
import '../../chatbot/presentation/medical_chat_page.dart';
import '../../dashboard/presentation/pages/lab_history_page.dart';
import '../../dashboard/presentation/pages/patient_overview_page.dart';
import '../../dashboard/presentation/pages/profile_settings_page.dart';
import '../../medical_tests/presentation/medical_tests_home_page.dart';
import '../../shared/presentation/responsive/app_breakpoints.dart';

class PatientDashboardScreen extends ConsumerStatefulWidget {
  const PatientDashboardScreen({super.key});

  @override
  ConsumerState<PatientDashboardScreen> createState() =>
      _PatientDashboardScreenState();
}

class _PatientDashboardScreenState
    extends ConsumerState<PatientDashboardScreen> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    debugPrint('PatientDashboardScreen: switching tab $_currentIndex -> $index');
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardVisible = keyboardInset > 0;

    if (user == null) {
      return Directionality(
        textDirection: l10n.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(l10n.patientDashboard)),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final pages = [
      PatientOverviewPage(
        isGuest: user.isGuest,
        onNavigateToTab: _navigateToTab,
      ),
      MedicalTestsHomePage(isGuest: user.isGuest),
      const LabHistoryPage(),
      const MedicalChatPage(),
      const ProfileSettingsPage(),
    ];
    final useSideNavigation = MediaQuery.sizeOf(context).width >= 840;

    return Directionality(
      textDirection: l10n.textDirection,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: Text(l10n.patientDashboard),
          actions: [
            if (user.isGuest)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Chip(label: Text(l10n.guest)),
              ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = AppBreakpoints.deviceTypeFor(
                  constraints.maxWidth,
                ) ==
                ResponsiveDeviceType.desktop;

            final pageContent = IndexedStack(
              index: _currentIndex,
              children: pages,
            );

            final contentColumn = Column(
              children: [
                if (authState.isLoading)
                  const LinearProgressIndicator(minHeight: 2),
                if (user.isGuest)
                  MaterialBanner(
                    content: Text(l10n.guestDisclaimer),
                    leading: const Icon(Icons.info_outline),
                    actions: const [SizedBox.shrink()],
                  ),
                Expanded(child: pageContent),
              ],
            );

            if (!useSideNavigation) {
              return contentColumn;
            }

            return Row(
              children: [
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                    child: NavigationRail(
                      selectedIndex: _currentIndex,
                      extended: isDesktop,
                      onDestinationSelected: _navigateToTab,
                      destinations: [
                        NavigationRailDestination(
                          icon: const Icon(Icons.dashboard_outlined),
                          selectedIcon: const Icon(Icons.dashboard),
                          label: Text(l10n.overview),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.biotech_outlined),
                          selectedIcon: const Icon(Icons.biotech),
                          label: Text(l10n.tests),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.history),
                          label: Text(l10n.history),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.smart_toy_outlined),
                          selectedIcon: const Icon(Icons.smart_toy),
                          label: Text(l10n.coach),
                        ),
                        NavigationRailDestination(
                          icon: const Icon(Icons.person_outline),
                          selectedIcon: const Icon(Icons.person),
                          label: Text(l10n.profile),
                        ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: contentColumn),
              ],
            );
          },
        ),
        bottomNavigationBar: useSideNavigation || keyboardVisible
            ? null
            : NavigationBar(
                selectedIndex: _currentIndex,
                labelBehavior:
                    NavigationDestinationLabelBehavior.onlyShowSelected,
                onDestinationSelected: _navigateToTab,
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.dashboard_outlined),
                    selectedIcon: const Icon(Icons.dashboard),
                    label: l10n.overview,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.biotech_outlined),
                    selectedIcon: const Icon(Icons.biotech),
                    label: l10n.tests,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.history),
                    label: l10n.history,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.smart_toy_outlined),
                    selectedIcon: const Icon(Icons.smart_toy),
                    label: l10n.coach,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: l10n.profile,
                  ),
                ],
              ),
      ),
    );
  }
}
