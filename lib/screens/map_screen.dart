import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  final String? targetStallName;
  const MapScreen({super.key, this.targetStallName});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  final LatLng campusCenter = const LatLng(2.833500, 101.705500);

  final List<Map<String, dynamic>> _stalls = [
    {
      'name': 'Ah Chong Chicken Rice',
      'lat': 2.834057,
      'lng': 101.706432,
      'icon': '🥢',
    },
    {
      'name': "Uncle Jack's Chicken",
      'lat': 2.834347,
      'lng': 101.703433,
      'icon': '🍔',
    },
    {
      'name': 'Pak Ali Nasi Lemak',
      'lat': 2.832423,
      'lng': 101.706775,
      'icon': '🍛',
    },
  ];

  List<Map<String, dynamic>> _searchResults = [];
  Map<String, dynamic>? _selectedStall;

  @override
  void initState() {
    super.initState();
    if (widget.targetStallName != null) {
      try {
        _selectedStall = _stalls.firstWhere(
          (stall) =>
              stall['name'].toString().toLowerCase() ==
              widget.targetStallName!.toLowerCase(),
        );
        _searchController.text = _selectedStall!['name'];
      } catch (_) {}
    }
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() {
      _searchResults = _stalls.where((stall) {
        final stallName = stall['name'].toString().toLowerCase();
        return stallName.contains(query.toLowerCase());
      }).toList();
    });
  }

  void _selectStall(Map<String, dynamic> stall, Color orange) {
    setState(() {
      _selectedStall = stall;
      _searchResults = [];
      _searchController.text = stall['name'];
    });
    _mapController.move(LatLng(stall['lat'], stall['lng']), 18.0);
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color primaryOrange = isDark
        ? const Color(0xFFFF9E79)
        : const Color(0xFFFF6B35); // DYNAMIC

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          "Stall Location",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryOrange,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedStall != null
                  ? LatLng(_selectedStall!['lat'], _selectedStall!['lng'])
                  : campusCenter,
              initialZoom: _selectedStall != null ? 18.0 : 16.5,
              onTap: (_, _) => FocusScope.of(context).unfocus(),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.campuseats.app',
              ),
              MarkerLayer(
                markers: _selectedStall != null
                    ? [
                        _buildDynamicMarker(
                          LatLng(
                            _selectedStall!['lat'],
                            _selectedStall!['lng'],
                          ),
                          _selectedStall!['name'],
                          primaryOrange,
                          isDark,
                        ),
                      ] // ADD isDark HERE
                    : [],
              ),
            ],
          ),

          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(
                      hintText: "Search for a stall...",
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: primaryOrange,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear_rounded,
                                color: Colors.grey,
                                size: 20,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchResults = [];
                                  _selectedStall = null;
                                });
                                _mapController.move(campusCenter, 16.5);
                                FocusScope.of(context).unfocus();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),

                if (_searchResults.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _searchResults.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                      ),
                      itemBuilder: (context, index) {
                        final stall = _searchResults[index];
                        return ListTile(
                          leading: Text(
                            stall['icon'],
                            style: const TextStyle(fontSize: 20),
                          ),
                          title: Text(
                            stall['name'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          onTap: () => _selectStall(stall, primaryOrange),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Marker _buildDynamicMarker(
    LatLng position,
    String name,
    Color orange,
    bool isDark,
  ) {
    return Marker(
      point: position,
      width: 140,
      height: 60,
      child: Column(
        children: [
          const Icon(
            Icons.location_on_rounded,
            color: Colors.redAccent,
            size: 36,
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: orange,
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              name,
              style: TextStyle(
                color: isDark ? Colors.black : Colors.white, // FIXED THIS LINE
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
