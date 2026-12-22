import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/core/widgets/widgets.dart';
import 'package:qparkir/features/history/presentation/history_screens.dart';

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _sampleEntries = <ParkingHistoryEntry>[
  ParkingHistoryEntry(
    id: '1',
    plateNumber: 'B 1234 XYZ',
    type: ParkingLogType.entry,
    status: QParkirStatus.allowed,
    groupLabel: 'Hari ini',
    timeLabel: '09:12',
    gateLabel: 'Gerbang Utama',
    durationLabel: '2j 14m',
  ),
  ParkingHistoryEntry(
    id: '2',
    plateNumber: 'B 9876 ABC',
    type: ParkingLogType.exit,
    status: QParkirStatus.allowed,
    groupLabel: 'Hari ini',
    timeLabel: '17:40',
    gateLabel: 'Gerbang Utama',
    durationLabel: '4j 05m',
  ),
  ParkingHistoryEntry(
    id: '3',
    plateNumber: 'B 9999 ZZZ',
    type: ParkingLogType.rejected,
    status: QParkirStatus.rejected,
    groupLabel: 'Kemarin',
    timeLabel: '19:20',
    gateLabel: 'Gerbang Belakang',
    note: 'QR nonaktif',
  ),
];

void main() {
  group('ParkingHistoryScreen', () {
    testWidgets('menangani state loading, error, dan kosong', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const ParkingHistoryScreen(
            entries: <ParkingHistoryEntry>[],
            isLoading: true,
          ),
        ),
      );
      expect(find.text(AppStrings.loadingDefault), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ParkingHistoryScreen(
            entries: const <ParkingHistoryEntry>[],
            errorMessage: 'Gagal memuat riwayat',
            onRetry: () => retried = true,
          ),
        ),
      );
      expect(find.text('Gagal memuat riwayat'), findsOneWidget);
      await tester.tap(find.text(AppStrings.retryButton));
      await tester.pump();
      expect(retried, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const ParkingHistoryScreen(entries: <ParkingHistoryEntry>[]),
        ),
      );
      expect(find.text(AppStrings.historyEmptyTitle), findsOneWidget);
    });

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
              home: const ParkingHistoryScreen(
                entries: _sampleEntries,
                showSearch: true,
              ),
            ),
          );
          expect(find.text('Masuk · B 1234 XYZ'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets(
        'filter status, pencarian plat, reset filter, dan tap baris bekerja',
        (tester) async {
      _setViewport(tester, const Size(768, 1024));
      ParkingHistoryEntry? tapped;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: ParkingHistoryScreen(
            entries: _sampleEntries,
            showSearch: true,
            onEntryTap: (entry) => tapped = entry,
          ),
        ),
      );

      // Ringkasan nyata dari 3 data contoh (total 3, masuk 1, keluar 1, ditolak 1).
      expect(find.text('3'), findsOneWidget);

      // Filter Ditolak.
      await tester.tap(
        find.descendant(
          of: find.byType(HistoryFilterBar),
          matching: find.text(AppStrings.historyFilterRejected),
        ),
      );
      await tester.pump();
      expect(find.text('Akses Ditolak · B 9999 ZZZ'), findsOneWidget);
      expect(find.text('Masuk · B 1234 XYZ'), findsNothing);

      await tester.tap(find.text('Akses Ditolak · B 9999 ZZZ'));
      await tester.pump();
      expect(tapped?.id, '3');

      // Pencarian yang tidak cocok memunculkan empty state filter + Reset Filter.
      await tester.enterText(find.byType(TextFormField), 'TIDAKADA');
      await tester.pump();
      expect(find.text(AppStrings.historyFilterEmptyTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.historyResetFilterCta));
      await tester.pump();
      expect(find.text('Masuk · B 1234 XYZ'), findsOneWidget);
      expect(find.text('Keluar · B 9876 ABC'), findsOneWidget);
      expect(find.text('Akses Ditolak · B 9999 ZZZ'), findsOneWidget);
    });
  });
}
