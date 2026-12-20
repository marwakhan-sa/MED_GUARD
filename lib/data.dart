// All the sample data and entity classes of the app live in this file.
// Assignment 3: data is kept in memory (Lists of entity objects).

// ---------------------------------------------------------------------------
// Entity classes
// ---------------------------------------------------------------------------

class Medication {
  final String? id; // Firestore document id (null for dummy data)
  final String name;
  final String dosage;
  final String frequency;
  final String rxcui;

  const Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.rxcui,
  });

  // Object -> Map (for Firestore)
  Map<String, dynamic> toMap() => {
        'name': name,
        'dosage': dosage,
        'frequency': frequency,
        'rxcui': rxcui,
      };

  // Map -> Object (the id comes from the Firestore document)
  factory Medication.fromMap(Map<String, dynamic> map, {String? id}) =>
      Medication(
        id: id,
        name: map['name'] ?? '',
        dosage: map['dosage'] ?? '',
        frequency: map['frequency'] ?? '',
        rxcui: map['rxcui'] ?? 'N/A',
      );
}

class Interaction {
  final String drugs;
  final String severity; // High / Moderate / Low
  final String detail; // why it was flagged (e.g. a line of the FDA label)

  const Interaction({
    required this.drugs,
    required this.severity,
    this.detail = '',
  });
}

// One saved medication check (shown on History and Results screens).
class AnalysisRecord {
  final String date;
  final String severity;
  final List<Medication> medications;
  final String summary;
  final List<Interaction> interactions;
  final List<String> questions;

  const AnalysisRecord({
    required this.date,
    required this.severity,
    required this.medications,
    required this.summary,
    required this.interactions,
    required this.questions,
  });
}

// ---------------------------------------------------------------------------
// Dummy data
// ---------------------------------------------------------------------------

const List<Medication> cardioMeds = [
  Medication(name: 'Warfarin', dosage: '5 mg', frequency: 'Once daily', rxcui: '11289'),
  Medication(name: 'Aspirin', dosage: '81 mg', frequency: 'Once daily', rxcui: '1191'),
  Medication(name: 'Ibuprofen', dosage: '400 mg', frequency: 'As needed', rxcui: '5640'),
  Medication(name: 'Lisinopril', dosage: '10 mg', frequency: 'Once daily', rxcui: '29046'),
];

const List<Medication> neuroMeds = [
  Medication(name: 'Tramadol', dosage: '50 mg', frequency: 'As needed', rxcui: '10689'),
  Medication(name: 'Xanax', dosage: '0.5 mg', frequency: 'As needed', rxcui: '11170'),
  Medication(name: 'Sertraline', dosage: '50 mg', frequency: 'Once daily', rxcui: '36437'),
];

// Main list of the Medication Checker screen: 6 dummy objects (>= 5).
final List<Medication> sampleMeds = [
  const Medication(name: 'Warfarin', dosage: '5 mg', frequency: 'Once daily', rxcui: '11289'),
  const Medication(name: 'Aspirin', dosage: '81 mg', frequency: 'Once daily', rxcui: '1191'),
  const Medication(name: 'Ibuprofen', dosage: '400 mg', frequency: 'As needed', rxcui: '5640'),
  const Medication(name: 'Lisinopril', dosage: '10 mg', frequency: 'Once daily', rxcui: '29046'),
  const Medication(name: 'Metformin', dosage: '500 mg', frequency: 'Twice daily', rxcui: '6809'),
  const Medication(name: 'Atorvastatin', dosage: '20 mg', frequency: 'Once daily', rxcui: '83367'),
];

// Analysis history: 2 dummy records, new checks are inserted at index 0.
final List<AnalysisRecord> history = [
  const AnalysisRecord(
    date: 'Oct 14, 2026 · 09:24 AM',
    severity: 'High',
    medications: cardioMeds,
    summary:
        'Combining Warfarin, Aspirin and Ibuprofen multiplies the risk of serious bleeding events and outweighs the intended cardioprotective benefit.',
    interactions: [
      Interaction(drugs: 'Aspirin + Warfarin', severity: 'High'),
      Interaction(drugs: 'Ibuprofen + Warfarin', severity: 'High'),
      Interaction(drugs: 'Aspirin + Ibuprofen', severity: 'Moderate'),
    ],
    questions: [
      'Is it safe to keep taking Ibuprofen alongside Warfarin and Aspirin, or should we switch to a different pain reliever?',
      'Should we add a stomach-protecting medicine (like a PPI) to lower the bleeding risk?',
      'How often should we check INR and kidney function now that three clotting-related medicines are combined?',
    ],
  ),
  const AnalysisRecord(
    date: 'Oct 9, 2026 · 06:41 PM',
    severity: 'Moderate',
    medications: neuroMeds,
    summary:
        'Tramadol, Xanax and Sertraline together increase sedation and can raise serotonin levels, so the cumulative central nervous system risk is meaningful.',
    interactions: [
      Interaction(drugs: 'Tramadol + Xanax', severity: 'Moderate'),
      Interaction(drugs: 'Tramadol + Sertraline', severity: 'Moderate'),
    ],
    questions: [
      'Can the Tramadol dose be lowered or replaced given the sedating effect?',
      'What symptoms of serotonin syndrome should we watch for at home?',
      'Should we avoid driving or using stairs while these are taken together?',
    ],
  ),
];

// ---------------------------------------------------------------------------
// Offline backup list. The real check (RxNav + openFDA) is in
// interaction_checker.dart; this list is only used when a medicine could not
// be looked up online, and as a minimum for these well-known pairs.
// ---------------------------------------------------------------------------

const List<(String, String, String)> knownPairs = [
  ('warfarin', 'aspirin', 'High'),
  ('warfarin', 'ibuprofen', 'High'),
  ('aspirin', 'ibuprofen', 'Moderate'),
  ('lisinopril', 'ibuprofen', 'Moderate'),
  ('tramadol', 'alprazolam', 'Moderate'),
  ('tramadol', 'sertraline', 'Moderate'),
  ('sertraline', 'aspirin', 'Moderate'),
];

// A few brand names, so the offline list still works without internet.
const Map<String, String> offlineBrandNames = {
  'xanax': 'alprazolam',
  'advil': 'ibuprofen',
  'motrin': 'ibuprofen',
  'coumadin': 'warfarin',
  'jantoven': 'warfarin',
  'zoloft': 'sertraline',
  'ultram': 'tramadol',
  'zestril': 'lisinopril',
  'prinivil': 'lisinopril',
  'glucophage': 'metformin',
  'lipitor': 'atorvastatin',
};

// Severity of a pair in the offline list, or null if it is not listed.
String? offlineSeverity(String a, String b) {
  for (final p in knownPairs) {
    if ((p.$1 == a && p.$2 == b) || (p.$1 == b && p.$2 == a)) return p.$3;
  }
  return null;
}

String formatNow() {
  final n = DateTime.now();
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final h12 = n.hour % 12 == 0 ? 12 : n.hour % 12;
  final mm = n.minute.toString().padLeft(2, '0');
  final ap = n.hour >= 12 ? 'PM' : 'AM';
  return '${months[n.month - 1]} ${n.day}, ${n.year} · '
      '${h12.toString().padLeft(2, '0')}:$mm $ap';
}
