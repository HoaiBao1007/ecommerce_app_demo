class ApiConstants {
  static const String _hostIp = '192.168.110.109'; // Hoặc IP LAN
  static const String userBaseUrl = 'http://$_hostIp:8080/user';
  static const String productBaseUrl = 'http://$_hostIp:8081/api/v1';
  static const String imageBaseUrl = 'http://$_hostIp:8081'; // Giữ lại nếu dùng

  static const String registerEndpoint = '/users/register';
  static const String loginEndpoint = '/auth/signin';
  static const String productsEndpoint = '/products';
  static const String productDetailEndpoint = '/products/';
  static const String categoriesEndpoint = '/categories';
}