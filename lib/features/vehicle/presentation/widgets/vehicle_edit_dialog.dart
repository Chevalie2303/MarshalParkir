import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_registration_input.dart';
import 'vehicle_registration_status_banner.dart';

typedef VehicleEditSubmit = Future<AppFailure?> Function({
  required String plateNumber,
  required String stnkName,
  required String chassisNumber,
});

/// Dialog edit data motor dengan validasi, normalisasi, dan penanganan error.
class VehicleEditDialog extends StatefulWidget {
  const VehicleEditDialog({
    super.key,
    required this.vehicle,
    required this.onSubmit,
  });

  final Vehicle vehicle;
  final VehicleEditSubmit onSubmit;

  @override
  State<VehicleEditDialog> createState() => _VehicleEditDialogState();
}

class _VehicleEditDialogState extends State<VehicleEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plateController;
  late final TextEditingController _stnkNameController;
  late final TextEditingController _chassisController;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _plateController = TextEditingController(text: widget.vehicle.plateNumber);
    _stnkNameController = TextEditingController(text: widget.vehicle.stnkName);
    _chassisController = TextEditingController(
      text: widget.vehicle.chassisNumber,
    );
  }

  @override
  void dispose() {
    _plateController.dispose();
    _stnkNameController.dispose();
    _chassisController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final plate = VehicleRegistrationValidator.normalizePlate(
      _plateController.text,
    );
    final stnkName = VehicleRegistrationValidator.normalizeStnkName(
      _stnkNameController.text,
    );
    final chassis = VehicleRegistrationValidator.normalizeChassis(
      _chassisController.text,
    );

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final failure = await widget.onSubmit(
      plateNumber: plate,
      stnkName: stnkName,
      chassisNumber: chassis,
    );

    if (!mounted) return;

    if (failure == null) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _isSaving = false;
      _errorMessage = failure.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.vehicleEditDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_errorMessage != null) ...<Widget>[
                  VehicleErrorBanner(message: _errorMessage!),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  key: const Key('vehicle_edit_plate_field'),
                  controller: _plateController,
                  enabled: !_isSaving,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: AppStrings.vehiclePlateLabel,
                    hintText: AppStrings.vehiclePlateHint,
                  ),
                  validator: VehicleRegistrationValidator.validatePlate,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('vehicle_edit_stnk_field'),
                  controller: _stnkNameController,
                  enabled: !_isSaving,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: AppStrings.vehicleStnkNameLabel,
                    hintText: AppStrings.vehicleStnkNameHint,
                  ),
                  validator: VehicleRegistrationValidator.validateStnkName,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('vehicle_edit_chassis_field'),
                  controller: _chassisController,
                  enabled: !_isSaving,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: AppStrings.vehicleChassisLabel,
                    hintText: AppStrings.vehicleChassisHint,
                  ),
                  validator: VehicleRegistrationValidator.validateChassis,
                  onFieldSubmitted: (_) => _save(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.vehicleCancelButton),
        ),
        FilledButton(
          key: const Key('vehicle_edit_save_button'),
          onPressed: _isSaving ? null : _save,
          child: Text(
            _isSaving
                ? AppStrings.vehicleSavingButton
                : AppStrings.vehicleSaveButton,
          ),
        ),
      ],
    );
  }
}
