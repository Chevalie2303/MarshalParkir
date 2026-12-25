import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/responsive.dart';
import 'belonging_photos_section.dart';

/// Layar mandiri untuk mengelola foto barang bawaan satu kendaraan.
class BelongingPhotosScreen extends StatelessWidget {
  const BelongingPhotosScreen({
    super.key,
    required this.vehicleId,
    required this.plateNumber,
  });

  final String vehicleId;
  final String plateNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${AppStrings.belongingScreenTitlePrefix}$plateNumber'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.isMobile ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: BelongingPhotosSection(vehicleId: vehicleId),
            ),
          ),
        ),
      ),
    );
  }
}
