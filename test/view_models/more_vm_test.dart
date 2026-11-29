import 'package:farabi_booking_app/app_di.dart';
import 'package:farabi_booking_app/data/auth_session.dart';
import 'package:farabi_booking_app/data/base/app_base_model.dart';
import 'package:farabi_booking_app/data/models/auth/patient_data_model.dart';
import 'package:farabi_booking_app/data/models/booking/booking_models.dart';
import 'package:farabi_booking_app/data/network/api_response_model.dart';
import 'package:farabi_booking_app/repos/auth/profile_repo.dart';
import 'package:farabi_booking_app/repos/booking/bookings_repo.dart';
import 'package:farabi_booking_app/screens/tabs/more/more_vm.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

const _patient = PatientDataModel(id: 1, firstName: 'Test', lastName: 'User');

class _FakeBookingsRepo implements BookingsRepo {
  int calls = 0;

  @override
  Future<ApiResponseModel<List<BookingDataModel>>> bookings({
    int? status,
  }) async {
    calls++;
    return const ApiResponseModel(success: true, data: []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileRepo implements ProfileRepo {
  int calls = 0;

  @override
  Future<ApiResponseModel<PatientDataModel>> fetchMe() async {
    calls++;
    return const ApiResponseModel(success: true, data: _patient);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthSession session;
  late _FakeBookingsRepo bookings;
  late _FakeProfileRepo profile;

  setUp(() async {
    await AppDi.reset();
    session = AuthSession(FakeLocalData());
    await session.restore();
    bookings = _FakeBookingsRepo();
    profile = _FakeProfileRepo();
    AppDi.locator
      ..registerSingleton<AuthSession>(session)
      ..registerSingleton<AppBaseModel>(AppBaseModel())
      ..registerSingleton<BookingsRepo>(bookings)
      ..registerSingleton<ProfileRepo>(profile);
  });

  tearDown(() => AppDi.reset());

  test('a tab built for a guest follows a sign-in made above it', () async {
    final vm = MoreVm();
    await vm.onInit();
    expect(vm.isLoggedIn, isFalse);
    var rebuilds = 0;
    vm.addListener(() => rebuilds++);

    await session.setToken('tok');
    session.setPatient(_patient);
    await pumpEventQueue();

    expect(rebuilds, greaterThan(0));
    expect(vm.isLoggedIn, isTrue);
    expect(vm.displayName, isNotEmpty);
    expect(bookings.calls, 1);
    // sign-in brings the patient itself
    expect(profile.calls, 0);
  });

  test('fetches the profile when signed in without one', () async {
    await session.setToken('tok');
    final vm = MoreVm();

    await vm.onInit();

    expect(profile.calls, 1);
    expect(vm.displayName, isNotEmpty);
  });

  test('signing out returns the card to guest and stops listening', () async {
    await session.setToken('tok');
    session.setPatient(_patient);
    final vm = MoreVm();
    await vm.onInit();

    await session.clear();
    await pumpEventQueue();
    expect(vm.isLoggedIn, isFalse);
    expect(vm.bookedCount, 0);

    vm.dispose();
    // would throw if the disposed view model were still listening
    await session.setToken('other');
  });
}
