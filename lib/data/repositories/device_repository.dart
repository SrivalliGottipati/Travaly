import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/device_model.dart';

class DeviceRepository {
  final String baseUrl = "https://api.mytravaly.com/public/v1/";
  final String authToken = "71523fdd8d26f585315b4233e39d9263";

  Future<DeviceRegisterResponse> registerDevice(DeviceRegisterRequest request) async {
    final response = await http.post(
      Uri.parse("${baseUrl}"),
      headers: {"authtoken": authToken, "Content-Type": "application/json"},
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return DeviceRegisterResponse.fromJson(data);
    } else {
      throw Exception("Failed to register device: ${response.body}");
    }
  }
}
