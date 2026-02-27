import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'waiting_page.dart';
import 'payment_page.dart'; // Ensure you create this file

class BookingHistoryPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  const BookingHistoryPage({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "My Bookings",
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Supabase.instance.client
            .from('bookings')
            .stream(primaryKey: ['id'])
            .eq('passenger_id', userData['id']),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _buildErrorState(snapshot.error.toString());
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final bookings = snapshot.data!;
          if (bookings.isEmpty) return _buildEmptyState();

          bookings.sort((a, b) => (b['created_at'] ?? '').compareTo(a['created_at'] ?? ''));

          return ListView.builder(
            itemCount: bookings.length,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemBuilder: (context, index) {
              final item = bookings[index];
              return _buildBookingCard(context, item);
            },
          );
        },
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, Map<String, dynamic> item) {
    final status = item['status'] ?? 'pending';
    final date = DateTime.tryParse(item['created_at'] ?? '') ?? DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(date);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => status == 'pending' ? _navigateToWaitingPage(context, item) : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formattedDate, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
                  _buildStatusBadge(status),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Column(
                    children: [
                      const Icon(Icons.radio_button_checked, color: Colors.blue, size: 18),
                      Container(width: 2, height: 30, color: Colors.grey[200]),
                      const Icon(Icons.location_on, color: Colors.redAccent, size: 18),
                    ],
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _locationText("From", item['pickup_address'] ?? "Current Location"),
                        const SizedBox(height: 18),
                        _locationText("To", item['destination_address'] ?? "Unknown Destination"),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Divider(height: 1)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Total Price", style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(
                        "RM ${item['total_price']}",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A)),
                      ),
                    ],
                  ),
                  _buildActionButton(context, item, status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, Map<String, dynamic> item, String status) {
    final String normalizedStatus = status.toLowerCase().trim();

    // 1. PENDING: User can cancel
    if (normalizedStatus == 'pending') {
      return ElevatedButton(
        onPressed: () => _cancelRide(context, item['id']),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red[50],
          foregroundColor: Colors.red,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text("Cancel Ride", style: TextStyle(fontWeight: FontWeight.bold)),
      );
    }

    // 2. PICKED UP or COMPLETED: Show Pay Now button
    else if (normalizedStatus == 'picked_up' || normalizedStatus == 'completed') {
      return ElevatedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => PaymentPage(
                  bookingData: item,
                  userData: userData
              )
          ),
        ),
        icon: const Icon(Icons.account_balance_wallet_rounded, size: 18),
        label: const Text("Pay Now"),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      );
    }

    // 3. PAID: The button is now "Disabled" and replaced with a Success Badge
    else if (normalizedStatus == 'paid') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.green.shade700, size: 18),
            const SizedBox(width: 8),
            Text(
              "Payment Done",
              style: TextStyle(
                color: Colors.green.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
  // Helper UI/Logic methods...
  Widget _locationText(String label, String address) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    final String normalized = status.toLowerCase().trim();

    Color color;
    String label = status.toUpperCase();

    switch (normalized) {
      case 'pending':
        color = Colors.orange;
        break;
      case 'picked_up':
        color = Colors.purple;
        break;
      case 'completed':
        color = Colors.blue;
        break;
      case 'paid':
        color = Colors.green;
        label = "PAID & DONE";
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 10,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  void _navigateToWaitingPage(BuildContext context, Map<String, dynamic> item) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => WaitingDriverPage(bookingData: item)));
  }

  Future<void> _cancelRide(BuildContext context, dynamic id) async { /* Cancel logic */ }
  Widget _buildEmptyState() => const Center(child: Text("No bookings yet"));
  Widget _buildErrorState(String err) => Center(child: Text("Error: $err"));
}