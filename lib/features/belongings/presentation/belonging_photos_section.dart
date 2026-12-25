import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/utils/responsive.dart';
import '../domain/belonging_image_service.dart';
import '../domain/belonging_photo.dart';
import 'belonging_photos_controller.dart';
import 'widgets/belonging_error_widgets.dart';
import 'widgets/belonging_photo_tile.dart';

/// Bagian reusable foto barang bawaan (opsional, maks 5) untuk detail motor.
class BelongingPhotosSection extends ConsumerStatefulWidget {
  const BelongingPhotosSection({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  ConsumerState<BelongingPhotosSection> createState() =>
      _BelongingPhotosSectionState();
}

class _BelongingPhotosSectionState
    extends ConsumerState<BelongingPhotosSection> {
  bool _isUploading = false;
  String? _actionError;

  Future<void> _handlePick(BelongingImageSource source) async {
    setState(() {
      _isUploading = true;
      _actionError = null;
    });

    final result = await ref
        .read(belongingPhotosControllerProvider(widget.vehicleId).notifier)
        .pickAndUpload(source);

    if (!mounted) return;

    setState(() {
      _isUploading = false;
      _actionError = result.failure?.message;
    });

    if (result.uploaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.belongingUploadSuccess)),
      );
    }
  }

  Future<void> _handleDelete(BelongingPhoto photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text(AppStrings.belongingDeleteDialogTitle),
          content: const Text(AppStrings.belongingDeleteDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(AppStrings.vehicleCancelButton),
            ),
            FilledButton(
              key: const Key('belonging_delete_confirm_button'),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(AppStrings.vehicleDeleteConfirmButton),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    final failure = await ref
        .read(belongingPhotosControllerProvider(widget.vehicleId).notifier)
        .deletePhoto(photo);

    if (!mounted) return;

    if (failure != null) {
      setState(() => _actionError = failure.message);
      return;
    }

    setState(() => _actionError = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.belongingDeleteSuccess)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final photosAsync = ref.watch(
      belongingPhotosControllerProvider(widget.vehicleId),
    );
    final photos = photosAsync.value ?? const <BelongingPhoto>[];
    final isFull = photos.length >= BelongingConstraints.maxPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                AppStrings.belongingSectionTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '${photos.length} / ${BelongingConstraints.maxPhotos}${AppStrings.belongingCountSuffix}',
              key: const Key('belonging_photo_counter'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: isFull ? scheme.error : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          AppStrings.belongingSectionSubtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (kIsWeb) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            AppStrings.belongingWebCameraFallback,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (_actionError != null) ...<Widget>[
          BelongingErrorBanner(message: _actionError!),
          const SizedBox(height: 12),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: <Widget>[
            OutlinedButton.icon(
              key: const Key('belonging_camera_button'),
              onPressed: (_isUploading || isFull)
                  ? null
                  : () => _handlePick(BelongingImageSource.camera),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text(AppStrings.belongingCameraButton),
            ),
            FilledButton.tonalIcon(
              key: const Key('belonging_gallery_button'),
              onPressed: (_isUploading || isFull)
                  ? null
                  : () => _handlePick(BelongingImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text(AppStrings.belongingGalleryButton),
            ),
          ],
        ),
        if (_isUploading) ...<Widget>[
          const SizedBox(height: 12),
          const Row(
            children: <Widget>[
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 8),
              Text(AppStrings.belongingUploadingLabel),
            ],
          ),
        ] else if (isFull) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            AppStrings.belongingMaxReachedNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 16),
        photosAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, _) => BelongingErrorState(
            message: error is AppFailure
                ? error.message
                : const UnknownFailure().message,
            onRetry: () => ref
                .read(
                  belongingPhotosControllerProvider(widget.vehicleId).notifier,
                )
                .refresh(),
          ),
          data: (items) {
            if (items.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Text(
                  AppStrings.belongingEmptyMessage,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }

            final crossAxisCount = context.isMobile ? 2 : 4;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final photo = items[index];
                return BelongingPhotoTile(
                  photo: photo,
                  isBusy: _isUploading,
                  onDelete: () => _handleDelete(photo),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
