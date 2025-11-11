class SearchSuggestion {
  final String display;
  final String kind;
  final String? city;
  final String? state;
  final String? country;
  final String? street;
  final String? propertyId;

  // ✅ Added for hotel card suggestions
  final String image;
  final double rating;
  final String price;

  SearchSuggestion({
    required this.display,
    required this.kind,
    this.city,
    this.state,
    this.country,
    this.street,
    this.propertyId,
    required this.image,
    required this.rating,
    required this.price,
  });

  factory SearchSuggestion.fromAutoCompleteJson(String kind, Map<String, dynamic> json) {
    final display = json['valueToDisplay']?.toString() ?? json['propertyName']?.toString() ?? '';

    // Address fields
    final addr = json['address'] as Map<String, dynamic>? ?? {};
    final city = addr['city']?.toString();
    final state = addr['state']?.toString();
    final country = addr['country']?.toString();
    final street = addr['street']?.toString();

    // propertyCode (hotelId)
    String? propertyId;
    if (json['searchArray'] != null && json['searchArray'] is Map) {
      final sa = json['searchArray'] as Map<String, dynamic>;
      final type = sa['type']?.toString();
      final queries = sa['query'] as List<dynamic>? ?? [];
      if (type == "hotelIdSearch" && queries.isNotEmpty) {
        propertyId = queries.first.toString();
      }
    }

    // ✅ Image, Rating & Price extraction
    final img = json['propertyImage'] ?? {};
    final review = json['googleReview']?['data'] ?? {};
    final priceData = json['staticPrice'] ?? {};


    return SearchSuggestion(
      display: display,
      kind: kind,
      city: city,
      state: state,
      country: country,
      street: street,
      propertyId: propertyId,
      image: img['fullUrl'] ?? "assets/placeholder.png",
      rating: (review['overallRating'] ?? 0).toDouble(),
      price: priceData['displayAmount'] ?? "₹0",
    );
  }

  String get subtitle {
    final parts = <String>[];
    if (city?.isNotEmpty == true) parts.add(city!);
    if (state?.isNotEmpty == true) parts.add(state!);
    if (country?.isNotEmpty == true) parts.add(country!);
    return parts.join(', ');
  }

  SearchSuggestion copyWith({
    String? image,
    double? rating,
    String? price,
  }) {
    return SearchSuggestion(
      display: display,
      kind: kind,
      city: city,
      state: state,
      country: country,
      street: street,
      propertyId: propertyId,
      image: image ?? this.image,
      rating: rating ?? this.rating,
      price: price ?? this.price,
    );
  }


}
