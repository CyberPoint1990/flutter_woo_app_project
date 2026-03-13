import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationPickerSheet extends StatefulWidget {
  const LocationPickerSheet({super.key});

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  // 🔥 Controller ko late initialize na karein, null-safe rakhein
  GoogleMapController? _mapController;
  LatLng _selectedLocation = const LatLng(28.6139, 77.2090);
  bool _isMoving = false;
  MapType _currentMapType = MapType.normal;
  String _selectedAddress = "Detecting location...";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentLocation();
  }

  /// 📍 Get current GPS location and MOVE map
  Future<void> _loadCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition();
    LatLng newPos = LatLng(position.latitude, position.longitude);
    
    _animateToLocation(newPos);
  }

  /// 🔥 Fixing Search: Map move logic
  void _animateToLocation(LatLng pos) {
    setState(() {
      _selectedLocation = pos;
    });
    
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: pos, zoom: 17),
      ),
    );
    _updateAddress(pos);
  }

  Future<void> _updateAddress(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        Placemark p = placemarks.first;
        setState(() {
          _selectedAddress = "${p.name}, ${p.subLocality}, ${p.locality}";
        });
      }
    } catch (e) {
      setState(() => _selectedAddress = "Address unknown");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.95,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Drag handle
          Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
          
          /// 🔍 SEARCH BOX (FIXED)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              ),
              child: GooglePlaceAutoCompleteTextField(
                textEditingController: _searchController,
                googleAPIKey: "YOUR_VALID_API_KEY_HERE", // ⚠️ Check this!
                countries: const ["in"],
                isLatLngRequired: true,
                getPlaceDetailWithLatLng: (prediction) {
                  if (prediction.lat != null && prediction.lng != null) {
                    double lat = double.parse(prediction.lat!);
                    double lng = double.parse(prediction.lng!);
                    _animateToLocation(LatLng(lat, lng)); // 🔥 This moves the map
                  }
                },
                itemClick: (prediction) {
                  _searchController.text = prediction.description ?? "";
                  FocusScope.of(context).unfocus(); // Keyboard hide
                },
                inputDecoration: const InputDecoration(
                  hintText: "Search your address...",
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Colors.deepOrange),
                ),
              ),
            ),
          ),

          /// 🗺 MAP AREA
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(target: _selectedLocation, zoom: 15),
                  mapType: _currentMapType,
                  // 🔥 Enable Gestures for Zoom
                  zoomGesturesEnabled: true,
                  scrollGesturesEnabled: true,
                  tiltGesturesEnabled: true,
                  rotateGesturesEnabled: true,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  onMapCreated: (controller) => _mapController = controller,
                  onCameraMoveStarted: () => setState(() => _isMoving = true),
                  onCameraMove: (pos) => _selectedLocation = pos.target,
                  onCameraIdle: () {
                    setState(() => _isMoving = false);
                    _updateAddress(_selectedLocation);
                  },
                ),
                
                // 📍 Center Pin
                Icon(Icons.location_on, size: 45, color: color.primary),

                // 🛰 Map Type Toggle
                Positioned(
                  top: 10, right: 10,
                  child: FloatingActionButton.small(
                    onPressed: () => setState(() => _currentMapType = _currentMapType == MapType.normal ? MapType.satellite : MapType.normal),
                    backgroundColor: Colors.white,
                    child: const Icon(Icons.layers, color: Colors.blue),
                  ),
                ),
                
                // 🎯 Zoom Buttons (Optional but helpful)
                Positioned(
                  bottom: 100, right: 10,
                  child: Column(
                    children: [
                      _zoomBtn(Icons.add, 1),
                      const SizedBox(height: 5),
                      _zoomBtn(Icons.remove, -1),
                    ],
                  ),
                )
              ],
            ),
          ),

          /// 🏠 Bottom Panel
          _buildInfoPanel(color),
        ],
      ),
    );
  }

  Widget _zoomBtn(IconData icon, double delta) {
    return FloatingActionButton.small(
      heroTag: icon.toString(),
      onPressed: () => _mapController?.animateCamera(CameraUpdate.zoomBy(delta)),
      backgroundColor: Colors.white,
      child: Icon(icon, color: Colors.black),
    );
  }

  Widget _buildInfoPanel(color) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_selectedAddress, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: color.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () => Navigator.pop(context, {"address": _selectedAddress, "lat": _selectedLocation.latitude, "lng": _selectedLocation.longitude}),
              child: const Text("CONFIRM LOCATION", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }
}