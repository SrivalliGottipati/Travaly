import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class PropertyListShimmer extends StatelessWidget {
  const PropertyListShimmer({super.key});
  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: 5,
    padding: const EdgeInsets.all(12),
    itemBuilder: (_, __) => Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        height: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
  );
}

class SearchListShimmer extends StatelessWidget {
  const SearchListShimmer({super.key});
  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: 8,
    itemBuilder: (_, __) => Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.white, radius: 20),
        title: Container(height: 12, color: Colors.white, margin: const EdgeInsets.only(bottom: 6)),
        subtitle: Container(height: 10, color: Colors.white),
      ),
    ),
  );
}

class HotelDetailShimmer extends StatelessWidget {
  const HotelDetailShimmer({super.key});
  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
    baseColor: Colors.grey.shade300,
    highlightColor: Colors.grey.shade100,
    child: Column(
      children: [
        Container(height: 240, color: Colors.white),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: List.generate(5, (_) => Container(height: 12, margin: const EdgeInsets.symmetric(vertical: 8), color: Colors.white)),
          ),
        )
      ],
    ),
  );
}
