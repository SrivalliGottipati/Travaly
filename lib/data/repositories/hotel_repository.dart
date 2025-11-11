import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hotel_detail_model.dart';

class HotelRepository {
  final String baseUrl = "https://api.mytravaly.com/public/v1/";
  final String authToken = "71523fdd8d26f585315b4233e39d9263";

  Future<List<HotelDetail>> fetchSearchResults({
    required String visitorToken,
    required String hotelId,
  }) async {
    final body = {
      "action": "getSearchResultListOfHotels",
      "getSearchResultListOfHotels": {
        "searchCriteria": {
          "checkIn": "2026-07-11",
          "checkOut": "2026-07-12",
          "rooms": 1,
          "adults": 2,
          "children": 0,
          "searchType": "hotelIdSearch",
          "searchQuery": [hotelId],
          "accommodation": ["all"],
          "arrayOfExcludedSearchType": ["street"],
          "highPrice": "3000000",
          "lowPrice": "0",
          "limit": 5,
          "preloaderList": [],
          "currency": "INR",
          "rid": 0
        }
      }
    };

    final response = await http.post(
      Uri.parse("${baseUrl}"),
      headers: {
        "authtoken": authToken,
        "visitortoken": visitorToken,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List data = json['data']?['arrayOfHotelList'] ?? [];
      return data.map((e) => HotelDetail.fromJson(e)).toList();
    } else {
      throw Exception("Failed to fetch hotels: ${response.body}");
    }
  }

  // ADD THIS inside HotelRepository class
  Future<HotelDetail?> fetchHotelDetail({
    required String visitorToken,
    required String hotelId,
  }) async {
    final results = await fetchSearchResults(visitorToken: visitorToken, hotelId: hotelId);
    return results.isNotEmpty ? results.first : null;
  }


}
