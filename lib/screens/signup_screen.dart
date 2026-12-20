import 'package:flutter/material.dart';
import '../widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Sign Up screen: 6 validated fields. Creates the account with Firebase Auth
// and saves the caregiver profile in Cloud Firestore (users/{uid}).
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final ageController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  bool hidePassword = true;
  bool hideConfirm = true;
  bool loading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    ageController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  String? validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required';
    if (v.length < 3) return 'Name must be at least 3 characters';
    if (!RegExp(r"^[A-Za-z][A-Za-z .'-]*$").hasMatch(v)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v)) {
      return 'Enter a valid email like name@example.com';
    }
    return null;
  }

  // 10 to 13 digits, optional leading +, spaces and dashes allowed.
  String? validatePhone(String? value) {
    final v = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (v.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\+?\d{10,13}$').hasMatch(v)) {
      return 'Enter a valid phone like 03001234567';
    }
    return null;
  }

  // Number range: 18 to 100.
  String? validateAge(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Age is required';
    final n = int.tryParse(v);
    if (n == null) return 'Age must be a number';
    if (n < 18 || n > 100) return 'Age must be between 18 and 100';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Use at least one letter and one number';
    }
    return null;
  }

  String? validateConfirm(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != passwordController.text) return 'Passwords do not match';
    return null;
  }

  String errorText(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists for that email';
      case 'invalid-email':
        return 'That email address is not valid';
      case 'weak-password':
        return 'That password is too weak';
      case 'operation-not-allowed':
        return 'Email/password sign-up is not enabled in Firebase';
      case 'configuration-not-found':
        return 'Firebase Authentication is not set up for this project';
      case 'network-request-failed':
        return 'No internet connection';
      default:
        final message = e.message?.trim();
        if (message == null ||
            message.isEmpty ||
            message.toLowerCase() == 'error') {
          return 'Sign up failed (${e.code})';
        }
        return '$message (${e.code})';
    }
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);
    try {
      // 1. Create the account in Firebase Authentication.
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      final user = cred.user!;
      await user.updateDisplayName(nameController.text.trim());

      // 2. Save the profile in Cloud Firestore (never store the password).
      bool profileSaved = true;
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'phone': phoneController.text.trim(),
          'age': int.parse(ageController.text.trim()),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {
        profileSaved = false;
      }

      if (!mounted) return;
      showMessage(
        profileSaved
            ? 'Account created. Welcome, ${nameController.text.trim()}!'
            : 'Account created, but the profile could not be saved',
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/dashboard',
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      showMessage(errorText(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return medicalPage(Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: medicalContent(
        SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                medicalPhoto('assets/images/healthcare_photo.png'),
                const SizedBox(height: 20),
                const Text(
                  'Create your account',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tell us a little about yourself.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  validator: validateName,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: validatePhone,
                  decoration: const InputDecoration(
                    labelText: 'Phone number',
                    hintText: 'e.g. 03001234567',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  validator: validateAge,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    prefixIcon: Icon(Icons.cake),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  validator: validatePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidePassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () =>
                          setState(() => hidePassword = !hidePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: confirmController,
                  obscureText: hideConfirm,
                  validator: validateConfirm,
                  decoration: InputDecoration(
                    labelText: 'Confirm password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        hideConfirm ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () => setState(() => hideConfirm = !hideConfirm),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: loading ? null : submit,
                  child: loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create Account'),
                ),
                TextButton(
                  onPressed: () {
                    if (ModalRoute.of(context)?.settings.name == '/signup') {
                      Navigator.pushReplacementNamed(context, '/auth');
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Already have an account? Sign In'),
                ),
              ],
            ),
          ),
        ),
        maxWidth: 520,
      ),
    ));
  }
}
