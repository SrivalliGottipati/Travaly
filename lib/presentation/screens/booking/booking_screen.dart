import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:motion_toast/motion_toast.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../core/services/storage_service.dart';
import '../../../config/locator.dart';
import '../../../data/models/booking_model.dart';

class BookingScreen extends StatefulWidget {
  final String hotelId;
  final String hotelName;
  final double price;

  const BookingScreen({
    super.key,
    required this.hotelId,
    required this.hotelName,
    required this.price,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? checkIn;
  DateTime? checkOut;
  bool isLoading = false;

  final BookingRepository _repo = sl<BookingRepository>(); // use sl
  final StorageService _storage = sl<StorageService>();

  Future<void> _bookNow() async {
    if (checkIn == null || checkOut == null) {
      MotionToast.warning(
        title: const Text("Missing Dates"),
        description: const Text("Please select both check-in and check-out."),
      ).show(context);
      return;
    }

    setState(() => isLoading = true);

    final visitorToken = await _storage.getVisitorToken() ?? '';

    try {
      final booking = await _repo.createBooking(
        visitorToken: visitorToken,
        hotelId: widget.hotelId,
        checkIn: DateFormat('yyyy-MM-dd').format(checkIn!),
        checkOut: DateFormat('yyyy-MM-dd').format(checkOut!),
      );

      await _saveBookingLocally(booking);

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/booking-confirmation', arguments: booking);
      }
    } catch (e) {
      MotionToast.error(
        title: const Text("Error"),
        description: Text(e.toString()),
      ).show(context);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _saveBookingLocally(Booking booking) async {
    final list = await _storage.getBookings() ?? [];
    list.add(booking.toJson());
    await _storage.saveBookings(list);
  }

  Future<void> _pickDate(bool isCheckIn) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          checkIn = picked;
        } else {
          checkOut = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Your Stay"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.hotelName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const SizedBox(height: 20),
            _datePickerRow("Check-In Date", checkIn, () => _pickDate(true)),
            const SizedBox(height: 20),
            _datePickerRow("Check-Out Date", checkOut, () => _pickDate(false)),
            const Spacer(),
            isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : ElevatedButton(
              onPressed: _bookNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Confirm Booking", style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _datePickerRow(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade100,
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black54)),
            Text(
              date == null ? "Select" : DateFormat('MMM dd, yyyy').format(date),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
