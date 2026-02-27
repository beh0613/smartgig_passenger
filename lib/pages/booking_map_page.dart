import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'waiting_page.dart';

class BookingMapPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String destination;
  final String pickupAddress;
  final LatLng pickupLatLng;
  final LatLng destinationLatLng;

  const BookingMapPage({
    super.key,
    required this.userData,
    required this.destination,
    required this.pickupLatLng,
    required this.pickupAddress,
    required this.destinationLatLng,
  });

  @override
  State<BookingMapPage> createState() => _BookingMapPageState();
}

class _BookingMapPageState extends State<BookingMapPage> {
  GoogleMapController? _mapController;

  bool _isPickupConfirmed = false;
  LatLng? _currentPickupLatLng;
  String selectedCar = "Advance";
  int selectedSeats = 1;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  double tripDistanceKm = 0;
  int tripDurationMin = 0;

  @override
  void initState() {
    super.initState();
    _currentPickupLatLng = widget.pickupLatLng;
  }

  // ================= Distance Calculation =================
  void _calculateTripDetails() {
    final lat1 = _currentPickupLatLng!.latitude;
    final lon1 = _currentPickupLatLng!.longitude;
    final lat2 = widget.destinationLatLng.latitude;
    final lon2 = widget.destinationLatLng.longitude;

    const earthRadius = 6371;
    final dLat = (lat2 - lat1) * (pi / 180);
    final dLon = (lon2 - lon1) * (pi / 180);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1 * (pi / 180)) *
            cos(lat2 * (pi / 180)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    setState(() {
      tripDistanceKm = earthRadius * c;
      tripDurationMin = (tripDistanceKm * 1.5).toInt() + 2;
      _setupRouteVisuals();
    });
  }

  double _getTotalPrice() {
    return tripDistanceKm * 1.55;
  }

  // ================= Map visuals =================
  void _setupRouteVisuals() {
    _markers.clear();

    _markers.addAll([
      Marker(
        markerId: const MarkerId('pickup'),
        position: _currentPickupLatLng!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: widget.destinationLatLng,
        infoWindow: InfoWindow(title: widget.destination),
      ),
    ]);

    _polylines.clear();
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route'),
        points: [_currentPickupLatLng!, widget.destinationLatLng],
        color: const Color(0xFF1E3A8A),
        width: 5,
      ),
    );
  }

  // ================= ⭐ FIXED BOOKING FUNCTION ⭐ =================
  // ================= ⭐ UPDATED BOOKING FUNCTION ⭐ =================
  Future<void> _submitBooking() async {
    final client = Supabase.instance.client;

    // Get current user from Auth
    final user = client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Session expired. Please login again.")),
      );
      return;
    }

    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 1️⃣ Get or Create the Passenger record
      // We select the 'id' which is the PK the bookings table is looking for.
      var passengerData = await client
          .from('passengers')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();

      dynamic internalPassengerId;

      if (passengerData == null) {
        // Create passenger and immediately return the new ID
        final newUser = await client.from('passengers').insert({
          'user_id': user.id,
          'name': user.userMetadata?['full_name'] ?? 'Passenger',
          'email': user.email,
          'created_at': DateTime.now().toIso8601String(),
        }).select('id').single();

        internalPassengerId = newUser['id'];
      } else {
        internalPassengerId = passengerData['id'];
      }

      // 2️⃣ Insert booking using the retrieved internal ID
      await client.from('bookings').insert({
        'passenger_id': internalPassengerId, // This is the fix for the FK constraint
        'pickup_address': widget.pickupAddress,
        'pickup_latitude': _currentPickupLatLng!.latitude,
        'pickup_longitude': _currentPickupLatLng!.longitude,
        'destination_address': widget.destination,
        'destination_latitude': widget.destinationLatLng.latitude,
        'destination_longitude': widget.destinationLatLng.longitude,
        'car_type': selectedCar,
        'seats_required': selectedSeats,
        'total_price': double.parse(_getTotalPrice().toStringAsFixed(2)),
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      Navigator.pop(context); // Hide loading

      // 3️⃣ Navigate to Waiting Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => WaitingDriverPage(
            bookingData: {
              'pickup': widget.pickupAddress,
              'destination': widget.destination,
              'price': _getTotalPrice().toStringAsFixed(2),
              'car_type': selectedCar,
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Hide loading

      debugPrint("Booking Error: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Booking failed: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.pickupLatLng,
              zoom: 15,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: _isPickupConfirmed ? _markers : {},
            polylines: _isPickupConfirmed ? _polylines : {},
            onCameraMove: (pos) {
              if (!_isPickupConfirmed) _currentPickupLatLng = pos.target;
            },
            myLocationEnabled: true,
            zoomControlsEnabled: false,
          ),
          if (!_isPickupConfirmed)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 35),
                child: Icon(Icons.location_on,
                    color: Color(0xFF1E3A8A), size: 50),
              ),
            ),
          Positioned(
            top: 50,
            left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
      bottomSheet:
      _isPickupConfirmed ? _buildBookingSheet() : _buildConfirmSheet(),
    );
  }

  // ================= Sheets =================
  Widget _buildConfirmSheet() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _sheetDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _handleBar(),
          const Text("Move map to pinpoint pickup",
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 10),
          Text(
            widget.pickupAddress,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            style: _btnStyle(const Color(0xFF1E3A8A)),
            onPressed: () {
              setState(() => _isPickupConfirmed = true);
              _calculateTripDetails();
            },
            child: const Text("Confirm Pickup Location",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingSheet() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: _sheetDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _handleBar(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _summaryIcon(Icons.straighten,
                  "${tripDistanceKm.toStringAsFixed(1)} km"),
              _summaryIcon(Icons.timer, "$tripDurationMin min"),
              _summaryIcon(
                  Icons.payments, "RM ${_getTotalPrice().toStringAsFixed(2)}"),
            ],
          ),
          const Divider(height: 30),
          _carOption("Advance", Icons.directions_car),
          _carOption("Spacious", Icons.airport_shuttle),
          const SizedBox(height: 20),
          ElevatedButton(
            style: _btnStyle(const Color(0xFF1E3A8A)),
            onPressed: _submitBooking,
            child: Text(
              "Confirm Booking • RM ${_getTotalPrice().toStringAsFixed(2)}",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ================= Helpers =================
  BoxDecoration _sheetDecoration() => const BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
  );

  ButtonStyle _btnStyle(Color color) => ElevatedButton.styleFrom(
    backgroundColor: color,
    minimumSize: const Size(double.infinity, 55),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
  );

  Widget _handleBar() => Container(
    width: 40,
    height: 4,
    margin: const EdgeInsets.only(bottom: 15),
    decoration: BoxDecoration(
        color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
  );

  Widget _summaryIcon(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 16, color: Colors.grey),
      const SizedBox(width: 5),
      Text(text)
    ],
  );

  Widget _carOption(String name, IconData icon) {
    bool isSelected = selectedCar == name;
    return ListTile(
      onTap: () => setState(() => selectedCar = name),
      leading:
      Icon(icon, color: isSelected ? const Color(0xFF1E3A8A) : Colors.grey),
      title: Text(name),
      trailing: isSelected
          ? const Icon(Icons.check_circle, color: Color(0xFF1E3A8A))
          : null,
    );
  }
}
