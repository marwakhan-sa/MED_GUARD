import 'package:flutter/material.dart';
import '../data.dart';
import '../interaction_checker.dart';
import '../medication_service.dart';
import '../widgets.dart';
import 'add_medication_screen.dart';
import 'medication_detail_screen.dart';
import 'results_screen.dart';

// Main list screen: medicines are saved in Cloud Firestore (add / edit / delete).
class CheckerScreen extends StatefulWidget {
  const CheckerScreen({super.key});

  @override
  State<CheckerScreen> createState() => _CheckerScreenState();
}

class _CheckerScreenState extends State<CheckerScreen> {
  final service = MedicationService();
  late final Stream<List<Medication>> medsStream = service.getMedications();
  String searchText = '';
  bool checking = false; // true while the online check runs

  void showMessage(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  // Runs a Firestore action, then shows a message (or an error message)
  Future<void> run(
    Future<void> action,
    String message, {
    SnackBarAction? undo,
  }) async {
    try {
      await action;
      if (!mounted) return;
      showMessage(message, action: undo);
    } catch (e) {
      print('Save error: $e');
      if (!mounted) return;
      showMessage('Something went wrong: $e');
    }
  }

  Future<void> addMedicine() async {
    final result = await Navigator.push<Medication>(
      context,
      MaterialPageRoute(builder: (context) => const AddMedicationScreen()),
    );
    if (!mounted || result == null) return;
    run(service.addMedication(result), '${result.name} added');
  }

  // The detail screen sends back an edited Medication or the word 'delete'
  Future<void> openDetail(Medication med) async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(
        builder: (context) => MedicationDetailScreen(
          medication: med,
          heroTag: 'med-${med.id}',
        ),
      ),
    );
    if (!mounted || result == null) return;

    if (result is Medication) {
      run(service.updateMedication(result), '${result.name} updated');
    } else if (result == 'delete') {
      removeMedicine(med);
    }
  }

  void removeMedicine(Medication med) {
    run(
      service.deleteMedication(med),
      '${med.name} removed',
      undo: SnackBarAction(
        label: 'UNDO',
        onPressed: () => service.restoreMedication(med),
      ),
    );
  }

  Future<void> checkInteractions() async {
    final meds = await service.getMedications().first;
    if (!mounted) return;
    if (meds.length < 2) {
      showMessage('Add at least two medicines');
      return;
    }
    setState(() => checking = true);
    final AnalysisRecord record;
    try {
      record = await analyze(meds); // RxNav + openFDA, see interaction_checker.dart
    } catch (e) {
      print('Check error: $e');
      if (mounted) showMessage('Could not check interactions: $e');
      return;
    } finally {
      if (mounted) setState(() => checking = false);
    }
    if (!mounted) return;
    history.insert(0, record); // saved in memory for the History screen
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ResultsScreen(record: record)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return medicalPage(Scaffold(
      appBar: AppBar(
        title: const Text('Medication Checker'),
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: addMedicine,
        tooltip: 'Add medicine',
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: checking ? null : checkInteractions,
            child: checking
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('Checking FDA labels...'),
                    ],
                  )
                : const Text('Check Interactions'),
          ),
        ),
      ),
      body: medicalContent(
        Column(
          children: [
            if (MediaQuery.viewInsetsOf(context).bottom == 0 &&
                MediaQuery.sizeOf(context).height > 550)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: medicalPhoto('assets/images/capsule_banner_hd.png'),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search your medicines...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() {
                    searchText = value.trim().toLowerCase();
                  });
                },
              ),
            ),
            Expanded(
              child: StreamBuilder<List<Medication>>(
                stream: medsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    print('Firestore error: ${snapshot.error}');
                    return Center(
                      child: Text('Could not load your medicines.\n${snapshot.error}'),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
  
                  final meds = snapshot.data!
                      .where((m) => m.name.toLowerCase().contains(searchText))
                      .toList();
  
                  if (meds.isEmpty) {
                    return Center(
                      child: Text(
                        searchText.isEmpty
                            ? 'No medicines yet. Tap + to add one.'
                            : 'No medicine matches "$searchText".',
                      ),
                    );
                  }
  
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 90),
                    itemCount: meds.length,
                    itemBuilder: (context, index) {
                      final med = meds[index];
                      return MedicationCard(
                        medication: med,
                        heroTag: 'med-${med.id}',
                        onTap: () => openDetail(med),
                        onRemove: () => removeMedicine(med),
                      );
                    },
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
