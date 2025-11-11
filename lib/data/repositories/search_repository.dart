import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/search_model.dart';
import '../models/property_model.dart';

class SearchRepository {
  final String baseUrl = "https://api.mytravaly.com/public/v1/";
  final String authToken = "71523fdd8d26f585315b4233e39d9263";

  /// ✅ Fetch Auto-complete Suggestions + Enrich if Hotel
  Future<List<SearchSuggestion>> fetchSearchSuggestions({
    required String visitorToken,
    required String query,
    int limit = 10,
  }) async {
    final body = {
      "action": "searchAutoComplete",
      "searchAutoComplete": {
        "inputText": query,
        "searchType": [
          "byCity",
          "byState",
          "byCountry",
          "byRandom",
          "byPropertyName",
          "byStreet"
        ],
        "limit": limit
      }
    };

    debugPrint("🔍 AUTOCOMPLETE REQUEST: ${jsonEncode(body)}");

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        "authtoken": authToken,
        "visitortoken": visitorToken,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    debugPrint("📥 AUTOCOMPLETE STATUS: ${response.statusCode}");
    debugPrint("📥 AUTOCOMPLETE RAW: ${response.body}");

    if (response.statusCode != 200) return [];

    final decoded = jsonDecode(response.body);
    final data = decoded["data"];
    if (data == null) return [];

    final autoList = data["autoCompleteList"] as Map<String, dynamic>? ?? {};

    List<SearchSuggestion> suggestions = [];

    autoList.forEach((kind, value) {
      if (value?["present"] == true) {
        for (final item in (value["listOfResult"] as List? ?? [])) {
          suggestions.add(SearchSuggestion.fromAutoCompleteJson(kind, item));
        }
      }
    });

    debugPrint("✅ AUTOCOMPLETE PARSED COUNT: ${suggestions.length}");

    /// ✅ NOW ENRICH ONLY HOTEL SUGGESTIONS
    List<SearchSuggestion> enriched = [];

    for (final s in suggestions) {
      if (s.propertyId != null && s.propertyId!.isNotEmpty) {
        enriched.add(await enrichHotelSuggestion(s, visitorToken));
      } else {
        enriched.add(s);
      }
    }

    debugPrint("✅ FINAL SUGGESTION LIST READY (${enriched.length})");
    return enriched;
  }

  /// ✅ Enrich suggestion details (image, rating, price)
  Future<SearchSuggestion> enrichHotelSuggestion(SearchSuggestion suggestion, String visitorToken) async {
    debugPrint("➡️ Enriching hotel: ${suggestion.propertyId}");

    final body = {
      "action": "getPropertyViewById",
      "getPropertyViewById": {"propertyCode": suggestion.propertyId}
    };

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        "authtoken": authToken,
        "visitortoken": visitorToken,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    debugPrint("🏨 DETAIL STATUS: ${response.statusCode}");
    debugPrint("🏨 DETAIL RAW: ${response.body}");

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final data = decoded["data"];

      return suggestion.copyWith(
        image: data["propertyImage"]?["fullUrl"] ?? suggestion.image,
        rating: (data["googleReview"]?["data"]?["overallRating"] ?? suggestion.rating).toDouble(),
        price: data["propertyMinPrice"]?["displayAmount"] ?? suggestion.price,
      );
    }

    debugPrint("⚠️ Could not enrich hotel. Using fallback.");
    return suggestion;
  }

  /// ✅ Final Search Result (unchanged)
  Future<List<Property>> fetchSearchResults({
    required String visitorToken,
    required DateTime checkIn,
    required DateTime checkOut,
    required int adults,
    required int children,
    required int rooms,
    required String searchType,
    required List<String> searchQuery,
    required List<String> accommodation,
  }) async {
    final body = {
      "action": "getSearchResultListOfHotels",
      "getSearchResultListOfHotels": {
        "searchCriteria": {
          "checkIn": checkIn.toIso8601String().split("T").first,
          "checkOut": checkOut.toIso8601String().split("T").first,
          "rooms": rooms,
          "adults": adults,
          "children": children,
          "searchType": searchType,
          "searchQuery": searchQuery,
          "accommodation": accommodation,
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

    debugPrint("🌐 SEARCH REQUEST: ${jsonEncode(body)}");

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        "authtoken": authToken,
        "visitortoken": visitorToken,
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    debugPrint("📥 SEARCH STATUS: ${response.statusCode}");
    debugPrint("📥 SEARCH RAW: ${response.body}");

    if (response.statusCode != 200) return [];

    final decoded = jsonDecode(response.body);
    final hotelList = decoded["data"]?["arrayOfHotelList"] as List? ?? [];

    return hotelList.map((hotel) {
      return Property(
        code: hotel["propertyCode"] ?? '',
        name: hotel["propertyName"] ?? '',
        image: hotel["propertyImage"]?["fullUrl"] ?? "assets/placeholder.png",
        rating: (hotel["googleReview"]?["data"]?["overallRating"] ?? 0).toDouble(),
        price: hotel["propertyMinPrice"]?["displayAmount"] ?? "₹0",
        city: hotel["propertyAddress"]?["city"] ?? '',
        state: hotel["propertyAddress"]?["state"] ?? '',
        country: hotel["propertyAddress"]?["country"] ?? '',
        url: hotel["propertyUrl"] ?? '',
      );
    }).toList();
  }
}
