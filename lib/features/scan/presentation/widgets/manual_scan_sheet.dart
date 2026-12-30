import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';

/// Membuka bottom sheet / dialog input manual plat nomor atau kode token.
Future<void> showManualScanSheet(
  BuildContext context, {
  Future<void> Function(String codeOrPlate)? onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ManualScanSheet(onSubmit: onSubmit),
      ),
    ),
  );
}

/// Panel input kode/plat manual sebagai fallback kamera web atau QR rusak.
class ManualScanSheet extends StatefulWidget {
  const ManualScanSheet({
    this.onSubmit,
    super.key,
  });

  final Future<void> Function(String codeOrPlate)? onSubmit;

  @override
  State<ManualScanSheet> createState() => _ManualScanSheetState();
}

class _ManualScanSheetState extends State<ManualScanSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validateInput(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return AppStrings.scanManualErrRequired;
    if (value.length < 4) return AppStrings.scanManualErrTooShort;
    return null;
  }

  String _normalize(String raw) {
    final trimmed = raw.trim();
    if (!trimmed.contains('-') && PlateUtils.isValid(trimmed)) {
      return PlateUtils.normalize(trimmed);
    }
    if (RegExp(r'^[0-9a-fA-F]{32,}$').hasMatch(trimmed)) {
      return trimmed.toLowerCase();
    }
    return trimmed.toUpperCase();
  }

  Future<void> _handleSubmit() async {
    final callback = widget.onSubmit;
    if (callback == null || _submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      await callback(_normalize(_controller.text));
      if (!mounted) return;
      Navigator.of(context).pop();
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
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      canPop: !_submitting,
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg + bottomInset,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: qp.cardBorder,
                      borderRadius: AppRadius.pillAll,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.scanManualTitle,
                  style: AppTypography.title.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.scanManualSubtitle,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_errorMessage != null) ...<Widget>[
                  AppCalloutBanner(
                    tone: AppCalloutTone.danger,
                    message: _errorMessage!,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppTextField(
                  label: AppStrings.scanManualFieldLabel,
                  hintText: AppStrings.scanManualFieldHint,
                  isRequired: true,
                  enabled: !_submitting,
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  validator: _validateInput,
                  onFieldSubmitted: (_) => _handleSubmit(),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: AppStrings.scanManualSubmitCta,
                  isLoading: _submitting,
                  onPressed: widget.onSubmit == null ? null : _handleSubmit,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: AppStrings.qrCancelCta,
                  variant: AppButtonVariant.neutral,
                  onPressed:
                      _submitting ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
