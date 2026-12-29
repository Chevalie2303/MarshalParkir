import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../qr_view_data.dart';

/// Callback pengiriman perubahan data kendaraan.
typedef VehicleEditSubmit = Future<void> Function({
  required String plateNumber,
  required String stnkName,
  required String chassisNumber,
});

/// Menampilkan dialog edit data kendaraan dengan validasi dan penanganan error 23505.
Future<bool?> showVehicleEditDialog(
  BuildContext context, {
  required VehicleQrViewData vehicle,
  required VehicleEditSubmit onSubmit,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => VehicleEditDialog(
      vehicle: vehicle,
      onSubmit: onSubmit,
    ),
  );
}

/// Dialog edit data motor yang mengikuti design system QParkir.
class VehicleEditDialog extends StatefulWidget {
  const VehicleEditDialog({
    required this.vehicle,
    required this.onSubmit,
    super.key,
  });

  final VehicleQrViewData vehicle;
  final VehicleEditSubmit onSubmit;

  @override
  State<VehicleEditDialog> createState() => _VehicleEditDialogState();
}

class _VehicleEditDialogState extends State<VehicleEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plateController;
  late final TextEditingController _stnkNameController;
  late final TextEditingController _chassisController;

  bool _submitting = false;
  String? _formError;
  String? _plateError;
  String? _chassisError;

  @override
  void initState() {
    super.initState();
    _plateController = TextEditingController(text: widget.vehicle.plateNumber);
    _stnkNameController = TextEditingController(text: widget.vehicle.stnkName);
    _chassisController =
        TextEditingController(text: widget.vehicle.chassisNumber);
  }

  @override
  void dispose() {
    _plateController.dispose();
    _stnkNameController.dispose();
    _chassisController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_submitting) return;
    setState(() {
      _formError = null;
      _plateError = null;
      _chassisError = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final normalizedPlate = PlateUtils.normalize(_plateController.text);
    final trimmedStnk = _stnkNameController.text.trim();
    final normalizedChassis = ChassisUtils.normalize(_chassisController.text);

    setState(() => _submitting = true);
    try {
      await widget.onSubmit(
        plateNumber: normalizedPlate,
        stnkName: trimmedStnk,
        chassisNumber: normalizedChassis,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on DuplicateFailure catch (e) {
      if (!mounted) return;
      final lower = e.message.toLowerCase();
      setState(() {
        _submitting = false;
        if (lower.contains('polisi')) {
          _plateError = e.message;
        } else if (lower.contains('rangka')) {
          _chassisError = e.message;
        } else {
          _formError = e.message;
        }
      });
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _formError = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _formError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return PopScope(
      canPop: !_submitting,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: qp.primarySoft,
                          borderRadius: AppRadius.mdAll,
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          color: AppColors.primary500,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          AppStrings.vehicleEditTitle,
                          style: AppTypography.title.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    key: const Key('vehicle_edit_plate_field'),
                    controller: _plateController,
                    label: AppStrings.vehiclePlateLabel,
                    hintText: AppStrings.vehiclePlateHint,
                    helperText: AppStrings.vehiclePlateHelper,
                    errorText: _plateError,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final raw = value?.trim() ?? '';
                      if (raw.isEmpty) return AppStrings.vehicleErrPlateRequired;
                      if (!PlateUtils.isValid(raw)) {
                        return AppStrings.vehicleErrPlateInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    key: const Key('vehicle_edit_stnk_field'),
                    controller: _stnkNameController,
                    label: AppStrings.vehicleStnkNameLabel,
                    hintText: AppStrings.vehicleStnkNameHint,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final raw = value?.trim() ?? '';
                      if (raw.isEmpty) return AppStrings.vehicleErrStnkRequired;
                      if (raw.length < 3) {
                        return AppStrings.vehicleErrStnkTooShort;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    key: const Key('vehicle_edit_chassis_field'),
                    controller: _chassisController,
                    label: AppStrings.vehicleChassisLabel,
                    hintText: AppStrings.vehicleChassisHint,
                    helperText: AppStrings.vehicleChassisHelper,
                    errorText: _chassisError,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleSave(),
                    validator: (value) {
                      final raw = value?.trim() ?? '';
                      if (raw.isEmpty) {
                        return AppStrings.vehicleErrChassisRequired;
                      }
                      if (!ChassisUtils.isValid(raw)) {
                        return AppStrings.vehicleErrChassisInvalid;
                      }
                      return null;
                    },
                  ),
                  if (_formError != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    AppCalloutBanner(
                      tone: AppCalloutTone.danger,
                      message: _formError!,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    key: const Key('vehicle_edit_save_button'),
                    label: AppStrings.vehicleEditSaveCta,
                    isLoading: _submitting,
                    onPressed: _handleSave,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: AppStrings.qrCancelCta,
                    variant: AppButtonVariant.neutral,
                    onPressed:
                        _submitting ? null : () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Menampilkan dialog konfirmasi sebelum menghapus data motor secara permanen.
Future<bool?> showVehicleDeleteDialog(
  BuildContext context, {
  required VehicleQrViewData vehicle,
  required Future<void> Function() onConfirm,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => VehicleDeleteDialog(
      vehicle: vehicle,
      onConfirm: onConfirm,
    ),
  );
}

/// Dialog konfirmasi hapus motor bergaya FigCraft.
class VehicleDeleteDialog extends StatefulWidget {
  const VehicleDeleteDialog({
    required this.vehicle,
    required this.onConfirm,
    super.key,
  });

  final VehicleQrViewData vehicle;
  final Future<void> Function() onConfirm;

  @override
  State<VehicleDeleteDialog> createState() => _VehicleDeleteDialogState();
}

class _VehicleDeleteDialogState extends State<VehicleDeleteDialog> {
  bool _submitting = false;
  String? _errorMessage;

  Future<void> _handleConfirm() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      await widget.onConfirm();
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return PopScope(
      canPop: !_submitting,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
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
                      color: qp.dangerContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      size: 30,
                      color: qp.danger,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.vehicleDeleteDialogTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.title.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.vehicle.plateNumber,
                  textAlign: TextAlign.center,
                  style: AppTypography.subtitle.copyWith(
                    color: qp.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.vehicleDeleteDialogMessage,
                  textAlign: TextAlign.center,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
                if (_errorMessage != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  AppCalloutBanner(
                    tone: AppCalloutTone.danger,
                    message: _errorMessage!,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  key: const Key('vehicle_delete_confirm_button'),
                  label: AppStrings.vehicleDeleteConfirmCta,
                  variant: AppButtonVariant.danger,
                  isLoading: _submitting,
                  onPressed: _handleConfirm,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  key: const Key('vehicle_delete_cancel_button'),
                  label: AppStrings.qrCancelCta,
                  variant: AppButtonVariant.neutral,
                  onPressed:
                      _submitting ? null : () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
