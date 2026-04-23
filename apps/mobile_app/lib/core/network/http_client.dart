import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class HttpClient {
  Future<Map<String, dynamic>> uploadImageForPrediction(String filePath) async {
    final uri = Uri.parse(ApiConfig.predictEndpoint);
    
    try {
      final request = http.MultipartRequest('POST', uri);
      
      // Attach the file
      final file = await http.MultipartFile.fromPath('file', filePath);
      request.files.add(file);
      
      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
