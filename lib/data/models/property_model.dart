class Property {
  final String code; // Add this
  final String name;
  final String image;
  final double rating;
  final String price;
  final String city;
  final String state;
  final String country;
  final String url;

  Property({
    required this.code,
    required this.name,
    required this.image,
    required this.rating,
    required this.price,
    required this.city,
    required this.state,
    required this.country,
    required this.url,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      code: json['propertyCode'] ?? '',
      name: json['propertyName'] ?? '',
      image: json['propertyImage'] ?? '',
      rating: json['googleReview']?['data']?['overallRating']?.toDouble() ?? 0.0,
      price: json['staticPrice']?['displayAmount'] ?? '₹0',
      city: json['propertyAddress']?['city'] ?? '',
      state: json['propertyAddress']?['state'] ?? '',
      country: json['propertyAddress']?['country'] ?? '',
      url: json['propertyUrl'] ?? '',
    );
  }
}
