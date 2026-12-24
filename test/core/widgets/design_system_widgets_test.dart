import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/core/widgets/widgets.dart';

Widget _wrap(
  Widget child, {
  ThemeData? theme,
  Size surfaceSize = const Size(360, 640),
}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light,
    home: MediaQuery(
      data: MediaQueryData(size: surfaceSize),
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('menjalankan callback pada semua varian dan tinggi >= 48',
        (tester) async {
      for (final variant in AppButtonVariant.values) {
        var tapped = 0;
        await tester.pumpWidget(
          _wrap(
            AppButton(
              label: 'Aksi ${variant.name}',
              variant: variant,
              onPressed: () => tapped++,
            ),
          ),
        );

        final size = tester.getSize(find.byType(AppButton));
        expect(size.height, greaterThanOrEqualTo(48));

        await tester.tap(find.text('Aksi ${variant.name}'));
        await tester.pump();
        expect(tapped, 1);
      }
    });

    testWidgets('menonaktifkan tap saat disabled atau loading', (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const AppButton(label: 'Nonaktif', onPressed: null),
              AppButton(
                label: 'Memproses',
                isLoading: true,
                onPressed: () => tapped++,
              ),
            ],
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Nonaktif'));
      await tester.tap(find.text('Memproses'));
      await tester.pump();
      expect(tapped, 0);
    });
  });

  group('AppTextField', () {
    testWidgets('menampilkan label, validasi error, dan toggle sandi',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          Form(
            key: formKey,
            child: AppTextField(
              label: 'Kata Sandi',
              isRequired: true,
              controller: controller,
              hintText: 'Masukkan sandi',
              obscureText: true,
              enableVisibilityToggle: true,
              validator: (value) =>
                  (value == null || value.isEmpty) ? 'Wajib diisi' : null,
            ),
          ),
        ),
      );

      expect(find.text('Kata Sandi *', findRichText: true), findsOneWidget);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Wajib diisi'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'rahasia123');
      expect(controller.text, 'rahasia123');

      final editableBefore =
          tester.widget<EditableText>(find.byType(EditableText));
      expect(editableBefore.obscureText, isTrue);

      await tester.tap(find.byTooltip(AppStrings.showPassword));
      await tester.pump();

      final editableAfter =
          tester.widget<EditableText>(find.byType(EditableText));
      expect(editableAfter.obscureText, isFalse);
      expect(find.byTooltip(AppStrings.hidePassword), findsOneWidget);
    });
  });

  group('AppStatusBadge', () {
    testWidgets('menampilkan label dan ikon default di mode terang dan gelap',
        (tester) async {
      const expectedLabels = <String>[
        AppStrings.statusAllowed,
        AppStrings.statusRejected,
        AppStrings.statusAlreadyInside,
        AppStrings.statusActive,
        AppStrings.statusInactive,
      ];

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          _wrap(
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: QParkirStatus.values
                  .map((status) => AppStatusBadge(status: status))
                  .toList(),
            ),
            theme: theme,
          ),
        );

        for (final label in expectedLabels) {
          expect(find.text(label), findsOneWidget);
        }
        expect(find.byType(Icon), findsNWidgets(QParkirStatus.values.length));
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('AppCard & VehicleSummaryCard', () {
    testWidgets('menampilkan ringkasan kendaraan dan menjalankan onTap',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          VehicleSummaryCard(
            plateNumber: 'B 1234 XYZ',
            ownerName: 'Ahmad Fauzi',
            status: QParkirStatus.active,
            statusText: 'Di dalam · 2 jam',
            highlighted: true,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('B 1234 XYZ'), findsOneWidget);
      expect(find.text('Ahmad Fauzi'), findsOneWidget);
      expect(find.text('Di dalam · 2 jam'), findsOneWidget);

      await tester.tap(find.text('B 1234 XYZ'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  group('SensitiveInfoCard', () {
    testWidgets('menyensor data sensitif default dan toggle ikon mata bekerja',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SensitiveInfoCard(
            title: 'Informasi Terverifikasi',
            items: <SensitiveInfoItem>[
              SensitiveInfoItem(
                label: 'Nama di STNK',
                value: 'Ahmad Fauzi',
                maskedLength: 10,
              ),
              SensitiveInfoItem(
                label: 'Nomor Rangka',
                value: 'MH1JM2110NK123456',
                maskedLength: 17,
              ),
              SensitiveInfoItem(
                label: 'Terdaftar Sejak',
                value: '12 November 2026',
                isSensitive: false,
              ),
            ],
          ),
        ),
      );

      expect(find.text('**********'), findsOneWidget);
      expect(find.text('*****************'), findsOneWidget);
      expect(find.text('12 November 2026'), findsOneWidget);
      expect(find.text('Ahmad Fauzi'), findsNothing);
      expect(find.text('MH1JM2110NK123456'), findsNothing);

      final toggleSize =
          tester.getSize(find.byTooltip(AppStrings.showSensitiveData));
      expect(toggleSize.width, greaterThanOrEqualTo(44));
      expect(toggleSize.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byTooltip(AppStrings.showSensitiveData));
      await tester.pump();

      expect(find.text('Ahmad Fauzi'), findsOneWidget);
      expect(find.text('MH1JM2110NK123456'), findsOneWidget);
      expect(find.text('**********'), findsNothing);

      await tester.tap(find.byTooltip(AppStrings.hideSensitiveData));
      await tester.pump();

      expect(find.text('**********'), findsOneWidget);
      expect(find.text('*****************'), findsOneWidget);
    });
  });

  group('State views & callout', () {
    testWidgets('aman dari overflow pada layar 360px di terang dan gelap',
        (tester) async {
      var retried = false;
      var acted = false;

      for (final theme in <ThemeData>[AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          _wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const AppLoadingView(),
                const SizedBox(height: 16),
                AppEmptyView(
                  actionLabel: 'Daftar Motor',
                  onAction: () => acted = true,
                ),
                const SizedBox(height: 16),
                AppErrorView(onRetry: () => retried = true),
                const SizedBox(height: 16),
                const AppCalloutBanner(
                  tone: AppCalloutTone.success,
                  title: 'Tercatat',
                  message: 'Kendaraan masuk tercatat tanpa duplikasi.',
                ),
                const SizedBox(height: 8),
                const AppCalloutBanner(
                  tone: AppCalloutTone.warning,
                  message: 'Kendaraan masih tercatat di dalam area.',
                ),
                const SizedBox(height: 8),
                const AppCalloutBanner(
                  tone: AppCalloutTone.danger,
                  message: 'QR tidak dikenali atau nonaktif.',
                ),
                const SizedBox(height: 8),
                const AppCalloutBanner(
                  tone: AppCalloutTone.info,
                  message: 'Data sensitif dapat dibuka lewat ikon mata.',
                ),
              ],
            ),
            theme: theme,
            surfaceSize: const Size(360, 640),
          ),
        );

        expect(tester.takeException(), isNull);
      }

      await tester.ensureVisible(find.text('Daftar Motor'));
      await tester.tap(find.text('Daftar Motor'));
      await tester.pump();
      expect(acted, isTrue);

      await tester.ensureVisible(find.text(AppStrings.retryButton));
      await tester.tap(find.text(AppStrings.retryButton));
      await tester.pump();
      expect(retried, isTrue);
    });
  });
}
