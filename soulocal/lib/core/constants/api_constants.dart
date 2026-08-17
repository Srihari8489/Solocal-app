class ApiConstants {
  // Live SPanel Backend Server
  static String baseUrl = 'https://saolocal.srivagroups.in/api';
  // static String baseUrl = 'https://saolocal.srivagroups.in/api';

  static String get registerTokenUrl => '$baseUrl/notifications/register-token';
  static String get ordersUrl => '$baseUrl/orders';
  static String orderStatusUrl(String orderId) => '$baseUrl/orders/$orderId/status';
  static String orderDetailsUrl(String orderId) => '$baseUrl/orders/$orderId';

  // Method to allow updating backend URL dynamically in Settings/Demo area if needed
  static void setBaseUrl(String newUrl) {
    if (newUrl.endsWith('/')) {
      baseUrl = '${newUrl}api';
    } else if (newUrl.endsWith('/api')) {
      baseUrl = newUrl;
    } else {
      baseUrl = '$newUrl/api';
    }
  }
}
