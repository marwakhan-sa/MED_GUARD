import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'data.dart';

Widget medicalPage(Widget child) {
  return DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFC9ECE5), Color(0xFFF5FBFA), Color(0xFFD9EAF5)],
        stops: [0, 0.52, 1],
      ),
    ),
    child: child,
  );
}

Widget medicalContent(Widget child, {double maxWidth = 720}) {
  return Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

Widget medicalPhoto(String asset) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: Image.asset(
      asset,
      width: double.infinity,
      height: 180,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    ),
  );
}

class MedicineAvatar extends StatelessWidget {
  final String? heroTag;
  final double radius;

  const MedicineAvatar({super.key, this.heroTag, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: Colors.teal.shade50,
      backgroundImage: const AssetImage('assets/images/medicine.png'),
    );
    if (heroTag == null) return avatar;
    return Hero(tag: heroTag!, child: avatar);
  }
}

class MedicationCard extends StatelessWidget {
  final Medication medication;
  final String? heroTag;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const MedicationCard({
    super.key,
    required this.medication,
    this.heroTag,
    this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: MedicineAvatar(heroTag: heroTag),
        title: Text(
          medication.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${medication.dosage} · ${medication.frequency}\nRxCUI: ${medication.rxcui}',
        ),
        isThreeLine: true,
        trailing: onRemove == null
            ? null
            : IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove',
                onPressed: onRemove,
              ),
      ),
    );
  }
}

class SeverityBadge extends StatelessWidget {
  final String level;

  const SeverityBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    Color color = Colors.green;
    if (level == 'High') {
      color = Colors.red;
    } else if (level == 'Moderate') {
      color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        level,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const SectionCard({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void goTo(BuildContext context, String route) {
    final nav = Navigator.of(context);
    final current = ModalRoute.of(context)?.settings.name;
    nav.pop(); 
    if (current == route) return;

    if (route == '/dashboard') {
      nav.pushNamedAndRemoveUntil(route, (r) => false);
    } else {
      nav.pushNamedAndRemoveUntil(route, ModalRoute.withName('/dashboard'));
    }
  }

  Future<void> signOut(BuildContext context) async {
    final nav = Navigator.of(context);
    await FirebaseAuth.instance.signOut();
    nav.pushNamedAndRemoveUntil('/landing', (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final current = ModalRoute.of(context)?.settings.name;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF075753), Color(0xFF087F79)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Text(
              'MedGuard',
              style: TextStyle(color: Colors.white, fontSize: 28),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            selected: current == '/dashboard',
            onTap: () => goTo(context, '/dashboard'),
          ),
          ListTile(
            leading: const Icon(Icons.medication),
            title: const Text('Medication Checker'),
            selected: current == '/checker',
            onTap: () => goTo(context, '/checker'),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('History'),
            selected: current == '/history',
            onTap: () => goTo(context, '/history'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign Out'),
            onTap: () => signOut(context),
          ),
        ],
      ),
    );
  }
}