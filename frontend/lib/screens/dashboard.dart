import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../service/authservice.dart';
import '../service/order_service.dart';
import 'login.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  // --- USER DATA STATE ---
  String fullname = "User";
  String mobile = "No Contact";
  String address = "No Address";
  int? userId;

  bool loading = true;
  List<dynamic> activeOrders = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // --- READ: Load User Data from Token ---
  void loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString("token");

    if (token != null) {
      try {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        if (mounted) {
          setState(() {
            fullname = decodedToken["fullname"] ?? "User";
            mobile = decodedToken["mobile_number"] ?? "No Contact";
            address = decodedToken["address"] ?? "No Address Provided";
            userId = decodedToken["id"];
          });
          fetchActiveOrders();
        }
      } catch (e) {
        print("Token Error: $e");
      }
    }
    if (mounted) setState(() => loading = false);
  }

  void fetchActiveOrders() async {
    if (userId == null) return;
    var orders = await OrderService.getActiveOrders(userId!);
    if (mounted) setState(() => activeOrders = orders);
  }

  // --- LOGOUT MODAL ---
  void _showLogoutModal() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              await AuthService.logout();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const Login()),
                  (route) => false,
                );
              }
            },
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- CRUD LOGIC ---
  void _confirmBooking(int shopId, String serviceType) async {
    Navigator.pop(context); // Close Booking Modal
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()));
    
    // Defaulting weight to 0.0 because the Shop Owner will update this
    bool success = await OrderService.createOrder(
        userId: userId!, shopId: shopId, serviceType: serviceType, weight: 0.0);
    
    if (mounted) Navigator.pop(context); // Close Loading
    if (success) {
      fetchActiveOrders();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Booking requested! Waiting for shop to weigh.")),
      );
    }
  }

  void _handleUpdate(int orderId, String newService) async {
    Navigator.pop(context);
    bool success = await OrderService.updateOrder(orderId, newService, 0.0);
    if (success) fetchActiveOrders();
  }

  void _cancelOrder(int orderId) async {
    bool success = await OrderService.cancelOrder(orderId);
    if (success) fetchActiveOrders();
  }

  // --- MODALS ---

  void _showBookingModal(String shopName, int shopId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Book at $shopName",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.wash)),
              title: const Text("Wash & Dry"),
              onTap: () => _confirmBooking(shopId, "Wash & Dry"),
            ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.dry_cleaning)),
              title: const Text("Dry Clean"),
              onTap: () => _confirmBooking(shopId, "Dry Clean"),
            ),
            const SizedBox(height: 10),
            const Text("Weight and price will be updated by the shop once received.",
                style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showOrderDetailsModal(dynamic order) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
                child: Text("Order Details",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
            const Divider(height: 30),
            _buildDetailRow("Service:", order['service_name']),
            _buildDetailRow("Status:", order['status']),
            // Visual feedback kung wala pang timbang
            _buildDetailRow("Weight:", order['weight'] == 0.0 ? "Waiting for shop..." : "${order['weight']} kg"),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditModal(order);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text("Update"),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: () {
                      Navigator.pop(context);
                      _cancelOrder(order['id']);
                    },
                    icon: const Icon(Icons.cancel, color: Colors.white),
                    label: const Text("Cancel", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showEditModal(dynamic order) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Switch Service",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
                leading: const Icon(Icons.wash, color: Colors.blue),
                title: const Text("Switch to Wash & Dry"),
                onTap: () => _handleUpdate(order['id'], "Wash & Dry")),
            ListTile(
                leading: const Icon(Icons.dry_cleaning, color: Colors.purple),
                title: const Text("Switch to Dry Clean"),
                onTap: () => _handleUpdate(order['id'], "Dry Clean")),
          ],
        ),
      ),
    );
  }

  // --- REUSABLE UI WIDGETS ---

  Widget _buildActiveOrderTracking(dynamic order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStepIcon(Icons.hourglass_empty, "Pending", order['status'] == "Pending"),
                _buildStepIcon(Icons.local_laundry_service, "Washing", order['status'] == "Washing"),
                _buildStepIcon(Icons.air, "Drying", order['status'] == "Drying"),
                _buildStepIcon(Icons.check_circle_outline, "Ready", order['status'] == "Ready"),
              ],
            ),
            const SizedBox(height: 15),
            _buildStatusStepper(order['status']),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6236FF),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => _showOrderDetailsModal(order),
                child: const Text("View Details",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStepIcon(IconData icon, String label, bool isActive) {
    return Column(
      children: [
        Icon(icon, color: isActive ? const Color(0xFF6236FF) : Colors.grey[300], size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: isActive ? Colors.black : Colors.grey, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildStatusStepper(String status) {
    double progress = 0.1;
    if (status == "Washing") progress = 0.4;
    if (status == "Drying") progress = 0.7;
    if (status == "Ready") progress = 1.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(value: progress, backgroundColor: Colors.grey[200], color: const Color(0xFF6236FF), minHeight: 6),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 15)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }

  // --- REMAINING UI (HomeScreen, Header, etc.) ---

  Widget _buildHomeScreen() {
    return RefreshIndicator(
      onRefresh: () async => fetchActiveOrders(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSectionTitle("Active Order Tracking"),
            activeOrders.isEmpty
                ? _buildEmptyActivity()
                : _buildActiveOrderTracking(activeOrders[0]),
            const SizedBox(height: 25),
            _buildSectionTitle("Available Shops"),
            _buildShopCards(),
            const SizedBox(height: 25),
            _buildSectionTitle("Our Services"),
            _buildServiceGrid(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
      decoration: const BoxDecoration(
        color: Color(0xFF6236FF),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 30, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 30)),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fullname, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(mobile, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(address, style: const TextStyle(color: Colors.white, fontSize: 13), overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopCards() {
    return SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.only(left: 20), child: Row(children: [
      _buildShopItem("Laundry Lab", "4.8", 1, Colors.blue),
      _buildShopItem("Bubble Hub", "4.5", 2, Colors.purple),
      _buildShopItem("Quick Clean", "4.9", 3, Colors.orange),
    ]));
  }

  Widget _buildShopItem(String name, String rating, int id, Color color) {
    return GestureDetector(
      onTap: () => _showBookingModal(name, id),
      child: Container(
        margin: const EdgeInsets.only(right: 15, bottom: 5),
        padding: const EdgeInsets.all(15),
        width: 150,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(Icons.store, color: color, size: 20)),
            const SizedBox(height: 15),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text("$rating ⭐", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceGrid() {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: [
      Expanded(child: _buildServiceCard("Quick Wash", Icons.timer, Colors.blue)),
      const SizedBox(width: 15),
      Expanded(child: _buildServiceCard("Ironing", Icons.iron, Colors.orange)),
    ]));
  }

  Widget _buildServiceCard(String title, IconData icon, Color color) {
    return Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [Icon(icon, color: color), const SizedBox(height: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))]));
  }

  Widget _buildSectionTitle(String title) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)));
  }

  Widget _buildEmptyActivity() => const Center(child: Padding(padding: EdgeInsets.all(30), child: Text("No active orders found.", style: TextStyle(color: Colors.grey))));

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [_buildHomeScreen(), const Center(child: Text("Orders")), const Center(child: Text("Inbox")), _buildProfileScreen()];
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(backgroundColor: const Color(0xFF6236FF), elevation: 0, title: const Text("LaundryLink", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      body: loading ? const Center(child: CircularProgressIndicator()) : screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: const Color(0xFF6236FF),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: "Orders"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Inbox"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildProfileScreen() {
    return SingleChildScrollView(child: Column(children: [
      _buildHeader(),
      ListTile(leading: const Icon(Icons.person_outline), title: const Text("Account Details"), subtitle: Text(fullname)),
      ListTile(leading: const Icon(Icons.location_on_outlined), title: const Text("Delivery Address"), subtitle: Text(address)),
      const Divider(),
      ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text("Logout", style: TextStyle(color: Colors.red)), onTap: _showLogoutModal),
    ]));
  }
}