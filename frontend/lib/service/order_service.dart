import 'dart:convert';
import 'package:http/http.dart' as http;

class OrderService {
  static const String baseUrl = "http://192.168.1.4:5000/api/orders"; 

  // CREATE
  static Future<bool> createOrder({required int userId, required int shopId, required String serviceType, required double weight}) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/add"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_id": userId, "shop_id": shopId, "service_type": serviceType, "weight": weight}),
      );
      return res.statusCode == 201;
    } catch (e) { return false; }
  }

  // READ
  static Future<List<dynamic>> getActiveOrders(int userId) async {
    try {
      final res = await http.get(Uri.parse("$baseUrl/$userId"));
      return res.statusCode == 200 ? jsonDecode(res.body) : [];
    } catch (e) { return []; }
  }

  // UPDATE
  static Future<bool> updateOrder(int orderId, String newService, double newWeight) async {
    try {
      final res = await http.put(
        Uri.parse("$baseUrl/update/$orderId"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"service_name": newService, "weight": newWeight}),
      );
      return res.statusCode == 200;
    } catch (e) { return false; }
  }

  // DELETE
  static Future<bool> cancelOrder(int orderId) async {
    try {
      final res = await http.delete(Uri.parse("$baseUrl/cancel/$orderId"));
      return res.statusCode == 200;
    } catch (e) { return false; }
  }
}