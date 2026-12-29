import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../qr_view_data.dart';

/// Kartu galeri dan manajemen foto barang bawaan (opsional, maks. 5) pada Detail Motor.
class BelongingPhotosCard extends StatelessWidget {
  const BelongingPhotosCard({
    required this.photos,
    this.isBusy = false,
    this.onAddPhoto,
    this.onDeletePhoto,
    super.key,
  });

  static const int maxPhotos = 5;

  final List<BelongingPhotoViewItem> photos;
  final bool isBusy;
  final Future<void> Function(BelongingPhotoPickSource source)? onAddPhoto;
  final Future<void> Function(BelongingPhotoViewItem photo)? onDeletePhoto;

  Future<void> _confirmDelete(
    BuildContext context,
    BelongingPhotoViewItem photo,
  ) async {
    final handler = onDeletePhoto;
    if (handler == null || isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final qp = dialogContext.qpColors;
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    AppStrings.belongingsDeleteDialogTitle,
                    textAlign: TextAlign.center,
                    style: AppTypography.title.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    AppStrings.belongingsDeleteDialogMessage,
                    textAlign: TextAlign.center,
                    style: AppTypography.small.copyWith(
                      color: qp.secondaryText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: AppStrings.belongingsDeleteConfirmCta,
                    variant: AppButtonVariant.danger,
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: AppStrings.qrCancelCta,
                    variant: AppButtonVariant.neutral,
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirmed == true) {
      await handler(photo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final limitReached = photos.length >= maxPhotos;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppStrings.belongingsCardTitle,
                      style: AppTypography.subtitle.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.belongingsCardSubtitle,
                      style: AppTypography.caption.copyWith(
                        color: qp.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: limitReached ? qp.warningContainer : qp.primarySoft,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  '${photos.length}/$maxPhotos',
                  style: AppTypography.caption.copyWith(
                    color: limitReached ? qp.warning : AppColors.primary500,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (onAddPhoto != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            if (limitReached)
              const AppCalloutBanner(
                tone: AppCalloutTone.info,
                message: AppStrings.vehiclePhotosLimitReached,
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  OutlinedButton.icon(
                    key: const Key('belongings_add_gallery_button'),
                    onPressed: isBusy
                        ? null
                        : () => onAddPhoto!(BelongingPhotoPickSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text(AppStrings.belongingsAddGalleryCta),
                  ),
                  if (!kIsWeb)
                    OutlinedButton.icon(
                      key: const Key('belongings_add_camera_button'),
                      onPressed: isBusy
                          ? null
                          : () => onAddPhoto!(BelongingPhotoPickSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: const Text(AppStrings.belongingsAddCameraCta),
                    ),
                ],
              ),
          ],
          if (isBusy) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            const LinearProgressIndicator(minHeight: 2),
          ],
          const SizedBox(height: AppSpacing.md),
          if (photos.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: qp.subtleSurface,
                borderRadius: AppRadius.mdAll,
                border: Border.all(color: qp.cardBorder),
              ),
              child: Text(
                AppStrings.belongingsEmptyHint,
                style: AppTypography.small.copyWith(color: qp.secondaryText),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: photos.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 120,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                final photo = photos[index];
                return _PhotoTile(
                  photo: photo,
                  isBusy: isBusy,
                  onDelete: onDeletePhoto == null
                      ? null
                      : () => _confirmDelete(context, photo),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.photo,
    required this.isBusy,
    this.onDelete,
  });

  final BelongingPhotoViewItem photo;
  final bool isBusy;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    final url = photo.signedUrl;

    return Container(
      key: Key('belonging_photo_tile_${photo.id}'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: qp.subtleSurface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: qp.cardBorder),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (url == null || url.isEmpty)
            const _PhotoFallback()
          else
            Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) =>
                  const _PhotoFallback(),
            ),
          if (onDelete != null)
            Positioned(
              top: 4,
              right: 4,
              child: Material(
                color: AppColors.neutral900.withValues(alpha: 0.65),
                shape: const CircleBorder(),
                child: IconButton(
                  key: Key('belonging_photo_delete_${photo.id}'),
                  tooltip: AppStrings.vehiclePhotosRemoveTooltip,
                  constraints:
                      const BoxConstraints.tightFor(width: 32, height: 32),
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  color: AppColors.neutral0,
                  onPressed: isBusy ? null : onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PhotoFallback extends StatelessWidget {
  const _PhotoFallback();

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    return ColoredBox(
      color: qp.subtleSurface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.broken_image_outlined, size: 22, color: qp.mutedText),
              const SizedBox(height: 2),
              Text(
                AppStrings.belongingsImageError,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: qp.mutedText,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
