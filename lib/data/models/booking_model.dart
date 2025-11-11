class Booking {
  final String hotelName;
  final String city;
  final String checkIn;
  final String checkOut;
  final double amount;
  final String bookingId;

  Booking({
    required this.hotelName,
    required this.city,
    required this.checkIn,
    required this.checkOut,
    required this.amount,
    required this.bookingId,
  });

  Map<String, dynamic> toJson() => {
    "hotelName": hotelName,
    "city": city,
    "checkIn": checkIn,
    "checkOut": checkOut,
    "amount": amount,
    "bookingId": bookingId,
  };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    hotelName: json['hotelName'] ?? '',
    city: json['city'] ?? '',
    checkIn: json['checkIn'] ?? '',
    checkOut: json['checkOut'] ?? '',
    amount: (json['amount'] ?? 0).toDouble(),
    bookingId: json['bookingId'] ?? '',
  );
}
