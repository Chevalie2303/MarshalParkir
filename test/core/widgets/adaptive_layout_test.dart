import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/constants/user_role.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/core/theme/app_tokens.dart';
import 'package:qparkir/core/widgets/widgets.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Widget _wrapShell({
  required List<AppNavItem> destinations,
  required int selectedIndex,
  required ValueChanged<int> onSelected,
  required Widget body,
  ThemeData? theme,
  String? title,
  String? roleLabel,
}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: AdaptiveScaffold(
      destinations: destinations,
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      title: title,
      roleLabel: roleLabel,
      body: body,
    ),
  );
}

void main() {
  group('AppNavPresets', () {
    test('menyediakan menu dan label peran sesuai desain QParkir', () {
      final userItems = AppNavPresets.forRole(UserRole.user);
      final officerItems = AppNavPresets.forRole(UserRole.officer);
      final adminItems = AppNavPresets.forRole(UserRole.admin);

      expect(userItems.map((e) => e.label), <String>[
        AppStrings.navHome,
        AppStrings.navHistory,
        AppStrings.navQr,
        AppStrings.navProfile,
      ]);
      expect(officerItems.map((e) => e.label), <String>[
        AppStrings.navScanQr,
        AppStrings.navHistory,
        AppStrings.navProfile,
      ]);
      expect(adminItems.map((e) => e.label), <String>[
        AppStrings.navDashboard,
        AppStrings.navVehicles,
        AppStrings.navUsers,
        AppStrings.navOfficers,
        AppStrings.navLogs,
        AppStrings.navRevenue,
        AppStrings.navCsvReport,
      ]);

      expect(AppNavPresets.roleLabel(UserRole.user), AppStrings.roleUser);
      expect(AppNavPresets.roleLabel(UserRole.officer), AppStrings.roleOfficer);
      expect(AppNavPresets.roleLabel(UserRole.admin), AppStrings.roleAdmin);
    });
  });

  group('AdaptiveScaffold mobile', () {
    testWidgets('menampilkan bottom nav untuk 4 menu di terang dan gelap',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      final tapped = <int>[];

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          _wrapShell(
            destinations: AppNavPresets.forRole(UserRole.user),
            selectedIndex: 0,
            onSelected: tapped.add,
            theme: theme,
            body: const Center(child: Text('Konten Utama')),
          ),
        );

        expect(find.byType(AdaptiveBottomNav), findsOneWidget);
        expect(find.byType(AdaptiveSideRail), findsNothing);
        expect(tester.takeException(), isNull);
      }

      await tester.tap(find.text(AppStrings.navHistory));
      await tester.tap(find.text(AppStrings.navQr));
      await tester.pump();
      expect(tapped, <int>[1, 2]);
    });

    testWidgets('memakai tombol Menu berlabel dan Drawer untuk 7 menu admin',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      var selected = 0;

      await tester.pumpWidget(
        _wrapShell(
          destinations: AppNavPresets.forRole(UserRole.admin),
          selectedIndex: selected,
          onSelected: (index) => selected = index,
          title: AppStrings.navDashboard,
          roleLabel: AppStrings.roleAdmin,
          body: const Center(child: Text('Ringkasan')),
        ),
      );

      expect(find.byType(AdaptiveBottomNav), findsNothing);
      expect(find.text(AppStrings.navMenuButton), findsOneWidget);

      await tester.tap(find.text(AppStrings.navMenuButton));
      await tester.pumpAndSettle();

      expect(find.byType(AdaptiveSideRail), findsOneWidget);
      for (final item in AppNavPresets.forRole(UserRole.admin)) {
        expect(
          find.descendant(
            of: find.byType(AdaptiveSideRail),
            matching: find.text(item.label),
          ),
          findsOneWidget,
        );
      }

      await tester.tap(find.text(AppStrings.navRevenue));
      await tester.pumpAndSettle();

      expect(selected, 5);
      expect(find.byType(AdaptiveSideRail), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('AdaptiveScaffold tablet & desktop', () {
    testWidgets('tablet memulai side rail collapsed dan bisa diperluas',
        (tester) async {
      _setViewport(tester, const Size(768, 1024));

      await tester.pumpWidget(
        _wrapShell(
          destinations: AppNavPresets.forRole(UserRole.admin),
          selectedIndex: 0,
          onSelected: (_) {},
          roleLabel: AppStrings.roleAdmin,
          body: const Center(child: Text('Isi Tablet')),
        ),
      );

      expect(
        tester.getSize(find.byType(AdaptiveSideRail)).width,
        AdaptiveSideRail.collapsedWidth,
      );
      expect(find.text(AppStrings.navDashboard), findsNothing);

      await tester.tap(find.byTooltip(AppStrings.navExpandSidebar));
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(AdaptiveSideRail)).width,
        AdaptiveSideRail.expandedWidth,
      );
      expect(find.text(AppStrings.navDashboard), findsOneWidget);

      await tester.tap(find.byTooltip(AppStrings.navCollapseSidebar));
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(AdaptiveSideRail)).width,
        AdaptiveSideRail.collapsedWidth,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop menampilkan side rail expanded dan mendukung collapse',
        (tester) async {
      _setViewport(tester, const Size(1280, 900));
      var selected = 0;

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          _wrapShell(
            destinations: AppNavPresets.forRole(UserRole.admin),
            selectedIndex: selected,
            onSelected: (i) => selected = i,
            theme: theme,
            roleLabel: AppStrings.roleAdmin,
            body: const Center(child: Text('Isi Desktop')),
          ),
        );

        expect(
          tester.getSize(find.byType(AdaptiveSideRail)).width,
          AdaptiveSideRail.expandedWidth,
        );
        expect(find.text(AppStrings.appName), findsOneWidget);
        expect(find.text('ADMIN'), findsOneWidget);
        expect(find.text('MENU UTAMA'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      await tester.tap(find.text(AppStrings.navLogs));
      await tester.pump();
      expect(selected, 4);

      await tester.tap(find.byTooltip(AppStrings.navCollapseSidebar));
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(AdaptiveSideRail)).width,
        AdaptiveSideRail.collapsedWidth,
      );
      expect(find.byTooltip(AppStrings.navLogs), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('AdaptiveContentContainer & AdaptiveGrid', () {
    testWidgets('padding dan jumlah kolom mengikuti lebar layar',
        (tester) async {
      final items = List<Widget>.generate(
        3,
        (i) => SizedBox(
          key: ValueKey<String>('item-$i'),
          height: 48,
          child: Text('Kartu $i'),
        ),
      );

      Future<void> pumpAt(Size size) async {
        _setViewport(tester, size);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: AdaptiveContentContainer(
                child: AdaptiveGrid(children: items),
              ),
            ),
          ),
        );
      }

      await pumpAt(const Size(360, 800));
      expect(
        tester.widget<Padding>(find.byType(Padding).first).padding,
        const EdgeInsets.all(AppSpacing.md),
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey<String>('item-0'))).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey<String>('item-1'))).dy,
        ),
      );
      expect(tester.takeException(), isNull);

      await pumpAt(const Size(768, 900));
      expect(
        tester.widget<Padding>(find.byType(Padding).first).padding,
        const EdgeInsets.all(AppSpacing.lg),
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey<String>('item-0'))).dy,
        tester.getTopLeft(find.byKey(const ValueKey<String>('item-1'))).dy,
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey<String>('item-0'))).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const ValueKey<String>('item-2'))).dy,
        ),
      );
      expect(tester.takeException(), isNull);

      await pumpAt(const Size(1280, 900));
      expect(
        tester.widget<Padding>(find.byType(Padding).first).padding,
        const EdgeInsets.all(AppSpacing.xl),
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey<String>('item-0'))).dy,
        tester.getTopLeft(find.byKey(const ValueKey<String>('item-2'))).dy,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
