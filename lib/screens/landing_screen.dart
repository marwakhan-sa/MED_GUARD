import 'package:flutter/material.dart';
import '../widgets.dart';
import 'auth_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // A list of records: (icon, title, text)
    final steps = [
      (
        Icons.search,
        '1. List Medications',
        'Enter all the medicines your loved one takes.',
      ),
      (
        Icons.gpp_maybe,
        '2. Check Interactions',
        'MedGuard compares every pair using the National Library of Medicine.',
      ),
      (
        Icons.auto_awesome,
        '3. Get a Simple Report',
        'Gemini explains the risks in plain language and suggests questions for the doctor.',
      ),
    ];

    return medicalPage(Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/medguard_logo.png', width: 30, height: 30),
            const SizedBox(width: 8),
            const Text('MedGuard'),
          ],
        ),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 600) ...[
            TextButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/landing'),
              child: const Text('Home'),
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/auth'),
              child: const Text('Sign In'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/signup'),
                  child: const Text('Sign Up'),
                ),
              ),
            ),
          ] else
            PopupMenuButton<String>(
              tooltip: 'Navigation',
              icon: const Icon(Icons.menu),
              onSelected: (route) {
                if (route == '/landing') {
                  Navigator.pushReplacementNamed(context, route);
                } else {
                  Navigator.pushNamed(context, route);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: '/landing', child: Text('Home')),
                PopupMenuItem(value: '/auth', child: Text('Sign In')),
                PopupMenuItem(value: '/signup', child: Text('Sign Up')),
              ],
            ),
        ],
      ),
      body: medicalContent(
        SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              medicalPhoto('assets/images/capsule_banner_hd.png'),
              const SizedBox(height: 20),
              const Text(
                'Protect Your Loved Ones From Dangerous Drug Interactions',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'When managing multiple prescriptions from different doctors, dangerous interactions can go unnoticed. MedGuard checks them and gives you immediate, plain-language risk alerts.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthScreen()),
                  );
                },
                child: const Text('Start Free Analysis'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Scroll down to see how it works'),
                    ),
                  );
                },
                child: const Text('Learn More'),
              ),
              const SizedBox(height: 30),
              const Text(
                'How It Works',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              for (final step in steps)
                Card(
                  child: ListTile(
                    leading: Icon(step.$1, color: Colors.teal),
                    title: Text(step.$2),
                    subtitle: Text(step.$3),
                  ),
                ),
              const SizedBox(height: 20),
              const Text(
                'Not a substitute for professional medical advice.\n© 2026 MedGuard',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        maxWidth: 720,
      ),
    ));
  }
}
