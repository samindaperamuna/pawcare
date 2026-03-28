import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/api/pet_api.dart';
import '../models/models.dart';

class PetProvider extends ChangeNotifier {
  final PetApi _api;
  List<Pet>  _pets    = [];
  bool       _loading = false;
  String?    _error;

  PetProvider(this._api);

  List<Pet> get pets    => _pets;
  bool      get loading => _loading;
  String?   get error   => _error;
  bool      get hasPets => _pets.isNotEmpty;

  Future<void> loadPets() async {
    _loading = true; _error = null; notifyListeners();
    try {
      _pets = await _api.getMyPets();
      // Load vaccines for each pet
      for (final pet in _pets) {
        try {
          pet.vaccines = await _api.getVaccines(pet.id);
        } catch (_) {}
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] as String? ?? 'Failed to load pets';
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> loadWeightHistory(Pet pet) async {
    try {
      pet.weightHistory = await _api.getWeightHistory(pet.id);
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> deletePet(String id) async {
    try {
      await _api.deletePet(id);
      _pets.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void refresh() => loadPets();
}
