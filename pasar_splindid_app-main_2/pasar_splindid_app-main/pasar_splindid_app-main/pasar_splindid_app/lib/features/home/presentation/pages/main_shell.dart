import 'package:flutter/material.dart';
import 'package:pasar_splindid_app/app/app_scope.dart';
import 'package:pasar_splindid_app/core/widgets/shared_widgets.dart';
import 'package:pasar_splindid_app/features/community/presentation/pages/community_screen.dart';
import 'package:pasar_splindid_app/features/home/presentation/pages/dashboard_screen.dart';
import 'package:pasar_splindid_app/features/map/presentation/pages/map_screen.dart';
import 'package:pasar_splindid_app/features/market/presentation/pages/market_screen.dart';
import 'package:pasar_splindid_app/features/settings/presentation/pages/settings_screen.dart';
import 'package:pasar_splindid_app/features/utility/presentation/pages/utility_screens.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = AppScope.of(context).dependencies.homeViewModel;
    const pages = [
      DashboardPage(),
      MarketCatalogPage(),
      CommunityPage(),
      MapPage(),
      SettingsPage(),
    ];
    const icons = [
      Icons.home_outlined,
      Icons.storefront_outlined,
      Icons.groups_2_outlined,
      Icons.map_outlined,
      Icons.settings_outlined,
    ];
    const labels = ['Dashboard', 'Pasar', 'Komunitas', 'Peta', 'Pengaturan'];

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final selected = viewModel.selectedPage;
        return Scaffold(
          body: Column(
            children: [
              Container(
                height: MediaQuery.paddingOf(context).top,
                color: forest,
              ),
              AppHeader(
                onSearch: () => openPage(context, const SearchPage()),
                onNotifications: () =>
                    openPage(context, const NotificationsPage()),
                dashboard: selected == 0,
              ),
              Expanded(
                child: IndexedStack(index: selected, children: pages),
              ),
              SafeArea(
                top: false,
                child: Container(
                  height: 66,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFE1E7E2))),
                  ),
                  child: Row(
                    children: List.generate(5, (index) {
                      final active = selected == index;
                      return Expanded(
                        child: InkWell(
                          onTap: () => viewModel.selectPage(index),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                icons[index],
                                size: 23,
                                color: active
                                    ? forest
                                    : const Color(0xFF647069),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                labels[index],
                                style: TextStyle(
                                  fontSize: 10,
                                  color: active
                                      ? forest
                                      : const Color(0xFF56625B),
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
