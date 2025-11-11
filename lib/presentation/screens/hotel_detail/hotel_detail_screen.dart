import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/repositories/hotel_repository.dart';
import '../../../config/locator.dart';
import '../../bloc/hotel_details/hotel_detail_bloc.dart';
import '../../widgets/shimmer_widgets.dart';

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

  bool _validLatLng(double? lat, double? lng) {
    return lat != null && lng != null && lat != 0 && lng != 0 && !lat.isNaN && !lng.isNaN;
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
        body: BlocBuilder<HotelDetailBloc, HotelDetailState>(
          builder: (context, state) {
            if (state is HotelDetailLoading) return const HotelDetailShimmer();

            if (state is HotelDetailLoaded) {
              final h = state.hotel;

              final image = (h.imageUrl?.isNotEmpty ?? false)
                  ? Image.network(h.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Image.asset("assets/placeholder.png", fit: BoxFit.cover))
                  : Image.asset("assets/placeholder.png", fit: BoxFit.cover);

              final rating = (h.rating ?? 0).toDouble();
              final price = h.price ?? 0.0;

              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    pinned: true,
                    expandedHeight: 240,
                    flexibleSpace: FlexibleSpaceBar(
                      background: image,
                      title: Text(
                        h.propertyName ?? "Hotel",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 18),
                              const SizedBox(width: 4),
                              Text(rating.toStringAsFixed(1)),
                            ],
                          ),
                          const SizedBox(height: 8),

                          Text(
                            "${h.city ?? ""}, ${h.state ?? ""}, ${h.country ?? ""}",
                            style: const TextStyle(color: AppColors.grey),
                          ),

                          const SizedBox(height: 12),
                          Text(
                            "₹${price.toStringAsFixed(0)} / night",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),

                          const SizedBox(height: 18),
                          Text("Amenities", style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 8),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: (h.amenities ?? [])
                                .map((a) => Chip(label: Text(a), backgroundColor: AppColors.backgroundLight))
                                .toList(),
                          ),

                          const SizedBox(height: 25),
                          Text("Location", style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 8),

                          // ✅ SAFE MAP BLOCK
                          _validLatLng(h.latitude, h.longitude)
                              ? SizedBox(
                            height: 220,
                            child: GoogleMap(
                              initialCameraPosition: CameraPosition(
                                target: LatLng(h.latitude!, h.longitude!),
                                zoom: 14,
                              ),
                              markers: {
                                Marker(
                                  markerId: MarkerId(h.propertyCode ?? "property"),
                                  position: LatLng(h.latitude!, h.longitude!),
                                  infoWindow: InfoWindow(title: h.propertyName),
                                ),
                              },
                              zoomControlsEnabled: false,
                            ),
                          )
                              : Container(
                            height: 220,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                            child: const Text("📍 Location unavailable"),
                          ),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            if (state is HotelDetailError) {
              return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
