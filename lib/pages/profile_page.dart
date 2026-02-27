import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome_page.dart';
import 'home_page.dart';
import 'edit_profile_page.dart';
import 'booking_history_page.dart';
import 'message_page.dart';

class ProfilePage extends StatefulWidget {
  final Map<String, dynamic> passengerData;
  const ProfilePage({super.key, required this.passengerData});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _selectedIndex = 0;
  late Map<String, dynamic> _currentData;

  static const primaryNavy = Color(0xFF1E3A8A);
  static const accentAzure = Color(0xFF3B82F6);
  static const bgGray = Color(0xFFF1F5F9);

  @override
  void initState() {
    super.initState();
    _currentData = widget.passengerData;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgGray,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          TransportHomePage(userData: _currentData),
          BookingHistoryPage(userData: _currentData),
          _buildMessageTab(),
          _buildProfileTabContent(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- MESSAGE TAB LOGIC ---

  Widget _buildMessageTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      // Find the latest booking belonging to this passenger
      future: Supabase.instance.client
          .from('bookings')
          .select('id')
          .eq('passenger_id', _currentData['id'])
          .order('created_at', ascending: false)
          .limit(1),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0D47A1)));
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error loading chat: ${snapshot.error}"));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildNoMessagesUI(); // Show this if they have never booked a ride
        }

        // We found the latest booking ID
        final String bId = snapshot.data![0]['id'].toString();

        // Pass the user map and the booking ID to the MessagePage
        return MessagePage(userData: _currentData, bookingId: bId);
      },
    );
  }

  Widget _buildNoMessagesUI() {
    return Container(
      color: Colors.white,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: const BoxDecoration(
              color: bgGray,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.forum_outlined, size: 60, color: Colors.black26),
          ),
          const SizedBox(height: 24),
          const Text(
            "No Active Chats",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryNavy),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "Once a driver accepts your request, you'll be able to coordinate with them here.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14, height: 1.5),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => _onItemTapped(0),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryNavy,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text("Find a Ride", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- PROFILE TAB CONTENT ---

  Widget _buildProfileTabContent() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: AnimationLimiter(
            child: ListView(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: 600),
                childAnimationBuilder: (widget) => SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(child: widget),
                ),
                children: [
                  _buildBalanceCard(),
                  const SizedBox(height: 25),
                  _buildSectionLabel("ACCOUNT OVERVIEW"),
                  const SizedBox(height: 10),
                  _buildInfoCard(),
                  const SizedBox(height: 25),
                  _buildSectionLabel("ACTIVITY"),
                  const SizedBox(height: 10),
                  _buildActivityCard(),
                  const SizedBox(height: 30),
                  _buildSignOutBtn(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, left: 25, right: 25, bottom: 40),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryNavy, accentAzure],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(bottomRight: Radius.circular(50)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: const Icon(Icons.person, color: Colors.white, size: 35),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hi, ${_currentData['username']}!",
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  "UUM Passenger",
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => EditProfilePage(passengerData: _currentData)),
            ),
            icon: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: primaryNavy.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: accentAzure.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.account_balance_wallet, color: accentAzure),
          ),
          const SizedBox(width: 15),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("UUM Pay", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text("Tap to top up", style: TextStyle(color: accentAzure, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
          const Spacer(),
          const Text("RM 0.00", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: primaryNavy)),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          _infoTile(Icons.alternate_email_rounded, "Email", _currentData['gmail'] ?? 'N/A'),
          _infoTile(Icons.phone_iphone_rounded, "Phone", _currentData['phone_number'] ?? 'N/A'),
          _infoTile(Icons.cake_rounded, "Age", "${_currentData['age'] ?? '??'} Years"),
        ],
      ),
    );
  }

  Widget _buildActivityCard() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          _infoTile(Icons.history_rounded, "Ride History", "View your past trips"),
          _infoTile(Icons.star_outline_rounded, "My Ratings", "4.9 Average Rating"),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: primaryNavy, size: 22),
      title: Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.black26),
    );
  }

  Widget _buildSectionLabel(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: primaryNavy, letterSpacing: 1.2)),
  );

  Widget _buildSignOutBtn() {
    return Center(
      child: TextButton.icon(
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('saved_identifier');
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const WelcomePage()), (r) => false);
        },
        icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
        label: const Text("SIGN OUT", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onItemTapped,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: primaryNavy,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.assignment_rounded), label: 'Bookings'),
        BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'Messages'),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
      ],
    );
  }
}