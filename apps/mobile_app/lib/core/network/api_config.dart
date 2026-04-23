class ApiConfig {
  // Using Android emulator default IP for localhost. 
  // Change to your laptop's IPv4 address network IP if using a physical device.
  // Example: 'http://192.168.1.100:8000/api/v1'
  static const String baseUrl = 'http://192.168.100.95:8000/api/v1'; 
  static const String predictEndpoint = '$baseUrl/predict';
}
