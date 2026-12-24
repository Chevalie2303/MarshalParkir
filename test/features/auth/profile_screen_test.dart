import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/features/auth/presentation/auth_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _sampleProfile = UserProfileViewData(
  fullName: 'Ahmad Fauzi',
  email: 'ahmad@email.com',
  initials: 'AF',
  notificationsEnabled: true,
);

void main() {
  group('ProfileScreen', () {
    testWidgets('responsif di mobile, tablet, desktop (terang & gelap)',
        (tester) async {
      for (final size in const <Size>[
        Size(390, 844),
        Size(768, 1024),
        Size(1280, 900),
      ]) {
        _setViewport(tester, size);
        for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: ProfileScreen(
                profile: _sampleProfile,
                onOpenOfficerMode: () {},
                onAddVehicle: () {},
                onOpenAdminWeb: () {},
                onSignOut: () {},
              ),
            ),
          );
          expect(find.text('Ahmad Fauzi'), findsOneWidget);
          expect(find.text(AppStrings.profileTitle), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets(
        'toggle notifikasi, sheet UU PDP, dan tombol aksi bekerja',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      bool? notifValue;
      var signedOut = false;
      var openedOfficer = false;
      var openedAdmin = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ProfileScreen(
            profile: _sampleProfile,
            onOpenOfficerMode: () => openedOfficer = true,
            onOpenAdminWeb: () => openedAdmin = true,
            onNotificationsChanged: (v) => notifValue = v,
            onSignOut: () => signedOut = true,
          ),
        ),
      );

      expect(find.text(AppStrings.statusActive), findsOneWidget);
      await tester.ensureVisible(find.text(AppStrings.profileNotifTitle));
      await tester.tap(find.text(AppStrings.profileNotifTitle));
      await tester.pump();
      expect(notifValue, isFalse);
      expect(find.text(AppStrings.statusInactive), findsOneWidget);

      await tester.ensureVisible(find.text(AppStrings.profilePrivacyTitle));
      await tester.tap(find.text(AppStrings.profilePrivacyTitle));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.privacySheetTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.privacySheetAcknowledge));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.privacySheetTitle), findsNothing);

      await tester.ensureVisible(find.text(AppStrings.profileOfficerModeTitle));
      await tester.tap(find.text(AppStrings.profileOfficerModeTitle));
      await tester.ensureVisible(find.text(AppStrings.profileAdminWebTitle));
      await tester.tap(find.text(AppStrings.profileAdminWebTitle));
      await tester.ensureVisible(find.text(AppStrings.profileSignOutCta));
      await tester.tap(find.text(AppStrings.profileSignOutCta));
      await tester.pump();

      expect(openedOfficer, isTrue);
      expect(openedAdmin, isTrue);
      expect(signedOut, isTrue);
    });
  });
}
