import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/api/appointment_api.dart';
import '../models/models.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentApi _api;
  List<Appointment> _appointments = [];
  bool    _loading = false;
  bool    _booking = false;
  String? _error;

  AppointmentProvider(this._api);

  List<Appointment> get appointments => _appointments;
  bool    get loading  => _loading;
  bool    get booking  => _booking;
  String? get error    => _error;

  List<Appointment> get upcoming =>
      _appointments.where((a) => a.isUpcoming).toList();

  Future<void> loadAppointments() async {
    _loading = true; _error = null; notifyListeners();
    try {
      _appointments = await _api.getMyAppointments();
    } on DioException catch (e) {
      _error = e.response?.data['error'] as String? ?? 'Failed to load appointments';
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<Appointment?> book({
    required String petId,
    required String vetId,
    required String scheduledAt,
    String? reason,
  }) async {
    _booking = true; _error = null; notifyListeners();
    try {
      final appt = await _api.book(
        petId: petId, vetId: vetId,
        scheduledAt: scheduledAt, reason: reason,
      );
      _appointments.insert(0, appt);
      notifyListeners();
      return appt;
    } on DioException catch (e) {
      _error = e.response?.data['error'] as String? ?? 'Booking failed';
      notifyListeners();
      return null;
    } finally {
      _booking = false; notifyListeners();
    }
  }

  Future<bool> cancel(String id) async {
    try {
      final updated = await _api.cancel(id);
      final idx = _appointments.indexWhere((a) => a.id == id);
      if (idx != -1) _appointments[idx] = updated;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
