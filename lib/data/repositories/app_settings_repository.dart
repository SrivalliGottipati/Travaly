import 'dart:convert';
import 'package:http/http.dart' as http;

class AppSettingsRepository {
  final String baseUrl = "https://api.mytravaly.com/public/v1/";
  final String authToken = "71523fdd8d26f585315b4233e39d9263";

  Future<Map<String, dynamic>> fetchAppSettings() async {
    final response = await http.post(
      Uri.parse("${baseUrl}appSetting/"),
      headers: {
        "authtoken": authToken,
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);
      return jsonData["data"];
    } else {
      throw Exception("Failed to load app settings");
    }
  }
}
