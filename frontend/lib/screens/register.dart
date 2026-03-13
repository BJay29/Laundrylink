import 'package:flutter/material.dart';
import '../service/authservice.dart'; //

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final fullnameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final mobileCtrl = TextEditingController();
  final addressCtrl = TextEditingController();

  bool loading = false;
  bool isPasswordVisible = false;

  // --- MODAL FUNCTION ---
  // Ito ang lalabas na pop-up para sa Success o Error
  void _showModal(String title, String message, bool isSuccess) {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          title, 
          style: TextStyle(
            color: isSuccess ? Colors.green : Colors.red, 
            fontWeight: FontWeight.bold
          )
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Isasara ang modal
              if (isSuccess) {
                Navigator.pop(context); // Babalik sa Login page kapag success
              }
            },
            child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  // --- REGISTER LOGIC ---
  void register() async {
    // 1. Validation: Lahat dapat may laman
    if (fullnameCtrl.text.isEmpty || 
        emailCtrl.text.isEmpty || 
        passwordCtrl.text.isEmpty || 
        mobileCtrl.text.isEmpty || 
        addressCtrl.text.isEmpty) {
      _showModal("Missing Info", "Please fill in all fields to create an account.", false);
      return;
    }

    setState(() => loading = true);

    try {
      // 2. Tawagin ang updated AuthService
      bool success = await AuthService.register(
        fullname: fullnameCtrl.text,
        email: emailCtrl.text,
        password: passwordCtrl.text,
        mobileNumber: mobileCtrl.text,
        address: addressCtrl.text,
      );

      if (!mounted) return;
      setState(() => loading = false);

      // 3. Ipakita ang Resulta gamit ang Modal
      if (success) {
        _showModal("Success!", "Account created successfully! You can now log in.", true);
      } else {
        _showModal("Registration Failed", "Email might already be taken or server is down.", false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _showModal("Error", "An unexpected error occurred: $e", false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 35),
          child: Column(
            children: [
              const SizedBox(height: 80),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text("LAUNDRY", style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF6236FF))),
                  Text("LINK", style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF1DB954))),
                ],
              ),
              const SizedBox(height: 50),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("Create an Account", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF6236FF))),
              ),
              const SizedBox(height: 20),
              _buildTextField(fullnameCtrl, "Fullname", Icons.account_circle_outlined),
              const SizedBox(height: 15),
              _buildTextField(emailCtrl, "Email", Icons.email_outlined),
              const SizedBox(height: 15),
              _buildTextField(passwordCtrl, "Password", Icons.lock_outline, isPassword: true),
              const SizedBox(height: 15),
              _buildTextField(mobileCtrl, "Mobile Number", Icons.phone_outlined),
              const SizedBox(height: 15),
              _buildTextField(addressCtrl, "Address", Icons.location_on_outlined),
              const SizedBox(height: 40),
              
              // REGISTER BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: loading ? null : register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC08CFF), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Create Account", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? ", style: TextStyle(color: Colors.black54)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text("Login", style: TextStyle(color: Color(0xFF6236FF), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- TEXTFIELD BUILDER ---
  Widget _buildTextField(TextEditingController ctrl, String hint, IconData icon, {bool isPassword = false}) {
    return TextField(
      controller: ctrl,
      obscureText: isPassword && !isPasswordVisible,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.black54),
        suffixIcon: isPassword ? IconButton(
          icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
        ) : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFAD7BFF), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF6236FF), width: 2),
        ),
      ),
    );
  }
}