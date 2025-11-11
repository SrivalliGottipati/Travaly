import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/repositories/hotel_repository.dart';
import '../../../config/locator.dart';
import '../../bloc/hotel_details/hotel_detail_bloc.dart';
import '../../widgets/shimmer_widgets.dart';
import '../booking/booking_screen.dart';

class HotelDetailScreen extends StatefulWidget {
  final String hotelId;
  const HotelDetailScreen({super.key, required this.hotelId});

  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen> {
  String? _visitorToken;

  @override
  void initState() {
    super.initState();
    _loadVisitorToken();
  }

  Future<void> _loadVisitorToken() async {
    final token = await sl<StorageService>().getVisitorToken();
    if (mounted) setState(() => _visitorToken = token);
  }

  @override
  Widget build(BuildContext context) {
    if (_visitorToken == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return BlocProvider(
      create: (_) => HotelDetailBloc(HotelRepository())
        ..add(LoadHotelDetail(visitorToken: _visitorToken!, hotelId: widget.hotelId)),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8FA),
        appBar: AppBar(
          title: const Text("Details",style: TextStyle(color: Colors.white),),
          backgroundColor: AppColors.primary,
          elevation: 0,
        ),
        body: BlocBuilder<HotelDetailBloc, HotelDetailState>(
          builder: (context, state) {
            if (state is HotelDetailLoading) return const HotelDetailShimmer();

            if (state is HotelDetailLoaded) {
              final h = state.hotel;
              final rating = (h.rating ?? 0).toDouble();
              final price = h.price ?? 0.0;

              return ListView(
                children: [
                  // Hero Image
                  ClipRRect(
                    // borderRadius: const BorderRadius.only(
                    //   bottomLeft: Radius.circular(26),
                    //   bottomRight: Radius.circular(26),
                    // ),
                    child: Image.network(
                      h.imageUrl ?? "",
                      height: 260,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Image.asset("assets/placeholder.png", height: 260, fit: BoxFit.cover),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Hotel Name & Info
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h.propertyName ?? "Hotel",
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Color(0xFFFFB300), size: 18),
                            const SizedBox(width: 6),
                            Text(rating.toStringAsFixed(1),
                                style: const TextStyle(fontSize: 15)),
                            const SizedBox(width: 12),
                            Text(
                              "${h.city ?? ""}, ${h.state ?? ""}, ${h.country ?? ""}",
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "₹${price.toStringAsFixed(0)} / night",
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Amenities Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: const Text("Amenities",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: (h.amenities ?? [])
                          .map((a) => Chip(
                        backgroundColor: Colors.white,
                        label: Text(a),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ))
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Clean Location Card (No Map)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black12.withOpacity(0.06), blurRadius: 8)
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: AppColors.primary, size: 26),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "${h.city ?? ""}, ${h.state ?? ""}, ${h.country ?? ""}",
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 36),

                  // Book Now Button - FIXED
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookingScreen(
                                hotelId: h.propertyCode!,
                                hotelName: h.propertyName!,
                                price: price,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Book Now",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
