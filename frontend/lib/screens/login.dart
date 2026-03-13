import 'package:flutter/material.dart';
import '../service/authservice.dart';
import 'register.dart';
import 'dashboard.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final emailCtrl = TextEditingController(); 
  final passwordCtrl = TextEditingController();

  bool loading = false;
  bool isPasswordVisible = false;

  // --- MODERN MODAL PARA SA ERROR ---
  void _showErrorModal(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.error_outline, color: Color(0xFFD22B2B), size: 28),
              SizedBox(width: 10),
              Text("Login Failed", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(message, style: const TextStyle(fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Try Again", 
                style: TextStyle(color: Color(0xFF6236FF), fontWeight: FontWeight.bold, fontSize: 16)
              ),
            ),
          ],
        );
      },
    );
  }

  // --- LOGIN LOGIC ---
  void login() async {
    // 1. Validation
    if (emailCtrl.text.isEmpty || passwordCtrl.text.isEmpty) {
      _showErrorModal("Please enter your email and password.");
      return;
    }

    setState(() => loading = true);

    try {
      // 2. Tawagin ang AuthService.login
     bool success = await AuthService.login(
        emailCtrl.text.trim(), 
        passwordCtrl.text,
      );

      if (!mounted) return;
      setState(() => loading = false);

      // 3. Handle Result
      if (success) {
        // I-clear ang fields bago lumipat
        emailCtrl.clear();
        passwordCtrl.clear();
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Dashboard()),
        );
      } else {
        _showErrorModal("Invalid email or password. Please check your credentials and try again.");
      }
    } catch (e) {
      setState(() => loading = false);
      _showErrorModal("Connection Error: Hindi makakonekta sa server. Siguraduhing naka-run ang Node.js mo.");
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
              const SizedBox(height: 120),
              // --- LAUNDRYLINK BRANDING ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "LAUNDRY",
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF6236FF), 
                    ),
                  ),
                  Text(
                    "LINK",
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1DB954), 
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 100),
              
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Login",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6236FF),
                  ),
                ),
              ),
              const SizedBox(height: 25),

              // Email Field
              _buildTextField(
                controller: emailCtrl,
                hint: "Email",
                icon: Icons.email_outlined,
              ),
              const SizedBox(height: 20),

              // Password Field
              _buildTextField(
                controller: passwordCtrl,
                hint: "Password",
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // TODO: Implement Forget Password logic
                  },
                  child: const Text(
                    "Forget Password ?",
                    style: TextStyle(color: Color(0xFF6236FF), fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 50),

              // Login Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: loading ? null : login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC08CFF), 
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          "Log in",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              ),
              const SizedBox(height: 30),

              // Sign Up Link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have account ? ", style: TextStyle(color: Colors.black54)),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const Register()));
                    },
                    child: const Text(
                      "Sign Up",
                      style: TextStyle(color: Color(0xFF6236FF), fontWeight: FontWeight.bold),
                    ),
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

  // --- REUSABLE TEXTFIELD BUILDER ---
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? !isPasswordVisible : false,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.black54),
        suffixIcon: isPassword 
          ? IconButton(
              icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off),
              onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
            ) 
          : null,
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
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