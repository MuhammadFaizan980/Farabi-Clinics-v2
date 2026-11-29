import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/constants/app_assets.dart';
import '../../data/models/discovery/discovery_models.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import '../../utils/extensions/responsive_extensions.dart';
import '../common/doctor_placeholder.dart';

/// "Available Doctors": 220 x 292 cards (radius 20, 1px border). photo area on
/// top, then name (17 / 26), branch line with the pin (15 / 26) and a row of
/// specialty chips (34 tall, pill, 6 / 8 padding, 8 gap).
class HomeDoctorsRail extends StatelessWidget {
  const HomeDoctorsRail({
    super.key,
    required this.doctors,
    required this.language,
    required this.onDoctorTap,
  });

  final List<DoctorDataModel> doctors;
  final String language;
  final ValueChanged<DoctorDataModel> onDoctorTap;

  @override
  Widget build(BuildContext context) {
    // every card in the row is the same height. a doctor with no specialities
    // beside ones who have them gets a taller photo in place of the chips row,
    // so no card has a blank strip inside it or a gap under it
    final railHasChips = doctors.any((d) => _chipLabels(d).isNotEmpty);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.symmetric(horizontal: 20.rw),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < doctors.length; i++) ...[
            if (i > 0) SizedBox(width: 12.rw),
            HomeDoctorCard(
              doctor: doctors[i],
              language: language,
              fillsChipRow: railHasChips && _chipLabels(doctors[i]).isEmpty,
              onTap: () => onDoctorTap(doctors[i]),
            ),
          ],
        ],
      ),
    );
  }
}

List<String> _chipLabels(DoctorDataModel doctor) => doctor.specialities
    .map((s) => s.name)
    .whereType<String>()
    .where((name) => name.isNotEmpty)
    .toList(growable: false);

class HomeDoctorCard extends StatelessWidget {
  const HomeDoctorCard({
    super.key,
    required this.doctor,
    required this.language,
    required this.onTap,
    this.fillsChipRow = false,
  });

  /// no chips of its own, in a row where others have them: the photo takes
  /// their place
  final bool fillsChipRow;

  final DoctorDataModel doctor;
  final String language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final branch = doctor.primaryBranch?.name;
    final specialities = _chipLabels(doctor);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220.rw,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              // 45: the 11 gap, 34 chips and 12 below them, less the 12 a
              // card without chips already ends with
              height: 171.rh + (fillsChipRow ? 45.rh : 0),
              child: ClipRRect(
                borderRadius: BorderRadiusDirectional.only(
                  topStart: Radius.circular(19.r),
                  topEnd: Radius.circular(19.r),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFE9EA), AppColors.white],
                        ),
                      ),
                    ),
                    if ((doctor.image ?? '').isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: doctor.image!,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorWidget: (_, __, ___) => const _PhotoPlaceholder(),
                      )
                    else
                      const _PhotoPlaceholder(),
                    if (doctor.ratingCount > 0)
                      PositionedDirectional(
                        top: 14.rh,
                        end: 12.rw,
                        child: _RatingBadge(rating: doctor.ratingAverage),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 14.rw, end: 14.rw),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.names.display(language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.ink,
                    ),
                  ),
                  if (branch != null) SizedBox(height: 4.rh),
                  if (branch != null)
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppAssets.iconLocationPin,
                          width: 18.rw,
                          height: 18.rw,
                        ),
                        SizedBox(width: 6.rw),
                        Expanded(
                          child: Text(
                            branch,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardSubtitle.copyWith(
                              color: AppColors.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (specialities.isEmpty) SizedBox(height: 12.rh),
            if (specialities.isNotEmpty) ...[
              SizedBox(height: 11.rh),
              SizedBox(
                height: 34.rh,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsetsDirectional.symmetric(horizontal: 14.rw),
                  itemCount: specialities.length,
                  separatorBuilder: (_, __) => SizedBox(width: 8.rw),
                  itemBuilder: (context, i) => _Chip(label: specialities[i]),
                ),
              ),
              SizedBox(height: 12.rh),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) => const DoctorPlaceholder();
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final num rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: 8.rw,
        vertical: 3.rh,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 12.rw, color: AppColors.warning),
          SizedBox(width: 3.rw),
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.chip.copyWith(
              color: AppColors.ink,
              fontSize: 12.rf,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: 8.rw,
        vertical: 6.rh,
      ),
      decoration: BoxDecoration(
        color: AppColors.chipFill,
        borderRadius: BorderRadius.circular(100.r),
        border: Border.all(color: AppColors.chipFill, width: 1),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: AppTextStyles.chip.copyWith(color: AppColors.ink),
      ),
    );
  }
}
