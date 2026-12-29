import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';

/// Modal inspeksi kendaraan & kontrol status QR sesuai `Admin/Overlay - Detail Motor`.
Future<void> showAdminVehicleDetailDialog(
  BuildContext context, {
  required AdminVehicleRow vehicle,
  ValueChanged<bool>? onToggleQrActive,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => AdminVehicleDetailDialog(
      vehicle: vehicle,
      onToggleQrActive: onToggleQrActive,
    ),
  );
}

class AdminVehicleDetailDialog extends StatelessWidget {
  const AdminVehicleDetailDialog({
    required this.vehicle,
    this.onToggleQrActive,
    super.key,
  });

  final AdminVehicleRow vehicle;
  final ValueChanged<bool>? onToggleQrActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              DecoratedBox(
                decoration:
                    const BoxDecoration(gradient: AppGradients.heroHeader),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              AppStrings.adminModalVehicleTitle,
                              style: AppTypography.subtitle.copyWith(
                                color: AppColors.neutral0,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${vehicle.plateNumber} · ${vehicle.vehicleModel}',
                              style: AppTypography.small.copyWith(
                                color: AppColors.blueSkySoft,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.neutral0.withValues(alpha: 0.18),
                        ),
                        tooltip: AppStrings.authClose,
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.neutral0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _DetailPair(
                      label: AppStrings.qrFieldStnkName,
                      value: '${vehicle.stnkName} (${vehicle.ownerEmail})',
                    ),
                    const Divider(height: 20),
                    _DetailPair(
                      label: AppStrings.qrFieldChassis,
                      value: vehicle.chassisNumber,
                    ),
                    const Divider(height: 20),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Token QR Aktif',
                            style: AppTypography.small
                                .copyWith(color: qp.secondaryText),
                          ),
                        ),
                        AppStatusBadge(
                          status: vehicle.qrActive
                              ? QParkirStatus.active
                              : QParkirStatus.rejected,
                          label:
                              '${vehicle.qrToken} · ${vehicle.qrActive ? AppStrings.statusActive : AppStrings.statusInactive}',
                          showIcon: false,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      AppStrings.adminModalBelongingsHeader,
                      style: AppTypography.fieldLabel.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (vehicle.belongings.isEmpty)
                      Text(
                        AppStrings.scanResNoBelongings,
                        style: AppTypography.small
                            .copyWith(color: qp.mutedText),
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: vehicle.belongings
                            .map(
                              (item) => Container(
                                width: 224,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: qp.subtleSurface,
                                  borderRadius: AppRadius.mdAll,
                                  border: Border.all(color: qp.cardBorder),
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Builder(
                                      builder: (context) {
                                        final fallbackIcon = Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: qp.primarySoft,
                                            borderRadius: AppRadius.smAll,
                                          ),
                                          child: Icon(
                                            Icons.photo_camera_outlined,
                                            size: 18,
                                            color: theme.brightness ==
                                                    Brightness.dark
                                                ? AppColors.darkPrimary
                                                : AppColors.primary500,
                                          ),
                                        );
                                        final url = item.signedUrl;
                                        if (url == null || url.isEmpty) {
                                          return fallbackIcon;
                                        }
                                        return ClipRRect(
                                          borderRadius: AppRadius.smAll,
                                          child: Image.network(
                                            url,
                                            width: 44,
                                            height: 44,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                fallbackIcon,
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.fieldLabel
                                                .copyWith(
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                          ),
                                          Text(
                                            item.sizeNote,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.caption
                                                .copyWith(
                                              color: qp.mutedText,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    const AppCalloutBanner(
                      tone: AppCalloutTone.danger,
                      message: AppStrings.adminModalQrWarning,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            label: AppStrings.authClose,
                            variant: AppButtonVariant.neutral,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: vehicle.qrActive
                                ? AppStrings.adminModalDeactivateQr
                                : AppStrings.adminModalActivateQr,
                            variant: vehicle.qrActive
                                ? AppButtonVariant.danger
                                : AppButtonVariant.primary,
                            onPressed: () {
                              onToggleQrActive?.call(!vehicle.qrActive);
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Modal tambah petugas gerbang sesuai `Admin/Overlay - Tambah Petugas`.
Future<void> showAdminAddOfficerDialog(
  BuildContext context, {
  ValueChanged<NewOfficerFormData>? onSave,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => AdminAddOfficerDialog(onSave: onSave),
  );
}

class AdminAddOfficerDialog extends StatefulWidget {
  const AdminAddOfficerDialog({this.onSave, super.key});

  final ValueChanged<NewOfficerFormData>? onSave;

  @override
  State<AdminAddOfficerDialog> createState() => _AdminAddOfficerDialogState();
}

class _AdminAddOfficerDialogState extends State<AdminAddOfficerDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String _selectedShift = 'Shift Pagi (07:00–15:00)';
  String _selectedGate = 'Gerbang Utama';

  static const List<String> _shifts = <String>[
    'Shift Pagi (07:00–15:00)',
    'Shift Sore (15:00–23:00)',
  ];
  static const List<String> _gates = <String>[
    'Gerbang Utama',
    'Gerbang Belakang',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave?.call(
      NewOfficerFormData(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        shiftLabel: _selectedShift,
        gateLabel: _selectedGate,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppStrings.adminModalAddOfficerTitle,
                  style: AppTypography.subtitle.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.adminModalAddOfficerSub,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: AppStrings.adminModalOfficerNameLabel,
                  hintText: 'Contoh: Dimas Pratama',
                  controller: _nameController,
                  isRequired: true,
                  validator: (val) {
                    if (val == null || val.trim().length < 3) {
                      return AppStrings.authErrNameTooShort;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: AppStrings.adminModalOfficerEmailLabel,
                  hintText: 'dimas.petugas@qparkir.id',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  isRequired: true,
                  validator: (val) {
                    final v = val?.trim() ?? '';
                    if (v.isEmpty) return AppStrings.authErrEmailRequired;
                    if (!v.contains('@') || !v.contains('.')) {
                      return AppStrings.authErrEmailInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.adminModalShiftLabel,
                  style: AppTypography.fieldLabel.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedShift,
                        isExpanded: true,
                        items: _shifts
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s,
                                child: Text(
                                  s,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedShift = v);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedGate,
                        isExpanded: true,
                        items: _gates
                            .map(
                              (g) => DropdownMenuItem<String>(
                                value: g,
                                child: Text(
                                  g,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedGate = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const AppCalloutBanner(
                  tone: AppCalloutTone.info,
                  message: AppStrings.adminModalGuardNote,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        label: AppStrings.qrCancelCta,
                        variant: AppButtonVariant.neutral,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        label: AppStrings.adminModalSaveOfficer,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal konfirmasi berkas CSV siap diunduh sesuai `Admin/Overlay - Ekspor CSV`.
Future<void> showAdminCsvReadyDialog(
  BuildContext context, {
  required String fileName,
  required int exitedCount,
  required int totalRevenueIdr,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => AdminCsvReadyDialog(
      fileName: fileName,
      exitedCount: exitedCount,
      totalRevenueIdr: totalRevenueIdr,
    ),
  );
}

class AdminCsvReadyDialog extends StatelessWidget {
  const AdminCsvReadyDialog({
    required this.fileName,
    required this.exitedCount,
    required this.totalRevenueIdr,
    super.key,
  });

  final String fileName;
  final int exitedCount;
  final int totalRevenueIdr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: qp.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 28, color: qp.success),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.adminModalCsvReadyTitle,
                textAlign: TextAlign.center,
                style: AppTypography.subtitle.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Berkas $fileName ($exitedCount sesi keluar · ${formatIdr(totalRevenueIdr)}) berhasil dibuat.',
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: qp.secondaryText),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: AppColors.success500,
                  foregroundColor: AppColors.neutral0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdAll,
                  ),
                ),
                child: const Text(
                  AppStrings.adminModalCsvDone,
                  style: AppTypography.buttonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPair extends StatelessWidget {
  const _DetailPair({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: AppTypography.small.copyWith(color: qp.secondaryText),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.small.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
