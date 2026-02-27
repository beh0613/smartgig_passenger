import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:http/http.dart' as http;
import 'booking_map_page.dart';

class SearchPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const SearchPage({super.key, required this.userData});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();

  // API Key (Note: Ensure this is restricted in Google Cloud Console)
  final String _apiKey = "AIzaSyAzflTPOWSb2yJ7LuN8sMvtXIwXOpWu1o8";

  gmaps.LatLng? _pickupLatLng;
  List<dynamic> _placePredictions = [];
  bool _isSearchingPickup = true; // Tracks which field is active

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  // 1. Get Initial Location
  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    if (placemarks.isNotEmpty) {
      Placemark place = placemarks[0];
      setState(() {
        _pickupLatLng = gmaps.LatLng(position.latitude, position.longitude);
        _pickupController.text = "${place.street}, ${place.locality}";
      });
    }
  }

  // 2. Fetch Autocomplete Predictions
  Future<void> _getAutocomplete(String input) async {
    if (input.isEmpty) {
      setState(() => _placePredictions = []);
      return;
    }

    // Pro-tip: sessiontoken keeps costs down by grouping keystrokes into one "session"
    String url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=$_apiKey&sessiontoken=1234567890";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'OK') {
        setState(() {
          _placePredictions = data['predictions'];
        });
      }
    }
  }

  // 3. Handle Selection
  Future<void> _handleSelection(Map<String, dynamic> prediction) async {
    String description = prediction['description'];

    try {
      List<Location> locations = await locationFromAddress(description);
      if (locations.isEmpty) return;

      final selectedLatLng = gmaps.LatLng(
        locations.first.latitude,
        locations.first.longitude,
      );

      if (_isSearchingPickup) {
        setState(() {
          _pickupController.text = description;
          _pickupLatLng = selectedLatLng;
          _placePredictions = [];
        });
      } else {
        _destinationController.text = description;
        setState(() => _placePredictions = []);

        // Only navigate if we have both points
        if (_pickupLatLng != null) {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingMapPage(
                userData: widget.userData,
                destination: description,
                pickupLatLng: _pickupLatLng!,
                pickupAddress: _pickupController.text,
                destinationLatLng: selectedLatLng,
              ),
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not resolve location coordinates.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Plan your Trip", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          // Input Section
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            ),
            child: Column(
              children: [
                _buildSearchInput(
                  controller: _pickupController,
                  hint: "Pickup location",
                  icon: Icons.my_location,
                  iconColor: Colors.blue,
                  onFocus: () => _isSearchingPickup = true,
                ),
                const SizedBox(height: 15),
                _buildSearchInput(
                  controller: _destinationController,
                  hint: "Where to?",
                  icon: Icons.location_on,
                  iconColor: Colors.redAccent,
                  onFocus: () => _isSearchingPickup = false,
                ),
              ],
            ),
          ),

          // Predictions List
          Expanded(
            child: _placePredictions.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: _placePredictions.length,
              separatorBuilder: (_, __) => const Divider(indent: 70),
              itemBuilder: (context, index) {
                final p = _placePredictions[index];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF3F4F6),
                    child: Icon(Icons.place, color: Colors.grey, size: 20),
                  ),
                  title: Text(p['structured_formatting']['main_text'] ?? ""),
                  subtitle: Text(p['structured_formatting']['secondary_text'] ?? "", maxLines: 1),
                  onTap: () => _handleSelection(p),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onFocus,
  }) {
    return TextField(
      controller: controller,
      onTap: onFocus,
      onChanged: (val) {
        onFocus();
        _getAutocomplete(val);
      },
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: iconColor, size: 20),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Opacity(
        opacity: 0.5,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map_rounded, size: 60),
            const SizedBox(height: 10),
            Text(_pickupLatLng == null ? "Detecting location..." : "Enter a destination"),
          ],
        ),
      ),
    );
  }
}