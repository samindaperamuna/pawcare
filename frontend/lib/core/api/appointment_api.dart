import 'api_client.dart';
import 'api_constants.dart';
import '../../models/models.dart';

class AppointmentApi {
  final ApiClient _client;
  AppointmentApi(this._client);

  Future<List<Appointment>> getMyAppointments() async {
    final res = await _client.dio.get(ApiConstants.appointments);
    return (res.data['data'] as List).map((j) => Appointment.fromJson(j)).toList();
  }

  Future<Appointment> book({
    required String petId,
    required String vetId,
    required String scheduledAt,
    String? reason,
  }) async {
    final res = await _client.dio.post(ApiConstants.appointments, data: {
      'petId':       petId,
      'vetId':       vetId,
      'scheduledAt': scheduledAt,
      if (reason != null) 'reason': reason,
    });
    return Appointment.fromJson(res.data['data']);
  }

  Future<Appointment> cancel(String id) async {
    final res = await _client.dio.patch(ApiConstants.cancelAppt(id));
    return Appointment.fromJson(res.data['data']);
  }
}
