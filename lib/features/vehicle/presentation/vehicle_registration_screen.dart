import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/responsive.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_registration_input.dart';
import 'vehicle_registration_controller.dart';
import 'widgets/vehicle_registration_status_banner.dart';

/// Layar sementara registrasi motor (logika + validasi + normalisasi).
///
/// Mengikuti panduan `TEAM.md`: widget standar dapat diganti dengan desain
/// final dari Iqbal tanpa mengubah lapisan domain/data/controller.
class VehicleRegistrationScreen extends ConsumerStatefulWidget {
  const VehicleRegistrationScreen({super.key, this.onRegistered});

  /// Callback opsional saat kendaraan berhasil terdaftar.
  final ValueChanged<Vehicle>? onRegistered;

  @override
  ConsumerState<VehicleRegistrationScreen> createState() =>
      _VehicleRegistrationScreenState();
}

class _VehicleRegistrationScreenState
    extends ConsumerState<VehicleRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plateController = TextEditingController();
  final _stnkNameController = TextEditingController();
  final _chassisController = TextEditingController();

  String _normalizedPlatePreview = '';

  @override
  void initState() {
    super.initState();
    _plateController.addListener(_onPlateChanged);
  }

  @override
  void dispose() {
    _plateController.removeListener(_onPlateChanged);
    _plateController.dispose();
    _stnkNameController.dispose();
    _chassisController.dispose();
    super.dispose();
  }

  void _onPlateChanged() {
    final next = VehicleRegistrationValidator.normalizePlate(
      _plateController.text,
    );
    if (next != _normalizedPlatePreview) {
      setState(() => _normalizedPlatePreview = next);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final normalizedPlate = VehicleRegistrationValidator.normalizePlate(
      _plateController.text,
    );
    final normalizedStnk = VehicleRegistrationValidator.normalizeStnkName(
      _stnkNameController.text,
    );
    final normalizedChassis = VehicleRegistrationValidator.normalizeChassis(
      _chassisController.text,
    );

    _plateController.text = normalizedPlate;
    _stnkNameController.text = normalizedStnk;
    _chassisController.text = normalizedChassis;

    final ok = await ref
        .read(vehicleRegistrationControllerProvider.notifier)
        .submit(
          plateNumber: normalizedPlate,
          stnkName: normalizedStnk,
          chassisNumber: normalizedChassis,
        );

    if (!ok || !mounted) return;

    final state = ref.read(vehicleRegistrationControllerProvider);
    if (state is VehicleRegistrationSuccess) {
      widget.onRegistered?.call(state.vehicle);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _plateController.clear();
    _stnkNameController.clear();
    _chassisController.clear();
    setState(() => _normalizedPlatePreview = '');
    ref.read(vehicleRegistrationControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vehicleRegistrationControllerProvider);
    final isSubmitting = state is VehicleRegistrationSubmitting;
    final errorMessage = switch (state) {
      VehicleRegistrationError(:final failure) => failure.message,
      _ => null,
    };
    final registeredVehicle = switch (state) {
      VehicleRegistrationSuccess(:final vehicle) => vehicle,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.vehicleRegisterTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(context.isMobile ? 16 : 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: registeredVehicle != null
                  ? VehicleRegistrationSuccessCard(
                      vehicle: registeredVehicle,
                      onRegisterAnother: _resetForm,
                    )
                  : _buildForm(
                      context,
                      isSubmitting: isSubmitting,
                      errorMessage: errorMessage,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context, {
    required bool isSubmitting,
    required String? errorMessage,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.vehicleRegisterSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          if (errorMessage != null) ...<Widget>[
            VehicleErrorBanner(message: errorMessage),
            const SizedBox(height: 16),
          ],
          TextFormField(
            key: const Key('vehicle_plate_field'),
            controller: _plateController,
            enabled: !isSubmitting,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: AppStrings.vehiclePlateLabel,
              hintText: AppStrings.vehiclePlateHint,
              prefixIcon: Icon(Icons.pin_outlined),
            ),
            validator: VehicleRegistrationValidator.validatePlate,
          ),
          if (_normalizedPlatePreview.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              '${AppStrings.vehiclePlateNormalizedPrefix}$_normalizedPlatePreview',
              key: const Key('vehicle_plate_preview'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('vehicle_stnk_name_field'),
            controller: _stnkNameController,
            enabled: !isSubmitting,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: AppStrings.vehicleStnkNameLabel,
              hintText: AppStrings.vehicleStnkNameHint,
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            validator: VehicleRegistrationValidator.validateStnkName,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('vehicle_chassis_field'),
            controller: _chassisController,
            enabled: !isSubmitting,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: AppStrings.vehicleChassisLabel,
              hintText: AppStrings.vehicleChassisHint,
              prefixIcon: Icon(Icons.confirmation_number_outlined),
            ),
            validator: VehicleRegistrationValidator.validateChassis,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.vehiclePhotoOptionalNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              OutlinedButton(
                onPressed: isSubmitting ? null : _resetForm,
                child: const Text(AppStrings.vehicleClearFormButton),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  key: const Key('vehicle_submit_button'),
                  onPressed: isSubmitting ? null : _submit,
                  child: isSubmitting
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 10),
                            Text(AppStrings.vehicleSubmittingButton),
                          ],
                        )
                      : const Text(AppStrings.vehicleSubmitButton),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
