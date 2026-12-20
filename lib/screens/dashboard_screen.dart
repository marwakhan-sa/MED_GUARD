import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data.dart';
import '../widgets.dart';
import 'results_screen.dart';

// The first screen the user sees after logging in.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Open a named route, then refresh this screen when the user comes back
  // (a new analysis may have been added to history).
  void open(String route) {
    Navigator.pushNamed(context, route).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final AnalysisRecord? last = history.isEmpty ? null : history.first;
    final String name = FirebaseAuth.instance.currentUser?.displayName ?? '';

    return medicalPage(Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      drawer: const AppDrawer(),
      body: medicalContent(
        ListView(
          padding: const EdgeInsets.all(20),
          children: [
            medicalPhoto('assets/images/blue_pharmacy_hd.png'),
            const SizedBox(height: 16),
            Text(
              name.isEmpty ? 'Welcome back!' : 'Welcome back, $name!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('What would you like to do today?'),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                leading: const Icon(Icons.medication, color: Colors.teal),
                title: const Text('Medication Checker'),
                subtitle: const Text('Add medicines and check for interactions'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => open('/checker'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.history, color: Colors.teal),
                title: const Text('Analysis History'),
                subtitle: const Text('See your previous medication checks'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => open('/history'),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'LAST ANALYSIS',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (last == null)
              const Card(
                child: ListTile(title: Text('No analyses yet.')),
              )
            else
              Card(
                child: ListTile(
                  title: Text(
                    last.medications.map((m) => m.name).join(', '),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(last.date),
                  trailing: SeverityBadge(level: last.severity),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ResultsScreen(record: last),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
        maxWidth: 720,
      ),
    ));
  }
}
