import 'package:flutter/material.dart';
import 'search_page.dart';

class TransportHomePage extends StatelessWidget {
  final Map<String, dynamic> userData;

  // We use StatelessWidget because the Navigation logic is now handled
  // by the parent (ProfilePage).
  const TransportHomePage({super.key, required this.userData});

  static const Color primaryNavy = Color(0xFF1E3A8A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // NO BottomNavigationBar here! The parent (ProfilePage) provides it.
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildSearchTrigger(context),

            _buildRecentLocation(
              "Changlun Bus Station",
              "Jalan Kodiang-Changlun...",
            ),
            _buildRecentLocation("UUM Sintok", "Persiaran Perdana, Kedah..."),

            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "Rides for your every need",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryNavy,
                ),
              ),
            ),

            _buildRideGrid(),
            const SizedBox(
              height: 100,
            ), // Space so content isn't hidden by the nav bar
          ],
        ),
      ),
    );
  }

  // --- UI HELPERS ---

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 20),
      decoration: const BoxDecoration(color: Color(0xFFE0F2FE)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hi, ${userData['username'] ?? 'User'}!",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primaryNavy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text("Schedule a ride for big moments. On time, always."),
              ],
            ),
          ),
          Image.asset(
            'assets/calendar.gif',
            height: 80,
            errorBuilder: (c, e, s) =>
                const Icon(Icons.calendar_month, size: 50, color: primaryNavy),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchTrigger(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                SearchPage(userData: userData), // Send data to Search
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: Colors.red),
              const SizedBox(width: 10),
              const Text(
                "Where to?",
                style: TextStyle(color: Colors.grey, fontSize: 18),
              ),
              const Spacer(),
              _buildLaterBadge(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRideGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.5,
      children: [
        _rideTile("Advance", Colors.blue.shade50, Icons.calendar_today),
        _rideTile("Spacious", Colors.orange.shade50, Icons.directions_car),
        _rideTile("6-seater", Colors.green.shade50, Icons.airport_shuttle),
        _rideTile("Airport", Colors.cyan.shade50, Icons.flight),
      ],
    );
  }

  Widget _rideTile(String title, Color color, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Icon(icon, size: 24, color: primaryNavy),
        ],
      ),
    );
  }

  Widget _buildRecentLocation(String title, String sub) {
    return ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFF1F5F9),
        child: Icon(Icons.location_on, size: 18, color: primaryNavy),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  Widget _buildLaterBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.calendar_today, size: 14, color: primaryNavy),
          SizedBox(width: 5),
          Text("Later", style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
