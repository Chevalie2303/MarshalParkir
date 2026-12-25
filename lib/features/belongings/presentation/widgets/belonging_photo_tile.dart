import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../domain/belonging_photo.dart';

/// Tile thumbnail satu foto barang bawaan dengan tombol hapus.
class BelongingPhotoTile extends StatelessWidget {
  const BelongingPhotoTile({
    super.key,
    required this.photo,
    required this.onDelete,
    this.isBusy = false,
  });

  final BelongingPhoto photo;
  final VoidCallback onDelete;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final url = photo.signedUrl;

    return Card(
      key: Key('belonging_photo_${photo.id}'),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (url == null || url.isEmpty)
            const _ImageFallback()
          else
            Image.network(
              url,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
              errorBuilder: (context, error, stackTrace) =>
                  const _ImageFallback(),
            ),
          Positioned(
            top: 6,
            right: 6,
            child: Material(
              color: scheme.scrim.withValues(alpha: 0.65),
              shape: const CircleBorder(),
              child: IconButton(
                key: Key('belonging_delete_${photo.id}'),
                tooltip: AppStrings.belongingDeleteTooltip,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 34,
                ),
                padding: EdgeInsets.zero,
                iconSize: 18,
                color: Colors.white,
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

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant),
            const SizedBox(height: 4),
            Text(
              AppStrings.belongingImageLoadError,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
