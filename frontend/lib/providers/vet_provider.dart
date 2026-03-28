import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/api/vet_api.dart';
import '../models/models.dart';

class VetProvider extends ChangeNotifier {
  final VetApi _api;
  List<Vet>           _vets    = [];
  List<AvailableSlot> _slots   = [];
  bool                _loading = false;
  bool                _loadingSlots = false;
  String?             _error;
  String?             _filter;

  VetProvider(this._api);

  List<Vet>           get vets         => _vets;
  List<AvailableSlot> get slots        => _slots;
  bool                get loading      => _loading;
  bool                get loadingSlots => _loadingSlots;
  String?             get error        => _error;
  String?             get filter       => _filter;

  Future<void> loadVets({String? specialty}) async {
    _loading = true; _error = null; notifyListeners();
    try {
      _vets   = await _api.getVets(specialty: specialty);
      _filter = specialty;
    } on DioException catch (e) {
      _error = e.response?.data['error'] as String? ?? 'Failed to load vets';
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> loadSlots(String vetId, DateTime date) async {
    _loadingSlots = true; _slots = []; notifyListeners();
    try {
      _slots = await _api.getAvailableSlots(vetId, date);
    } catch (_) {
      _slots = [];
    } finally {
      _loadingSlots = false; notifyListeners();
    }
  }
}
