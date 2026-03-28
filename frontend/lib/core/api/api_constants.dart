class ApiConstants {
  // Change this to your backend URL
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080/api/v1',
  );

  // Auth
  static const String register        = '/auth/register';
  static const String login           = '/auth/login';
  static const String refresh         = '/auth/refresh';
  static const String logout          = '/auth/logout';
  static const String oauth2Authorize = '/auth/oauth2/authorize';

  // Pets
  static const String pets            = '/pets';
  static String pet(String id)        => '/pets/$id';
  static String petWeight(String id)  => '/pets/$id/weight';
  static String weightHistory(String id) => '/pets/$id/weight-history';
  static String vaccines(String petId)   => '/pets/$petId/vaccines';
  static String medicalRecords(String petId) => '/pets/$petId/records';

  // Vets
  static const String vets             = '/vets';
  static String vet(String id)         => '/vets/$id';
  static String vetSlots(String id)    => '/vets/$id/available-slots';

  // Appointments
  static const String appointments     = '/appointments';
  static String appointment(String id) => '/appointments/$id';
  static String cancelAppt(String id)  => '/appointments/$id/cancel';
}
