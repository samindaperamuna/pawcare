import 'api_client.dart';
import 'api_constants.dart';
import '../../models/models.dart';

class VetApi {
  final ApiClient _client;
  VetApi(this._client);

  Future<List<Vet>> getVets({String? specialty}) async {
    final res = await _client.dio.get(ApiConstants.vets,
      queryParameters: specialty != null ? {'specialty': specialty} : null);
    return (res.data['data'] as List).map((j) => Vet.fromJson(j)).toList();
  }

  Future<Vet> getVet(String id) async {
    final res = await _client.dio.get(ApiConstants.vet(id));
    return Vet.fromJson(res.data['data']);
  }

  Future<List<AvailableSlot>> getAvailableSlots(String vetId, DateTime date) async {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}';
    final res = await _client.dio.get(ApiConstants.vetSlots(vetId),
      queryParameters: {'date': dateStr});
    return (res.data['data'] as List).map((j) => AvailableSlot.fromJson(j)).toList();
  }
}
