import 'api_client.dart';
import 'api_constants.dart';
import '../../models/models.dart';

class PetApi {
  final ApiClient _client;
  PetApi(this._client);

  Future<List<Pet>> getMyPets() async {
    final res = await _client.dio.get(ApiConstants.pets);
    return (res.data['data'] as List).map((j) => Pet.fromJson(j)).toList();
  }

  Future<Pet> getPet(String id) async {
    final res = await _client.dio.get(ApiConstants.pet(id));
    return Pet.fromJson(res.data['data']);
  }

  Future<Pet> createPet(Map<String, dynamic> data) async {
    final res = await _client.dio.post(ApiConstants.pets, data: data);
    return Pet.fromJson(res.data['data']);
  }

  Future<Pet> updatePet(String id, Map<String, dynamic> data) async {
    final res = await _client.dio.put(ApiConstants.pet(id), data: data);
    return Pet.fromJson(res.data['data']);
  }

  Future<void> deletePet(String id) =>
      _client.dio.delete(ApiConstants.pet(id));

  Future<List<WeightEntry>> getWeightHistory(String petId) async {
    final res = await _client.dio.get(ApiConstants.weightHistory(petId));
    return (res.data['data'] as List).map((j) => WeightEntry.fromJson(j)).toList();
  }

  Future<WeightEntry> addWeight(String petId, double weightKg, String recordedAt) async {
    final res = await _client.dio.post(ApiConstants.petWeight(petId), data: {
      'weightKg': weightKg,
      'recordedAt': recordedAt,
    });
    return WeightEntry.fromJson(res.data['data']);
  }

  Future<List<VaccineRecord>> getVaccines(String petId) async {
    final res = await _client.dio.get(ApiConstants.vaccines(petId));
    return (res.data['data'] as List).map((j) => VaccineRecord.fromJson(j)).toList();
  }
}
