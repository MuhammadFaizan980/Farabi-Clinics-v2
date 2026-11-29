import '../../data/base/app_base_vm.dart';
import '../../data/models/discovery/discovery_models.dart';
import '../../repos/discovery/branches_repo.dart';
import '../../repos/discovery/doctors_repo.dart';

class BranchDetailVm extends AppBaseVm {
  BranchDetailVm(this._branchId);

  int _branchId;

  BranchDataModel? _branch;

  /// the branches of this branch's region, in the order the api lists them, so
  /// the arrows on the page can step through them
  List<BranchDataModel> _siblings = const [];

  int? _selectedServiceId;

  /// each service section asks for its doctors only when it is first built, so
  /// a branch with 30 services does not fire 30 requests up front
  final Map<int, Future<List<DoctorDataModel>>> _doctorsByService = {};

  Future<void> onInit() => load();

  Future<void> load() async {
    setBusy(true);
    clearFailure(notify: false);
    _doctorsByService.clear();

    final response = await repo<BranchesRepo>().branchDetail(_branchId);

    setBusy(false);
    if (!response.success || response.data == null) {
      captureFailure(response);
      return;
    }
    _branch = response.data;
    notifyListeners();
    await _loadSiblings();
  }

  Future<void> _loadSiblings() async {
    final regionId = _branch?.region?.id;
    if (regionId == null) {
      _siblings = const [];
      return;
    }
    if (_siblings.any((b) => b.id == _branchId)) return;

    final response = await repo<BranchesRepo>().branches(regionId: regionId);
    _siblings = response.success ? (response.data ?? const []) : const [];
    notifyListeners();
  }

  /// moves to the previous (-1) or next (+1) branch of the region, wrapping
  /// round at either end
  Future<void> step(int delta) async {
    if (_siblings.length < 2) return;
    final current = _siblings.indexWhere((b) => b.id == _branchId);
    if (current < 0) return;
    final next = (current + delta) % _siblings.length;
    _branchId = _siblings[(next + _siblings.length) % _siblings.length].id;
    await load();
  }

  Future<void> refresh() => load();

  /// the tapped tile of the "Choose Speciality" rail
  void selectService(int serviceId) {
    if (selectedService?.id == serviceId) return;
    _selectedServiceId = serviceId;
    notifyListeners();
  }

  /// doctors who offer [serviceId] at this branch
  Future<List<DoctorDataModel>> doctorsFor(int serviceId) =>
      _doctorsByService.putIfAbsent(serviceId, () async {
        final response = await repo<DoctorsRepo>().doctors(
          branchId: _branchId,
          serviceId: serviceId,
        );
        return response.data?.items ?? const <DoctorDataModel>[];
      });

  /// getters/setters below this line...

  BranchDataModel? get branch => _branch;

  /// the tapped service while this branch offers it, else the branch's first,
  /// so a tile is always selected, as in the frame
  ServiceDataModel? get selectedService {
    final services = _branch?.services ?? const <ServiceDataModel>[];
    for (final service in services) {
      if (service.id == _selectedServiceId) return service;
    }
    return services.isEmpty ? null : services.first;
  }

  bool get canStep => _siblings.length > 1;

  /// 1-based place of this branch among the region's branches
  int get position {
    final i = _siblings.indexWhere((b) => b.id == _branchId);
    return i < 0 ? 1 : i + 1;
  }

  int get total => _siblings.length;
}
