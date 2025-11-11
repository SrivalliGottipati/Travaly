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

  final BookingRepository _repo = sl<BookingRepository>();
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
    final totalDays = (checkIn != null && checkOut != null)
        ? checkOut!.difference(checkIn!).inDays
        : 0;

    final totalPrice = totalDays > 0 ? totalDays * widget.price : widget.price;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text("Complete Your Booking", style: TextStyle(fontWeight: FontWeight.w600,color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Hotel Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.hotelName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text("₹${widget.price.toStringAsFixed(0)} / night",
                      style: const TextStyle(fontSize: 18, color: AppColors.primary)),
                ],
              ),
            ),

            const SizedBox(height: 30),

            _datePicker("Check-In", checkIn, () => _pickDate(true)),
            const SizedBox(height: 16),
            _datePicker("Check-Out", checkOut, () => _pickDate(false)),

            const SizedBox(height: 30),

            // Total Amount Display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.grey.shade100,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total Amount",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text("₹${totalPrice.toStringAsFixed(0)}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
            ),

            const Spacer(),

            isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : ElevatedButton(
              onPressed: _bookNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text("Confirm Booking", style: TextStyle(fontSize: 17, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _datePicker(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(
              date == null ? "Select Date" : DateFormat('MMM dd, yyyy').format(date),
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
