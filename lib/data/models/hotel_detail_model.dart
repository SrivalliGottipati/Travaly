class HotelDetail {
  final String propertyCode;
  final String propertyName;
  final String propertyType;
  final String city;
  final String state;
  final String country;
  final String street;
  final double rating;
  final double price;
  final String imageUrl;
  final List<String> amenities;
  final double latitude;
  final double longitude;

  HotelDetail({
    required this.propertyCode,
    required this.propertyName,
    required this.propertyType,
    required this.city,
    required this.state,
    required this.country,
    required this.street,
    required this.rating,
    required this.price,
    required this.imageUrl,
    required this.amenities,
    required this.latitude,
    required this.longitude,
  });

  factory HotelDetail.fromJson(Map<String, dynamic> json) {
    final address = json['propertyAddress'] ?? {};
    final policies = json['propertyPoliciesAndAmmenities']?['data'] ?? {};
    final image = json['propertyImage'] ?? {};

    return HotelDetail(
      propertyCode: json['propertyCode'] ?? '',
      propertyName: json['propertyName'] ?? '',
      propertyType: json['propertytype'] ?? '',
      city: address['city'] ?? '',
      state: address['state'] ?? '',
      country: address['country'] ?? '',
      street: address['street'] ?? '',
      rating: (json['googleReview']?['data']?['overallRating'] ?? 0).toDouble(),
      price: (json['propertyMinPrice']?['amount'] ?? 0).toDouble(),
      imageUrl: image['fullUrl'] ??
          "https://mytravaly.com/assets/img/placeholder-hotel.jpg",
      amenities: _extractAmenities(policies),
      latitude: (address['latitude'] ?? 0).toDouble(),
      longitude: (address['longitude'] ?? 0).toDouble(),
    );
  }

  static List<String> _extractAmenities(Map<String, dynamic> data) {
    List<String> amenities = [];
    if (data['freeWifi'] == true) amenities.add("Free WiFi");
    if (data['payNow'] == true) amenities.add("Pay Now");
    if (data['freeCancellation'] == true) amenities.add("Free Cancellation");
    if (data['coupleFriendly'] == true) amenities.add("Couple Friendly");
    if (data['suitableForChildren'] == true) amenities.add("Child Friendly");
    return amenities;
  }
}
