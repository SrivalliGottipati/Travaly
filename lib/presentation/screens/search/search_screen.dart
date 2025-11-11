import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../bloc/search/search_bloc.dart';
import '../../widgets/shimmer_widgets.dart';
import '../hotel_detail/hotel_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String visitorToken;
  const SearchScreen({super.key, required this.visitorToken});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  Timer? _debounce;

  DateTime checkIn = DateTime.now();
  DateTime checkOut = DateTime.now().add(const Duration(days: 1));
  int adults = 2, children = 0, rooms = 1;

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isCheckIn}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? checkIn : checkOut,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          checkIn = picked;
          if (checkOut.isBefore(checkIn)) {
            checkOut = checkIn.add(const Duration(days: 1));
          }
        } else {
          checkOut = picked;
        }
      });
    }
  }

  Future<void> _performSmartSearch([String? forcedQuery, String? forcedType]) async {
    final raw = forcedQuery ?? _queryController.text.trim();
    if (raw.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter at least 3 characters")),
      );
      return;
    }

    String searchType = forcedType ?? "searchByKeywords";
    List<String> searchQuery = [raw];

    try {
      final suggestions = await context.read<SearchBloc>().repo.fetchSearchSuggestions(
        visitorToken: widget.visitorToken,
        query: raw,
      );

      if (suggestions.isNotEmpty) {
        final top = suggestions.first;
        if (top.propertyId != null) {
          searchType = "hotelIdSearch";
          searchQuery = [top.propertyId!];
        }
      }
    } catch (_) {}

    context.read<SearchBloc>().emit(SearchInitial());
    context.read<SearchBloc>().add(
      PerformSearch(
        visitorToken: widget.visitorToken,
        checkIn: checkIn,
        checkOut: checkOut,
        adults: adults,
        children: children,
        rooms: rooms,
        searchType: searchType,
        searchQuery: searchQuery,
        accommodation: const ["all"],
      ),
    );
  }

  Widget hotelCard({
    required String image,
    required String title,
    required String location,
    required double rating,
    required String price,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), bottomLeft: Radius.circular(14)),
              child: Image.network(
                image,
                width: 105,
                height: 95,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset("assets/placeholder.png", width: 105, height: 95, fit: BoxFit.cover),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),

                    Text(location, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    const SizedBox(height: 4),

                    Row(
                      children: [
                        const Icon(Icons.star, size: 15, color: Color(0xFFFFB300)),
                        const SizedBox(width: 4),
                        Text(rating.toStringAsFixed(1), style: const TextStyle(fontSize: 13)),
                        const Spacer(),
                        const Icon(Icons.location_on_outlined, size: 14, color: Colors.redAccent),
                        Text("Near You", style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                    const SizedBox(height: 6),

                    Row(
                      children: [
                        Text(price, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            IconButton(
              icon: const Icon(Icons.favorite_border, color: Colors.redAccent),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Search Stays", style: TextStyle(fontWeight: FontWeight.w600,color: Colors.white)), backgroundColor: AppColors.primary, elevation: 0),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  child: TextField(
                    controller: _queryController,
                    decoration: const InputDecoration(
                      hintText: "Search city, state, country or hotel...",
                      prefixIcon: Icon(Icons.search, color: AppColors.primary),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    onChanged: (value) {
                      if (value.length < 3) {
                        context.read<SearchBloc>().emit(SearchInitial());
                        return;
                      }
                      _debounce?.cancel();
                      _debounce = Timer(const Duration(milliseconds: 350), () {
                        context.read<SearchBloc>().add(FetchSuggestions(widget.visitorToken, value));
                      });
                    },
                    onSubmitted: (_) => _performSmartSearch(),
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(child: GestureDetector(onTap: () => _pickDate(isCheckIn: true), child: _DateCard(label: "Check-in", value: dateFormat.format(checkIn)))),
                    const SizedBox(width: 10),
                    Expanded(child: GestureDetector(onTap: () => _pickDate(isCheckIn: false), child: _DateCard(label: "Check-out", value: dateFormat.format(checkOut)))),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(child: _CounterCard(label: "Adults", count: adults, onChanged: (v) => setState(() => adults = v))),
                    const SizedBox(width: 8),
                    Expanded(child: _CounterCard(label: "Children", count: children, onChanged: (v) => setState(() => children = v))),
                    const SizedBox(width: 8),
                    Expanded(child: _CounterCard(label: "Rooms", count: rooms, onChanged: (v) => setState(() => rooms = v))),
                  ],
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: const Size(double.infinity, 48)),
                  onPressed: _performSmartSearch,
                  child: const Text("Search", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),

          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                if (state is SearchLoading) return const SearchListShimmer();

                if (state is SuggestionsLoaded && state.suggestions.isNotEmpty) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    itemCount: state.suggestions.length,
                    itemBuilder: (context, index) {
                      final s = state.suggestions[index];
                      return hotelCard(
                        image: s.image,
                        title: s.display,
                        location: s.subtitle,
                        rating: s.rating,
                        price: s.price,
                        onTap: () {
                          if (s.propertyId != null) {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => HotelDetailScreen(hotelId: s.propertyId!)));
                          } else {
                            _performSmartSearch(s.display, s.kind);
                          }
                        },
                      );
                    },
                  );
                }

                if (state is SearchResultsLoaded) {
                  if (state.results.isEmpty) return const Center(child: Text("No results found."));
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    itemCount: state.results.length,
                    itemBuilder: (context, index) {
                      final r = state.results[index];
                      return hotelCard(
                        image: r.image,
                        title: r.name,
                        location: "${r.city}, ${r.state}",
                        rating: r.rating,
                        price: r.price,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HotelDetailScreen(hotelId: r.code))),
                      );
                    },
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  final String label;
  final String value;
  const _DateCard({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))
    ]),
  );
}

class _CounterCard extends StatelessWidget {
  final String label;
  final int count;
  final Function(int) onChanged;
  const _CounterCard({required this.label, required this.count, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
    child: Column(children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(icon: const Icon(Icons.remove, size: 18), onPressed: count > 0 ? () => onChanged(count - 1) : null),
        Text("$count", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        IconButton(icon: const Icon(Icons.add, size: 18), onPressed: () => onChanged(count + 1)),
      ])
    ]),
  );
}
