// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../../core/constants/app_colors.dart';
// import '../../../data/models/property_model.dart';
// import '../../bloc/property/property_bloc.dart';
// import '../../widgets/shimmer_widgets.dart';
// import '../hotel_detail/hotel_detail_screen.dart';
//
// class HomeScreen extends StatefulWidget {
//   final String visitorToken;
//   const HomeScreen({super.key, required this.visitorToken});
//
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   String selectedType = "Any"; // default
//
//   final List<String> propertyTypes = [
//     "Any",
//     "Hotel",
//     "Resort",
//     "Home Stay",
//     "Camp_sites/tent",
//   ];
//
//   // ✅ Correct mapping: EXACT case expected by backend
//   final Map<String, String> apiEntityTypes = {
//     "Any": "Any",
//     "Hotel": "hotel",
//     "Resort": "resort",
//     "Home Stay": "Home Stay",
//     "Camp_sites/tent": "Camp_sites/tent",
//   };
//
//   @override
//   void initState() {
//     super.initState();
//     _loadInitial();
//   }
//
//   void _loadInitial() {
//     print("🔹 Loading initial recommended properties...");
//     context.read<PropertyBloc>().add(LoadPopularProperties(widget.visitorToken));
//   }
//
//   void _applyFilter() {
//     final apiType = apiEntityTypes[selectedType] ?? "Any";
//     print("🔍 Applying filter -> displayType: $selectedType, apiType: $apiType, query: ${_searchController.text}");
//
//     context.read<PropertyBloc>().add(
//       LoadFilteredProperties(
//         visitorToken: widget.visitorToken,
//         type: apiType,
//         city: _searchController.text.isNotEmpty
//             ? _searchController.text
//             : null,
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//
//     return Scaffold(
//       backgroundColor: AppColors.backgroundLight,
//       appBar: AppBar(
//         title: const Text("MyTravaly"),
//         backgroundColor: AppColors.primary,
//         elevation: 0,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 🔍 Search Bar
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(14),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//               ),
//               child: TextField(
//                 controller: _searchController,
//                 decoration: InputDecoration(
//                   prefixIcon: const Icon(Icons.search, color: AppColors.primary),
//                   hintText: "Search by city, hotel or place...",
//                   hintStyle: const TextStyle(color: AppColors.grey),
//                   border: InputBorder.none,
//                   contentPadding: const EdgeInsets.symmetric(vertical: 14),
//                 ),
//                 onSubmitted: (_) => _applyFilter(),
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // 🏷️ Property Type Filter Chips
//             SizedBox(
//               height: 50,
//               child: ListView.separated(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: propertyTypes.length,
//                 separatorBuilder: (_, __) => const SizedBox(width: 10),
//                 itemBuilder: (context, index) {
//                   final type = propertyTypes[index];
//                   final isSelected = type == selectedType;
//                   return GestureDetector(
//                     onTap: () {
//                       setState(() => selectedType = type);
//                       _applyFilter();
//                     },
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//                       decoration: BoxDecoration(
//                         gradient: isSelected
//                             ? const LinearGradient(
//                           colors: [AppColors.primary, Color(0xFF3AA6B9)],
//                         )
//                             : null,
//                         color: isSelected ? null : Colors.white,
//                         borderRadius: BorderRadius.circular(24),
//                         border: Border.all(
//                           color: isSelected
//                               ? AppColors.primary
//                               : AppColors.grey.withOpacity(0.4),
//                         ),
//                         boxShadow: isSelected
//                             ? [
//                           BoxShadow(
//                             color: AppColors.primary.withOpacity(0.25),
//                             blurRadius: 6,
//                             offset: const Offset(0, 3),
//                           )
//                         ]
//                             : [],
//                       ),
//                       child: Center(
//                         child: Text(
//                           type.replaceAll("_", " "),
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             color: isSelected
//                                 ? AppColors.textLight
//                                 : AppColors.textPrimary,
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // 🏡 Section Title
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 6),
//               child: Text(
//                 selectedType == "Any"
//                     ? "Recommended for You"
//                     : "Showing: $selectedType",
//                 style: theme.textTheme.headlineSmall?.copyWith(
//                   color: AppColors.primary,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),
//
//             // 🏨 Property List
//             Expanded(
//               child: BlocBuilder<PropertyBloc, PropertyState>(
//                 builder: (context, state) {
//                   if (state is PropertyLoading) {
//                     return const PropertyListShimmer();
//                   } else if (state is PropertyLoaded) {
//                     final properties = state.properties;
//                     if (properties.isEmpty) {
//                       return const Center(
//                         child: Text("No properties found."),
//                       );
//                     }
//                     return ListView.builder(
//                       padding: const EdgeInsets.only(top: 8, bottom: 12),
//                       itemCount: properties.length,
//                       itemBuilder: (context, index) {
//                         final p = properties[index];
//                         return _HotelCard(property: p);
//                       },
//                     );
//                   } else if (state is PropertyError) {
//                     return Center(
//                       child: Text(
//                         state.message,
//                         style: const TextStyle(color: Colors.red),
//                       ),
//                     );
//                   } else {
//                     return const SizedBox();
//                   }
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // 🏨 Property Card
// class _HotelCard extends StatelessWidget {
//   final Property property;
//   const _HotelCard({required this.property});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => HotelDetailScreen(hotelId: property.code),
//           ),
//         );
//       },
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.07),
//               blurRadius: 8,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             ClipRRect(
//               borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
//               child: Image.network(
//                 property.image.isNotEmpty
//                     ? property.image
//                     : "https://via.placeholder.com/400x200.png?text=No+Image",
//                 height: 190,
//                 width: double.infinity,
//                 fit: BoxFit.cover,
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     property.name,
//                     style: Theme.of(context)
//                         .textTheme
//                         .bodyLarge
//                         ?.copyWith(fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 6),
//                   Row(
//                     children: [
//                       const Icon(Icons.star,
//                           color: AppColors.accent, size: 18),
//                       const SizedBox(width: 4),
//                       Text(property.rating.toStringAsFixed(1)),
//                       const Spacer(),
//                       Text(
//                         property.price,
//                         style: const TextStyle(
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.primary),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     "${property.city}, ${property.state}",
//                     style: const TextStyle(
//                         color: AppColors.grey, fontSize: 13),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/property_model.dart';
import '../../../data/repositories/search_repository.dart';
import '../../bloc/property/property_bloc.dart';
import '../../bloc/search/search_bloc.dart';
import '../../widgets/shimmer_widgets.dart';
import '../hotel_detail/hotel_detail_screen.dart';
import '../search/search_screen.dart'; // ✅ Import Search Screen

class HomeScreen extends StatefulWidget {
  final String visitorToken;
  const HomeScreen({super.key, required this.visitorToken});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedType = "Any"; // default

  final List<String> propertyTypes = [
    "Any",
    "Hotel",
    "Resort",
    "Home Stay",
    "Camp_sites/tent",
  ];

  // ✅ Correct mapping: EXACT case expected by backend
  final Map<String, String> apiEntityTypes = {
    "Any": "Any",
    "Hotel": "hotel",
    "Resort": "resort",
    "Home Stay": "Home Stay",
    "Camp_sites/tent": "Camp_sites/tent",
  };

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  void _loadInitial() {
    print("🔹 Loading initial recommended properties...");
    context.read<PropertyBloc>().add(LoadPopularProperties(widget.visitorToken));
  }

  void _applyFilter() {
    final apiType = apiEntityTypes[selectedType] ?? "Any";
    print("🔍 Applying filter -> displayType: $selectedType, apiType: $apiType");

    context.read<PropertyBloc>().add(
      LoadFilteredProperties(
        visitorToken: widget.visitorToken,
        type: apiType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text("MyTravaly"),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔍 Search Bar (Now navigates to SearchScreen)
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider(
                      create: (_) => SearchBloc(SearchRepository()),
                      child: SearchScreen(visitorToken: widget.visitorToken),
                    ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: AppColors.primary),
                    SizedBox(width: 10),
                    Text(
                      "Search by city, hotel or place...",
                      style: TextStyle(color: AppColors.grey, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 🏷️ Property Type Filter Chips
            SizedBox(
              height: 50,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: propertyTypes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final type = propertyTypes[index];
                  final isSelected = type == selectedType;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedType = type);
                      _applyFilter();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                          colors: [AppColors.primary, Color(0xFF3AA6B9)],
                        )
                            : null,
                        color: isSelected ? null : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.grey.withOpacity(0.4),
                        ),
                        boxShadow: isSelected
                            ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          )
                        ]
                            : [],
                      ),
                      child: Center(
                        child: Text(
                          type.replaceAll("_", " "),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.textLight
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // 🏡 Section Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                selectedType == "Any"
                    ? "Recommended for You"
                    : "Showing: $selectedType",
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // 🏨 Property List
            Expanded(
              child: BlocBuilder<PropertyBloc, PropertyState>(
                builder: (context, state) {
                  if (state is PropertyLoading) {
                    return const PropertyListShimmer();
                  } else if (state is PropertyLoaded) {
                    final properties = state.properties;
                    if (properties.isEmpty) {
                      return const Center(
                        child: Text("No properties found."),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      itemCount: properties.length,
                      itemBuilder: (context, index) {
                        final p = properties[index];
                        return _HotelCard(property: p);
                      },
                    );
                  } else if (state is PropertyError) {
                    return Center(
                      child: Text(
                        state.message,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  } else {
                    return const SizedBox();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🏨 Property Card
class _HotelCard extends StatelessWidget {
  final Property property;
  const _HotelCard({required this.property});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HotelDetailScreen(hotelId: property.code),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: Image.network(
                property.image.isNotEmpty
                    ? property.image
                    : "https://via.placeholder.com/400x200.png?text=No+Image",
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.name,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: AppColors.accent, size: 18),
                      const SizedBox(width: 4),
                      Text(property.rating.toStringAsFixed(1)),
                      const Spacer(),
                      Text(
                        property.price,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "${property.city}, ${property.state}",
                    style: const TextStyle(
                        color: AppColors.grey, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

