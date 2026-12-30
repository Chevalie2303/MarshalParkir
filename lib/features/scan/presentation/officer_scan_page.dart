import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../app/router.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/utils/validators.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/profile_page.dart';
import '../../history/presentation/parking_history_page.dart';
import '../../logs/data/parking_log_repository.dart';
import '../../vehicles/data/vehicle_repository.dart';
import 'scan_screens.dart';

/// Halaman Scan Petugas terhubung ke `mobile_scanner` dan RPC `scan_vehicle` / `scan_by_plate`.
class OfficerScanPage extends ConsumerStatefulWidget {
  const OfficerScanPage({
    this.showBackButton = true,
    this.onBack,
    super.key,
  });

  final bool showBackButton;
  final VoidCallback? onBack;

  @override
  ConsumerState<OfficerScanPage> createState() => _OfficerScanPageState();
}

class _OfficerScanPageState extends ConsumerState<OfficerScanPage> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _flashEnabled = false;
  bool _isValidating = false;
  bool _cameraUnavailable = false;
  String? _errorMessage;
  ScanResultViewData? _result;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  ScanOfficerContext _officerContext() {
    final profile = ref.read(authSessionProvider).profile;
    final name = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : (profile?.email ?? 'Petugas');
    return ScanOfficerContext(
      officerName: name,
      officerInitials: initialsFromName(name),
      gateLabel: 'Gerbang Utama',
      shiftLabel: 'Shift Aktif',
    );
  }

  String _nowLabel() {
    final n = DateTime.now().toLocal();
    final hh = n.hour.toString().padLeft(2, '0');
    final mm = n.minute.toString().padLeft(2, '0');
    return '${n.day.toString().padLeft(2, '0')}/${n.month.toString().padLeft(2, '0')}/${n.year} · $hh:$mm';
  }

  Future<void> _toggleFlash() async {
    try {
      await _scannerController.toggleTorch();
      if (!mounted) return;
      setState(() => _flashEnabled = !_flashEnabled);
    } catch (_) {
      if (!mounted) return;
      setState(() => _cameraUnavailable = true);
    }
  }

  Future<void> _processCode(String raw, {required bool allowPlateFallback}) async {
    if (_isValidating || _result != null) return;
    final value = raw.trim();
    if (value.isEmpty) return;

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    final officer = _officerContext();
    try {
      final logRepo = ref.read(parkingLogRepositoryProvider);
      final Map<String, dynamic> response =
          allowPlateFallback && PlateUtils.isValid(value)
              ? await logRepo.scanByPlate(plateNumber: value)
              : await logRepo.scanVehicle(qrToken: value);

      final status = response['status'] as String?;
      if (status == 'ok') {
        final typeStr = response['type'] as String?;
        final isExit = typeStr == 'out';
        final vehicleId = response['vehicle_id'] as String?;
        String? belongingSummary;
        List<String> belongingPhotoUrls = const <String>[];
        if (vehicleId != null && vehicleId.isNotEmpty) {
          try {
            final photos = await ref
                .read(vehicleRepositoryProvider)
                .fetchBelongingPhotos(vehicleId);
            if (photos.isNotEmpty) {
              belongingSummary = '${photos.length} foto barang terdaftar';
              belongingPhotoUrls = photos
                  .map((p) => p.signedUrl)
                  .whereType<String>()
                  .where((url) => url.isNotEmpty)
                  .toList();
            }
          } catch (_) {
            belongingSummary = null;
            belongingPhotoUrls = const <String>[];
          }
        }
        ref.invalidate(parkingLogsProvider);
        if (!mounted) return;
        setState(() {
          _result = ScanResultViewData(
            outcome: ScanOutcome.allowed,
            actionType: isExit ? ScanActionType.exit : ScanActionType.entry,
            plateOrToken: (response['plate'] as String?) ?? value,
            stnkName: response['name'] as String?,
            timestampLabel: _nowLabel(),
            belongingSummary: belongingSummary,
            belongingPhotoUrls: belongingPhotoUrls,
            officerContext: officer,
          );
        });
      } else {
        final reason = switch (response['reason'] as String?) {
          'inactive' => 'QR dinonaktifkan admin',
          'not_found' => 'Token / plat tidak ditemukan',
          _ => status == 'forbidden'
              ? 'Akun tidak berwenang memindai'
              : 'Akses ditolak sistem',
        };
        if (!mounted) return;
        setState(() {
          _result = ScanResultViewData(
            outcome: ScanOutcome.rejected,
            actionType: ScanActionType.entry,
            plateOrToken: value,
            reasonLabel: reason,
            timestampLabel: _nowLabel(),
            officerContext: officer,
          );
        });
      }
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Validasi scan gagal. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isValidating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final res = _result;
    if (res != null) {
      return ScanResultScreen(
        result: res,
        onScanNext: () => setState(() => _result = null),
        onReportIncident: () {
          showDialog<void>(
            context: context,
            builder: (_) => IncidentReportedDialog(
              plateOrToken: res.plateOrToken,
            ),
          );
        },
      );
    }

    return ScanQrScreen(
      officer: _officerContext(),
      cameraUnavailable: _cameraUnavailable,
      flashEnabled: _flashEnabled,
      isValidating: _isValidating,
      errorMessage: _errorMessage,
      cameraView: MobileScanner(
        controller: _scannerController,
        onDetect: (capture) {
          final code = capture.barcodes.firstOrNull?.rawValue;
          if (code != null && code.isNotEmpty) {
            _processCode(code, allowPlateFallback: false);
          }
        },
        errorBuilder: (context, error) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_cameraUnavailable) {
              setState(() => _cameraUnavailable = true);
            }
          });
          return const SizedBox.shrink();
        },
      ),
      onToggleFlash: _toggleFlash,
      onSubmitManual: (input) => _processCode(input, allowPlateFallback: true),
      onBack: !widget.showBackButton
          ? null
          : (widget.onBack ??
              () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  final role =
                      ref.read(authSessionProvider).role ?? UserRole.user;
                  context.go(RoleRouteGuard.defaultHomeForRole(role));
                }
              }),
    );
  }
}
