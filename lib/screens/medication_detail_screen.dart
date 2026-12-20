import 'package:flutter/material.dart';
import '../data.dart';
import '../widgets.dart';
import 'add_medication_screen.dart';

// Detail screen: receives the selected Medication through its constructor.
// Pops with: an edited Medication (edit) or the String 'delete' (delete).
class MedicationDetailScreen extends StatelessWidget {
  final Medication medication;
  final String heroTag;

  const MedicationDetailScreen({
    super.key,
    required this.medication,
    required this.heroTag,
  });

  Future<void> edit(BuildContext context) async {
    final result = await Navigator.push<Medication>(
      context,
      MaterialPageRoute(
        builder: (context) => AddMedicationScreen(existing: medication),
      ),
    );
    if (result != null && context.mounted) {
      Navigator.pop(context, result);
    }
  }

  Future<void> confirmDelete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete medication?'),
        content: Text('Remove ${medication.name} from your list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      Navigator.pop(context, 'delete');
    }
  }

  @override
  Widget build(BuildContext context) {
    return medicalPage(Scaffold(
      appBar: AppBar(
        title: Text(medication.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: () => edit(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: 'Delete',
            onPressed: () => confirmDelete(context),
          ),
        ],
      ),
      body: medicalContent(
        ListView(
          padding: const EdgeInsets.all(20),
          children: [
            medicalPhoto('assets/images/medicine_label.png'),
            const SizedBox(height: 16),
            Center(child: MedicineAvatar(heroTag: heroTag, radius: 60)),
            const SizedBox(height: 16),
            Text(
              medication.name,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.scale, color: Colors.teal),
                    title: const Text('Dosage'),
                    subtitle: Text(medication.dosage),
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule, color: Colors.teal),
                    title: const Text('Frequency'),
                    subtitle: Text(medication.frequency),
                  ),
                  ListTile(
                    leading: const Icon(Icons.numbers, color: Colors.teal),
                    title: const Text('RxCUI'),
                    subtitle: Text(medication.rxcui),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back'),
            ),
          ],
        ),
        maxWidth: 720,
      ),
    ));
  }
}
