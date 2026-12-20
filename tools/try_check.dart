import 'package:medguard_ai/data.dart';
import 'package:medguard_ai/interaction_checker.dart';

Medication m(String n) => Medication(name: n, dosage: '', frequency: '', rxcui: 'N/A');

Future<void> main() async {
  for (final set in [
    ['Warfarin', 'Advil'],
    ['Tramadol', 'Sertraline'],
    ['Xanax', 'Tramadol'],
    ['Warfarin 5mg', 'Aspirin', 'Lisinopril'],
    ['Metformin', 'Atorvastatin'],
    ['Advil', 'Ibuprofen'],
    ['Simvastatin', 'Clarithromycin'],
  ]) {
    final r = await analyze(set.map(m).toList());
    print('=== ${set.join(' + ')} -> ${r.severity}');
    for (final i in r.interactions) {
      print('  [${i.severity}] ${i.drugs}: ${i.detail}');
    }
    print('  summary: ${r.summary}');
  }
}
