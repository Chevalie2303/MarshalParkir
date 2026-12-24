import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/widgets.dart';
import 'vehicle_form_data.dart';
import 'widgets/belonging_photo_picker_section.dart';
import 'widgets/plate_preview_card.dart';

/// Layar pendaftaran motor baru dengan pratinjau plat dan foto barang opsional.
class VehicleRegistrationScreen extends StatefulWidget {
  const VehicleRegistrationScreen({
    this.isLoading = false,
    this.errorMessage,
    this.plateErrorText,
    this.chassisErrorText,
    this.initialPhotos = const <BelongingPhotoDraft>[],
    this.onPickPhoto,
    this.onSubmit,
    this.onBack,
    super.key,
  });

  final bool isLoading;
  final String? errorMessage;
  final String? plateErrorText;
  final String? chassisErrorText;
  final List<BelongingPhotoDraft> initialPhotos;
  final Future<BelongingPhotoDraft?> Function()? onPickPhoto;
  final ValueChanged<VehicleRegistrationFormData>? onSubmit;
  final VoidCallback? onBack;

  @override
  State<VehicleRegistrationScreen> createState() =>
      _VehicleRegistrationScreenState();
}

class _VehicleRegistrationScreenState extends State<VehicleRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _stnkNameController = TextEditingController();
  final TextEditingController _chassisController = TextEditingController();
  late final List<BelongingPhotoDraft> _photos;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    _photos = List<BelongingPhotoDraft>.of(widget.initialPhotos);
    _plateController.addListener(_onFormChanged);
    _stnkNameController.addListener(_onFormChanged);
    _chassisController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _plateController.dispose();
    _stnkNameController.dispose();
    _chassisController.dispose();
    super.dispose();
  }

  void _onFormChanged() => setState(() {});

  int get _currentStep {
    if (widget.isLoading) return 3;
    final identityReady =
        VehicleValidators.validatePlate(_plateController.text) == null &&
            VehicleValidators.validateStnkName(_stnkNameController.text) ==
                null &&
            VehicleValidators.validateChassis(_chassisController.text) == null;
    if (identityReady || _photos.isNotEmpty) return 2;
    return 1;
  }

  String get _stepLabel {
    switch (_currentStep) {
      case 3:
        return AppStrings.vehicleRegStep3;
      case 2:
        return AppStrings.vehicleRegStep2;
      default:
        return AppStrings.vehicleRegStep1;
    }
  }

  Future<void> _handleAddPhoto() async {
    final picker = widget.onPickPhoto;
    if (picker == null ||
        _pickingPhoto ||
        _photos.length >= VehicleValidators.maxPhotos) {
      return;
    }
    setState(() => _pickingPhoto = true);
    try {
      final result = await picker();
      if (!mounted) return;
      setState(() {
        _pickingPhoto = false;
        if (result != null && _photos.length < VehicleValidators.maxPhotos) {
          _photos.add(result);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _pickingPhoto = false);
    }
  }

  void _handleRemovePhoto(String id) {
    setState(() => _photos.removeWhere((item) => item.id == id));
  }

  void _handleSubmit() {
    if (widget.isLoading || widget.onSubmit == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    widget.onSubmit!(
      VehicleRegistrationFormData(
        plateNumber: PlateUtils.normalize(_plateController.text),
        stnkName: _stnkNameController.text.trim(),
        chassisNumber: ChassisUtils.normalize(_chassisController.text),
        photos: List<BelongingPhotoDraft>.unmodifiable(_photos),
      ),
    );
  }

  Widget _buildFormFields() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.errorMessage != null &&
              widget.errorMessage!.isNotEmpty) ...<Widget>[
            AppCalloutBanner(
              tone: AppCalloutTone.danger,
              message: widget.errorMessage!,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          AppTextField(
            label: AppStrings.vehiclePlateLabel,
            hintText: AppStrings.vehiclePlateHint,
            helperText: AppStrings.vehiclePlateHelper,
            errorText: widget.plateErrorText,
            isRequired: true,
            enabled: !widget.isLoading,
            controller: _plateController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            validator: VehicleValidators.validatePlate,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: AppStrings.vehicleStnkNameLabel,
            hintText: AppStrings.vehicleStnkNameHint,
            isRequired: true,
            enabled: !widget.isLoading,
            controller: _stnkNameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: VehicleValidators.validateStnkName,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: AppStrings.vehicleChassisLabel,
            hintText: AppStrings.vehicleChassisHint,
            helperText: AppStrings.vehicleChassisHelper,
            errorText: widget.chassisErrorText,
            isRequired: true,
            enabled: !widget.isLoading,
            controller: _chassisController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            validator: VehicleValidators.validateChassis,
          ),
          const SizedBox(height: AppSpacing.lg),
          BelongingPhotoPickerSection(
            photos: _photos,
            enabled: !widget.isLoading,
            isPicking: _pickingPhoto,
            onAddPhoto: widget.onPickPhoto == null ? null : _handleAddPhoto,
            onRemovePhoto: _handleRemovePhoto,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: AppStrings.vehicleRegSubmitCta,
            isLoading: widget.isLoading,
            onPressed: widget.onSubmit == null ? null : _handleSubmit,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = RegistrationProgressBar(
      currentStep: _currentStep,
      stepLabel: _stepLabel,
    );
    final preview = PlatePreviewCard(rawPlate: _plateController.text);

    return Scaffold(
      appBar: AppBar(
        leading: widget.onBack == null
            ? null
            : BackButton(onPressed: widget.isLoading ? null : widget.onBack),
        title: const Text(AppStrings.vehicleRegTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: context.isDesktop
              ? AdaptiveContentContainer(
                  maxWidth: 1080,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        flex: 7,
                        child: AppCard(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: _buildFormFields(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            progress,
                            const SizedBox(height: AppSpacing.md),
                            preview,
                            const SizedBox(height: AppSpacing.md),
                            const AppCalloutBanner(
                              tone: AppCalloutTone.info,
                              message: AppStrings.vehicleRegPrivacyHint,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : AdaptiveContentContainer(
                  maxWidth: context.isTablet ? 680 : 600,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      progress,
                      const SizedBox(height: AppSpacing.md),
                      preview,
                      const SizedBox(height: AppSpacing.md),
                      AppCard(child: _buildFormFields()),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
