import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
 // backend api 
 static const String baseUrl = "http://192.168.1.4:5000/api/auth";

   static Future<bool> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        String token = data["token"]; 

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);

        return true;
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  // REGISTER 
  static Future<bool> register({
    required String fullname,
    required String email,
    required String password,
    required String mobileNumber,
    required String address,
  }) async {
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "fullname": fullname,      //
          "email": email,            //
          "password": password,      //
          "mobile_number": mobileNumber, //
          "address": address,        //
        }),
      );
      
      // I-check kung successful (201 Created o 200 OK)
      return res.statusCode == 201 || res.statusCode == 200;
    } catch (e) {
      print("Register Error: $e");
      return false;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") != null;
  }
}