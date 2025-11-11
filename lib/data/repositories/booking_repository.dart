import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/booking_model.dart';

class BookingRepository {
  final String baseUrl = "https://api.mytravaly.com/public/v1/";
  final String authToken = "71523fdd8d26f585315b4233e39d9263";

  Future<Booking> createBooking({
    required String visitorToken,
    required String hotelId,
    required String checkIn,
    required String checkOut,
  }) async {
    final body = {
      "action": "bookHotel",
      "bookHotel": {
        "hotelId": hotelId,
        "checkIn": checkIn,
        "checkOut": checkOut,
        "currency": "INR"
      }
    };

    final response = await http.post(
      Uri.parse("${baseUrl}bookHotel"),
      headers: {
        "authtoken": authToken,
        "visitortoken": visitorToken,
        "Content-Type": "application/json"
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Booking.fromJson(json['data']);
    } else {
      throw Exception("Booking failed: ${response.body}");
    }
  }
}
