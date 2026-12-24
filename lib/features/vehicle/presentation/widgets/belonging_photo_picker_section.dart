import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../vehicle_form_data.dart';

/// Bagian pemilihan foto barang bawaan opsional (0 sampai 5 foto).
class BelongingPhotoPickerSection extends StatelessWidget {
  const BelongingPhotoPickerSection({
    required this.photos,
    this.enabled = true,
    this.isPicking = false,
    this.onAddPhoto,
    this.onRemovePhoto,
    super.key,
  });

  final List<BelongingPhotoDraft> photos;
  final bool enabled;
  final bool isPicking;
  final VoidCallback? onAddPhoto;
  final ValueChanged<String>? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isFull = photos.length >= VehicleValidators.maxPhotos;
    final canAdd = enabled && !isPicking && onAddPhoto != null && !isFull;
    final statusPrefix = photos.isEmpty
        ? AppStrings.vehiclePhotosOptionalPrefix
        : AppStrings.vehiclePhotosAttachedPrefix;
    final counterLabel =
        '$statusPrefix · ${photos.length}/${VehicleValidators.maxPhotos}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            Text(
              AppStrings.vehiclePhotosLabel,
              style: AppTypography.fieldLabel.copyWith(
                color: qp.secondaryText,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: photos.isEmpty ? qp.subtleSurface : qp.successContainer,
                borderRadius: AppRadius.pillAll,
              ),
              child: Text(
                counterLabel,
                style: AppTypography.caption.copyWith(
                  color: photos.isEmpty ? qp.secondaryText : qp.success,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          button: true,
          enabled: canAdd,
          label: isFull
              ? AppStrings.vehiclePhotosLimitReached
              : AppStrings.vehiclePhotosAddTitle,
          child: Material(
            color: canAdd ? qp.subtleSurface : qp.disabledBg.withValues(alpha: 0.35),
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.mdAll,
              side: BorderSide(
                color: canAdd ? theme.colorScheme.outline : qp.cardBorder,
                width: 1.2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: canAdd ? onAddPhoto : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 88),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (isPicking)
                        const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      else
                        Icon(
                          isFull
                              ? Icons.check_circle_outline
                              : Icons.add_a_photo_outlined,
                          size: 24,
                          color: isFull
                              ? qp.success
                              : (canAdd
                                  ? theme.colorScheme.primary
                                  : qp.mutedText),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        isFull
                            ? AppStrings.vehiclePhotosLimitReached
                            : AppStrings.vehiclePhotosAddTitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.fieldLabel.copyWith(
                          color: canAdd || isFull
                              ? theme.colorScheme.onSurface
                              : qp.mutedText,
                        ),
                      ),
                      if (!isFull) ...<Widget>[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppStrings.vehiclePhotosAddSubtitle,
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            color: qp.mutedText,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (photos.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < photos.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            _AttachedPhotoRow(
              photo: photos[i],
              enabled: enabled && onRemovePhoto != null,
              onRemove: () => onRemovePhoto?.call(photos[i].id),
            ),
          ],
        ],
      ],
    );
  }
}

class _AttachedPhotoRow extends StatelessWidget {
  const _AttachedPhotoRow({
    required this.photo,
    required this.enabled,
    required this.onRemove,
  });

  final BelongingPhotoDraft photo;
  final bool enabled;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: qp.cardBorder),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.photo_outlined, size: 20, color: qp.secondaryText),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  photo.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.small.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (photo.sizeLabel != null &&
                    photo.sizeLabel!.isNotEmpty)
                  Text(
                    photo.sizeLabel!,
                    style: AppTypography.caption.copyWith(
                      color: qp.mutedText,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            tooltip: AppStrings.vehiclePhotosRemoveTooltip,
            onPressed: enabled ? onRemove : null,
            icon: Icon(
              Icons.close,
              size: 18,
              color: enabled ? qp.danger : qp.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
