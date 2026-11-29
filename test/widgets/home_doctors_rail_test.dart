import 'package:farabi_booking_app/data/models/discovery/discovery_models.dart';
import 'package:farabi_booking_app/widgets/home/home_doctors_rail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sizer/sizer.dart';

DoctorDataModel _doctor(int id, {List<String> chips = const []}) =>
    DoctorDataModel(
      id: id,
      names: LocalisedName(name: 'Doctor $id'),
      branches: const [DoctorBranchDataModel(id: 1, name: 'Branch')],
      specialities: [
        for (final chip in chips) DoctorBranchDataModel(id: id, name: chip),
      ],
    );

Future<List<double>> _heights(
  WidgetTester tester,
  List<DoctorDataModel> doctors,
) async {
  await tester.pumpWidget(
    Sizer(
      builder: (_, __, ___) => MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: HomeDoctorsRail(
              doctors: doctors,
              language: 'en',
              onDoctorTap: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  return [
    for (var i = 0; i < doctors.length; i++)
      tester.getSize(find.byType(HomeDoctorCard).at(i)).height,
  ];
}

void main() {
  testWidgets('cards in one row are equally tall, with or without chips',
      (tester) async {
    final heights = await _heights(tester, [
      _doctor(1),
      _doctor(2, chips: ['Dental Examination', 'Teeth Cleaning']),
    ]);

    expect(heights.first, moreOrLessEquals(heights.last, epsilon: 0.5));
  });

  testWidgets('a row without any chips keeps the shorter card', (tester) async {
    final without = await _heights(tester, [_doctor(1), _doctor(2)]);
    final mixed = await _heights(tester, [
      _doctor(1),
      _doctor(2, chips: ['Dental Examination']),
    ]);

    expect(without.first, lessThan(mixed.first));
  });
}
