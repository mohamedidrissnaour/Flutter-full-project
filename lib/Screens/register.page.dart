import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class RegisterPage extends StatefulWidget {
  RegisterPage({super.key});

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  @override
  State<RegisterPage> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _passHidden = true;
  bool _confirmHidden = true;

  void _togglePass() => setState(() => _passHidden = !_passHidden);
  void _toggleConfirm() => setState(() => _confirmHidden = !_confirmHidden);

  @override
  void dispose() {
    widget._nameController.dispose();
    widget._emailController.dispose();
    widget._passwordController.dispose();
    widget._confirmPassController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------
  // 🔥 SIGNUP METHOD (corrigée)
  // ----------------------------------------------------
  Future<void> SignUp(BuildContext context) async {
    if (!_formKey.currentState!.validate()) return;

    try {
      UserCredential userCredential =
          await widget._auth.createUserWithEmailAndPassword(
        email: widget._emailController.text.trim(),
        password: widget._passwordController.text.trim(),
      );

      if (userCredential.user != null) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } on FirebaseAuthException catch (e) {
      if (e.code.contains("weak-password")) {
        Fluttertoast.showToast(
            msg: "Votre mot de passe doit contenir au moins 6 caractères");
      }
      if (e.code.contains("invalid-email")) {
        Fluttertoast.showToast(msg: "Votre email n'a pas un format valide");
      }
      if (e.code.contains("email-already-in-use")) {
        Fluttertoast.showToast(msg: "Cette adresse email est déjà utilisée");
      }
      print(e);
    }
  }

  // ----------------------------------------------------
  // 🔥 VALIDATIONS
  // ----------------------------------------------------
  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    const emailPattern = r'^[^@]+@[^@]+\.[^@]+$';
    final regex = RegExp(emailPattern);
    if (!regex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validatePass(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirm(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != widget._passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // ----------------------------------------------------
  // 🔥 UI
  // ----------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        centerTitle: true,
        title: const Text(
          "Register Page",
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 30),
              Image.asset(
                "images/ana.png",
                height: 120,
                width: 120,
              ),
              const SizedBox(height: 10),
              const Text(
                "Create your account",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  color: Colors.indigo,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),

              // Full Name
              TextFormField(
                controller: widget._nameController,
                textInputAction: TextInputAction.next,
                validator: _validateName,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Your name',
                  prefixIcon: const Icon(Icons.person, color: Colors.deepOrange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Email
              TextFormField(
                controller: widget._emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: _validateEmail,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'Adresse Email',
                  prefixIcon: const Icon(Icons.email, color: Colors.deepOrange),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: widget._passwordController,
                obscureText: _passHidden,
                textInputAction: TextInputAction.next,
                validator: _validatePass,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  hintText: 'Entrez votre mot de passe',
                  prefixIcon: const Icon(Icons.lock, color: Colors.deepOrange),
                  suffixIcon: IconButton(
                    onPressed: _togglePass,
                    icon: Icon(
                      _passHidden ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Confirm Password
              TextFormField(
                controller: widget._confirmPassController,
                obscureText: _confirmHidden,
                validator: _validateConfirm,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  hintText: 'Re-enter your password',
                  prefixIcon:
                      const Icon(Icons.lock_outline, color: Colors.deepOrange),
                  suffixIcon: IconButton(
                    onPressed: _toggleConfirm,
                    icon: Icon(
                      _confirmHidden ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Register Button
              ElevatedButton(
                onPressed: () => SignUp(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.cyan,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Register',
                  style: TextStyle(color: Colors.indigo, fontSize: 30),
                ),
              ),

              const SizedBox(height: 20),

              // Go to Login
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: const Text(
                  "Already have an account? Login",
                  style: TextStyle(color: Colors.teal, fontSize: 15),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
