import 'package:material_ui/material_ui.dart';
import 'package:shishora/ui/core/theme/shishora_theme.dart';
import 'package:shishora/ui/features/details/views/child_details_screen.dart';
import 'package:shishora/ui/features/home/views/home_screen.dart';
import 'package:shishora/ui/features/profile/views/profile_reports_screen.dart';
import 'package:shishora/ui/features/report/views/report_child_screen.dart';
import 'package:shishora/ui/view_models/shishora_controller.dart';

/// Responsive 4-screen shell connecting Home, Report, Child Details, and
/// Profile & Reports via bottom navigation (compact) or navigation rail (wide).
class ShishoraShell extends StatelessWidget {
  const ShishoraShell({super.key, required this.controller});

  final ShishoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final screens = [
          HomeScreen(controller: controller),
          ReportChildScreen(controller: controller),
          ChildDetailsScreen(controller: controller),
          ProfileReportsScreen(controller: controller),
        ];

        final unread = controller.unreadNotificationCount;

        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 900;
            if (useRail) {
              return Scaffold(
                body: Row(
                  children: [
                    NavigationRail(
                      backgroundColor: ShishoraColors.navySurface,
                      selectedIndex: controller.currentTab,
                      onDestinationSelected: controller.setTab,
                      labelType: NavigationRailLabelType.all,
                      indicatorColor: ShishoraColors.orangeSoft,
                      selectedIconTheme: const IconThemeData(
                        color: ShishoraColors.orangeBright,
                      ),
                      unselectedIconTheme: const IconThemeData(
                        color: ShishoraColors.textMuted,
                      ),
                      selectedLabelTextStyle: const TextStyle(
                        color: ShishoraColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      unselectedLabelTextStyle: const TextStyle(
                        color: ShishoraColors.textMuted,
                        fontSize: 11.5,
                      ),
                      destinations: [
                        const NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: Text('Home'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.add_circle_outline_rounded),
                          selectedIcon: Icon(Icons.add_circle_rounded),
                          label: Text('Report'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.badge_outlined),
                          selectedIcon: Icon(Icons.badge_rounded),
                          label: Text('Details'),
                        ),
                        NavigationRailDestination(
                          icon: Badge(
                            isLabelVisible: unread > 0,
                            label: Text('$unread'),
                            backgroundColor: ShishoraColors.orange,
                            child: const Icon(Icons.person_outline_rounded),
                          ),
                          selectedIcon: Badge(
                            isLabelVisible: unread > 0,
                            label: Text('$unread'),
                            backgroundColor: ShishoraColors.orange,
                            child: const Icon(Icons.person_rounded),
                          ),
                          label: const Text('Profile'),
                        ),
                      ],
                    ),
                    const VerticalDivider(
                      width: 1,
                      color: ShishoraColors.purpleBorder,
                    ),
                    Expanded(
                      child: IndexedStack(
                        index: controller.currentTab,
                        children: screens,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              body: IndexedStack(
                index: controller.currentTab,
                children: screens,
              ),
              bottomNavigationBar: Container(
                decoration: const BoxDecoration(
                  color: ShishoraColors.navySurface,
                  border: Border(
                    top: BorderSide(
                      color: ShishoraColors.purpleBorder,
                      width: 1,
                    ),
                  ),
                ),
                child: NavigationBar(
                  backgroundColor: ShishoraColors.navySurface,
                  indicatorColor: ShishoraColors.orangeSoft,
                  selectedIndex: controller.currentTab,
                  onDestinationSelected: controller.setTab,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: [
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(
                        Icons.home_rounded,
                        color: ShishoraColors.orangeBright,
                      ),
                      label: 'Home',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.add_circle_outline_rounded),
                      selectedIcon: Icon(
                        Icons.add_circle_rounded,
                        color: ShishoraColors.orangeBright,
                      ),
                      label: 'Report',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.badge_outlined),
                      selectedIcon: Icon(
                        Icons.badge_rounded,
                        color: ShishoraColors.orangeBright,
                      ),
                      label: 'Details',
                    ),
                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: unread > 0,
                        label: Text('$unread'),
                        backgroundColor: ShishoraColors.orange,
                        child: const Icon(Icons.person_outline_rounded),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: unread > 0,
                        label: Text('$unread'),
                        backgroundColor: ShishoraColors.orange,
                        child: const Icon(
                          Icons.person_rounded,
                          color: ShishoraColors.orangeBright,
                        ),
                      ),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
