import 'package:flutter/material.dart';

import '../../data/constants/app_assets.dart';

/// the doctor illustration shown wherever a doctor has no photo (the Figma
/// grey bust on the pink tooth backdrop). it fills whatever box it is given.
class DoctorPlaceholder extends StatelessWidget {
  const DoctorPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Image.asset(
        AppAssets.imageDoctorPlaceholder,
        fit: BoxFit.cover,
        // the face sits about 40% down the picture, so wide, short slots
        // (the list card photo) still show it rather than only the hair
        alignment: const Alignment(0, -0.38),
      ),
    );
  }
}

/// the same illustration cropped into a circle, for the small avatars
class DoctorPlaceholderAvatar extends StatelessWidget {
  const DoctorPlaceholderAvatar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          AppAssets.imageDoctorPlaceholder,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.35),
        ),
      ),
    );
  }
}
