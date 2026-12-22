import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/constants/user_role.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/features/auth/presentation/auth_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('LoginScreen', () {
    testWidgets('responsif di mobile, tablet, desktop (terang & gelap)',
        (tester) async {
      const sizes = <Size>[
        Size(390, 844),
        Size(768, 1024),
        Size(1280, 900),
      ];
      for (final size in sizes) {
        _setViewport(tester, size);
        for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: LoginScreen(onSubmit: (_) {}),
            ),
          );
          expect(find.text(AppStrings.authLoginOwnerTitle), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('role switcher mengubah judul dan CTA lalu submit valid',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      LoginFormData? submitted;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: LoginScreen(onSubmit: (data) => submitted = data),
        ),
      );

      // Submit kosong memunculkan pesan validasi tanpa memanggil onSubmit.
      await tester.ensureVisible(find.text(AppStrings.authLoginOwnerCta));
      await tester.tap(find.text(AppStrings.authLoginOwnerCta));
      await tester.pump();
      expect(find.text(AppStrings.authErrIdentifierRequired), findsOneWidget);
      expect(find.text(AppStrings.authErrPasswordRequired), findsOneWidget);
      expect(submitted, isNull);

      // Beralih ke peran Petugas Gerbang.
      await tester.ensureVisible(find.text(AppStrings.authRoleOfficer));
      await tester.tap(find.text(AppStrings.authRoleOfficer));
      await tester.pump();
      expect(find.text(AppStrings.authLoginOfficerTitle), findsOneWidget);
      expect(find.text(AppStrings.authLoginOfficerCta), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'petugas@contoh.com');
      await tester.enterText(fields.at(1), 'rahasia123');
      await tester.ensureVisible(find.text(AppStrings.authLoginOfficerCta));
      await tester.tap(find.text(AppStrings.authLoginOfficerCta));
      await tester.pump();

      expect(submitted, isNotNull);
      expect(submitted!.identifier, 'petugas@contoh.com');
      expect(submitted!.password, 'rahasia123');
      expect(submitted!.role, UserRole.officer);
    });

    testWidgets('menampilkan error, loading, dan dialog reset sandi',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      String? resetEmail;
      var tappedSubmit = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: LoginScreen(
            isLoading: true,
            errorMessage: 'Kredensial salah',
            onSubmit: (_) => tappedSubmit++,
            onResetPassword: (email) async => resetEmail = email,
          ),
        ),
      );

      expect(find.text('Kredensial salah'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tappedSubmit, 0);

      // Ubah ke isLoading: false untuk membuka dialog reset sandi.
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: LoginScreen(
            onSubmit: (_) {},
            onResetPassword: (email) async => resetEmail = email,
          ),
        ),
      );

      await tester.ensureVisible(find.text(AppStrings.authForgotPassword));
      await tester.tap(find.text(AppStrings.authForgotPassword));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.authResetTitle), findsOneWidget);
      await tester.tap(find.text(AppStrings.authResetCta));
      await tester.pump();
      expect(find.text(AppStrings.authErrEmailRequired), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(ResetPasswordDialog),
          matching: find.byType(TextFormField),
        ),
        'pengguna@contoh.com',
      );
      await tester.tap(find.text(AppStrings.authResetCta));
      await tester.pumpAndSettle();

      expect(resetEmail, 'pengguna@contoh.com');
      expect(find.text(AppStrings.authResetSentMessage), findsOneWidget);

      await tester.tap(find.text(AppStrings.authClose));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.authResetTitle), findsNothing);
    });
  });

  group('RegisterScreen', () {
    testWidgets('responsif di mobile dan desktop (terang & gelap)',
        (tester) async {
      for (final size in const <Size>[Size(390, 844), Size(1280, 900)]) {
        _setViewport(tester, size);
        for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: RegisterScreen(onSubmit: (_) {}),
            ),
          );
          expect(find.text(AppStrings.authRegisterTitle), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets('memvalidasi konfirmasi sandi dan mengirim RegisterFormData',
        (tester) async {
      _setViewport(tester, const Size(390, 844));
      RegisterFormData? submitted;
      var wentToLogin = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: RegisterScreen(
            errorMessage: 'Email sudah dipakai',
            onSubmit: (data) => submitted = data,
            onNavigateToLogin: () => wentToLogin = true,
          ),
        ),
      );

      expect(find.text('Email sudah dipakai'), findsOneWidget);

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Nama Pengguna');
      await tester.enterText(fields.at(1), 'pengguna@contoh.com');
      await tester.enterText(fields.at(3), 'password123');
      await tester.enterText(fields.at(4), 'beda12345');

      await tester.ensureVisible(find.text(AppStrings.authRegisterCta));
      await tester.tap(find.text(AppStrings.authRegisterCta));
      await tester.pump();
      expect(find.text(AppStrings.authErrConfirmMismatch), findsOneWidget);
      expect(submitted, isNull);

      await tester.enterText(fields.at(4), 'password123');
      await tester.ensureVisible(find.text(AppStrings.authRegisterCta));
      await tester.tap(find.text(AppStrings.authRegisterCta));
      await tester.pump();

      expect(submitted, isNotNull);
      expect(submitted!.fullName, 'Nama Pengguna');
      expect(submitted!.email, 'pengguna@contoh.com');
      expect(submitted!.phone, isNull);
      expect(submitted!.password, 'password123');

      await tester.enterText(fields.at(2), '081234567890');
      await tester.ensureVisible(find.text(AppStrings.authRegisterCta));
      await tester.tap(find.text(AppStrings.authRegisterCta));
      await tester.pump();
      expect(submitted!.phone, '081234567890');

      await tester.ensureVisible(find.text(AppStrings.authLoginLink));
      await tester.tap(find.text(AppStrings.authLoginLink));
      await tester.pump();
      expect(wentToLogin, isTrue);
    });
  });
}
