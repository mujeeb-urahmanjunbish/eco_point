import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../utils/constants.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Position? _currentPosition;
  bool _loading = true;
  String? _error;

  final List<MapMarker> _allBins = [
    MapMarker('Smart Bin #001', 1.3048, 103.8318, special: false, status: 'Available', distance: '120m away'),
    MapMarker('Smart Bin #002', 1.3007, 103.8390, special: true, status: 'Bonus Points', distance: '250m away'),
    MapMarker('Smart Bin #003', 1.2990, 103.8450, special: false, status: 'Available', distance: '340m away'),
  ];

  List<Marker> _markers = [];
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled. Please enable GPS.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied.';
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
        _loading = false;
        _updateMarkers(position);
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _updateMarkers(Position userPos) {
    _markers = _allBins.map((bin) {
      return Marker(
        point: LatLng(bin.lat, bin.lng),
        width: 80,
        height: 80,
        builder: (ctx) => GestureDetector(
          onTap: () => _showMarkerDialog(context, bin, userPos),
          child: Column(children: [Icon(bin.special ? Icons.star : Icons.location_on, color: bin.special ? kAccentYellow : kPrimaryGreen, size: 38)]),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final center = _currentPosition != null ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude) : LatLng(1.3521, 103.8198);

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryGreen))
          : _error != null
              ? Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.error_outline, size: 44, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _getCurrentLocation, child: const Text('Retry')),
                  ]),
                )
              : SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('Nearby smart bins', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            Text('Drop off your recycled items close to campus and keep your streak alive.', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                          ]),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                          child: FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(center: center, zoom: 13.0),
                            children: [
                              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.ecopoints.app'),
                              MarkerLayer(markers: [if (_currentPosition != null) Marker(point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude), width: 80, height: 80, builder: (ctx) => const Icon(Icons.my_location, color: Colors.blue, size: 36)), ..._markers]),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        child: Column(children: _allBins.map((bin) => Container(margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: kLightGreen.withOpacity(0.35), borderRadius: BorderRadius.circular(16)), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(bin.label, style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text('${bin.status} • ${bin.distance}', style: TextStyle(color: Colors.grey.shade700, fontSize: 12))])), Icon(bin.special ? Icons.star_rounded : Icons.recycling_rounded, color: kPrimaryGreen)]))).toList()),
                      ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton(onPressed: _getCurrentLocation, backgroundColor: kPrimaryGreen, child: const Icon(Icons.my_location_rounded)),
    );
  }

  void _showMarkerDialog(BuildContext context, MapMarker bin, Position? userPos) {
    double? distance;
    if (userPos != null) {
      distance = Geolocator.distanceBetween(userPos.latitude, userPos.longitude, bin.lat, bin.lng);
    }

    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text(bin.label),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Type: ${bin.special ? 'Smart Bin (Bonus Points)' : 'Standard Recycler'}'), const SizedBox(height: 8), if (distance != null) Text('Distance: ${(distance / 1000).toStringAsFixed(2)} km') else const Text('Distance: Unknown')]),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
      );
    });
  }
}

class MapMarker {
  final String label;
  final double lat;
  final double lng;
  final bool special;
  final String status;
  final String distance;

  MapMarker(this.label, this.lat, this.lng, {this.special = false, this.status = 'Available', this.distance = 'Nearby'});
}
