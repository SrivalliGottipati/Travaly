// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../models/property_model.dart';
//
// class PropertyRepository {
//   final String baseUrl = "https://api.mytravaly.com/public/v1/";
//   final String authToken = "71523fdd8d26f585315b4233e39d9263";
//
//   Future<List<Property>> fetchPopularProperties({
//     required String visitorToken,
//     String? city,
//     String country = "India",
//   }) async {
//     print("🌍 FetchPopularProperties called with visitorToken: $visitorToken");
//
//     final filter = city != null && city.isNotEmpty
//         ? {
//       "searchType": "byCity",
//       "searchTypeInfo": {"country": country, "city": city}
//     }
//         : {
//       "searchType": "byCountry",
//       "searchTypeInfo": {"country": country}
//     };
//
//     final body = {
//       "action": "popularStay",
//       "popularStay": {
//         "limit": 10,
//         "entityType": "Any",
//         "filter": filter,
//         "currency": "INR"
//       }
//     };
//
//     print("📤 Request Body: ${jsonEncode(body)}");
//
//     try {
//       final response = await http.post(
//         Uri.parse(baseUrl),
//         headers: {
//           "authtoken": authToken,
//           "visitorToken": visitorToken, // ✅ Capital T
//           "Content-Type": "application/json"
//         },
//         body: jsonEncode(body),
//       );
//
//       print("📡 Property API Response Code: ${response.statusCode}");
//       print("📩 Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         final Map<String, dynamic> jsonData = jsonDecode(response.body);
//
//         if (jsonData["status"] == true && jsonData["data"] != null) {
//           final List dataList = jsonData["data"];
//           print("✅ Parsed ${dataList.length} properties");
//           return dataList.map((e) => Property.fromJson(e)).toList();
//         } else {
//           throw Exception(jsonData["message"] ?? "No properties found");
//         }
//       } else {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//     } catch (e) {
//       print("❌ PropertyRepository error: $e");
//       throw Exception("Failed to load properties: $e");
//     }
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/property_model.dart';

class PropertyRepository {
  final String baseUrl = "https://api.mytravaly.com/public/v1/";
  final String authToken = "71523fdd8d26f585315b4233e39d9263";

  Future<List<Property>> fetchPopularProperties({
    required String visitorToken,
    String? city,
    String? state,
    String? country = "India",
    String? type,
    String? checkIn,
    String? checkOut,
    int? rooms,
    int? adults,
    int? children,
  }) async {
    print("🌍 FetchPopularProperties called with visitorToken: $visitorToken");

    // 🧭 Determine search type
    Map<String, dynamic> filter = {
      "searchType": "byCountry",
      "searchTypeInfo": {"country": country ?? "India"}
    };

    if (city != null && city.isNotEmpty) {
      filter = {
        "searchType": "byCity",
        "searchTypeInfo": {
          "country": country ?? "India",
          "state": state ?? "",
          "city": city
        }
      };
    }

    // 🧩 Construct request body properly
    final Map<String, dynamic> body = {
      "action": "popularStay",
      "popularStay": {
        "limit": 10,
        "entityType": type ?? "Any", // 👈 Correct field for filtering
        "filter": filter,
        "currency": "INR",
      }
    };

    print("📤 Request Body: ${jsonEncode(body)}");

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          "authtoken": authToken,
          "visitortoken": visitorToken,
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      print("📡 Response Code: ${response.statusCode}");
      print("📩 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);

        if (jsonData["status"] == true && jsonData["data"] != null) {
          final List dataList = jsonData["data"];
          print("✅ Parsed ${dataList.length} properties");
          return dataList.map((e) => Property.fromJson(e)).toList();
        } else {
          throw Exception(jsonData["message"] ?? "No properties found");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ PropertyRepository error: $e");
      throw Exception("Failed to load properties: $e");
    }
  }
}
