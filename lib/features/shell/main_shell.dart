import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/features/backfill/quick_backfill_screen.dart';
import 'package:mounjaro/features/home/home_screen.dart';
import 'package:mounjaro/features/injections/injections_screen.dart';
import 'package:mounjaro/features/measurements/measurements_screen.dart';
import 'package:mounjaro/features/onboarding/onboarding_screen.dart';
import 'package:mounjaro/features/settings/profile_settings_sheet.dart';
import 'package:mounjaro/features/shell/app_drawer.dart';
import 'package:mounjaro/features/supplements/supplements_screen.dart';

/// Sadece 3 sekmeden oluşan ana uygulama kabuğu:
/// 1. Ana Sayfa
/// 2. Enjeksiyon Takibi
/// 3. Kilo ve Ölçü Takibi
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.controller});

  final AppDataController? controller;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AppDataController _controller;
  late final bool _ownsController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AppDataController();
    _controller.loadAll();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _openSettings() {
    showProfileSettingsSheet(
      context,
      controller: _controller,
      onOpenQuickBackfill: _openQuickBackfill,
      onOpenSupplements: _openSupplements,
    );
  }

  void _openQuickBackfill() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuickBackfillScreen(controller: _controller),
      ),
    );
  }

  void _openSupplements() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SupplementsScreen(controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        if (_controller.isLoading) {
          return const GradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.accentOrange,
                ),
              ),
            ),
          );
        }

        if (_controller.loadError != null) {
          return GradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _controller.loadError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: _controller.loadAll,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        if (_controller.needsOnboarding) {
          return OnboardingScreen(
            controller: _controller,
            onOpenQuickBackfillAfter: _openQuickBackfill,
          );
        }

        return GradientBackground(
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: Colors.transparent,
            drawer: AppDrawer(
              controller: _controller,
              onOpenSettings: _openSettings,
              onOpenQuickBackfill: _openQuickBackfill,
              onOpenSupplements: _openSupplements,
            ),
            body: IndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(
                  controller: _controller,
                  onNavigateTab: _selectTab,
                  onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
                  onOpenSettings: _openSettings,
                  onOpenQuickBackfill: _openQuickBackfill,
                  onOpenSupplements: _openSupplements,
                ),
                InjectionsScreen(
                  controller: _controller,
                  onOpenQuickBackfill: _openQuickBackfill,
                ),
                MeasurementsScreen(
                  controller: _controller,
                  onOpenQuickBackfill: _openQuickBackfill,
                ),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.cardBorder, width: 1),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: _selectTab,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Ana Sayfa',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.vaccines_outlined),
                    selectedIcon: Icon(Icons.vaccines_rounded),
                    label: 'Enjeksiyon Takibi',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.monitor_weight_outlined),
                    selectedIcon: Icon(Icons.monitor_weight_rounded),
                    label: 'Kilo ve Ölçü Takibi',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
