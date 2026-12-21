import 'data.dart';
import 'openfda_service.dart';
import 'rxnav_service.dart';

const Map<String, List<String>> _drugClasses = {
  'ibuprofen': ['nsaids', 'nsaid', 'nonsteroidal anti-inflammatory'],
  'naproxen': ['nsaids', 'nsaid', 'nonsteroidal anti-inflammatory'],
  'diclofenac': ['nsaids', 'nsaid', 'nonsteroidal anti-inflammatory'],
  'celecoxib': ['nsaids', 'nsaid', 'nonsteroidal anti-inflammatory'],
  'meloxicam': ['nsaids', 'nsaid', 'nonsteroidal anti-inflammatory'],
  'aspirin': ['salicylates', 'antiplatelet', 'nsaids', 'nsaid'],
  'clopidogrel': ['antiplatelet'],
  'warfarin': ['anticoagulants', 'anticoagulant', 'vitamin k antagonist'],
  'apixaban': ['anticoagulants', 'anticoagulant'],
  'rivaroxaban': ['anticoagulants', 'anticoagulant'],
  'heparin': ['anticoagulants', 'anticoagulant'],
  'sertraline': ['ssris', 'ssri', 'selective serotonin reuptake inhibitor', 'serotonergic'],
  'fluoxetine': ['ssris', 'ssri', 'selective serotonin reuptake inhibitor', 'serotonergic'],
  'citalopram': ['ssris', 'ssri', 'selective serotonin reuptake inhibitor', 'serotonergic'],
  'escitalopram': ['ssris', 'ssri', 'selective serotonin reuptake inhibitor', 'serotonergic'],
  'paroxetine': ['ssris', 'ssri', 'selective serotonin reuptake inhibitor', 'serotonergic'],
  'venlafaxine': ['snris', 'snri', 'serotonergic'],
  'duloxetine': ['snris', 'snri', 'serotonergic'],
  'tramadol': ['opioids', 'opioid', 'serotonergic'],
  'oxycodone': ['opioids', 'opioid'],
  'morphine': ['opioids', 'opioid'],
  'codeine': ['opioids', 'opioid'],
  'hydrocodone': ['opioids', 'opioid'],
  'alprazolam': ['benzodiazepines', 'benzodiazepine', 'cns depressants'],
  'diazepam': ['benzodiazepines', 'benzodiazepine', 'cns depressants'],
  'lorazepam': ['benzodiazepines', 'benzodiazepine', 'cns depressants'],
  'clonazepam': ['benzodiazepines', 'benzodiazepine', 'cns depressants'],
  'lisinopril': ['ace inhibitors', 'ace inhibitor', 'acei'],
  'enalapril': ['ace inhibitors', 'ace inhibitor', 'acei'],
  'ramipril': ['ace inhibitors', 'ace inhibitor', 'acei'],
  'losartan': ['angiotensin receptor blockers', 'arbs'],
  'atorvastatin': ['statins', 'hmg-coa reductase inhibitors'],
  'simvastatin': ['statins', 'hmg-coa reductase inhibitors'],
  'rosuvastatin': ['statins', 'hmg-coa reductase inhibitors'],
  'metformin': ['biguanides'],
  'insulin': ['insulins'],
  'spironolactone': ['potassium-sparing diuretics'],
  'furosemide': ['loop diuretics', 'diuretics'],
  'hydrochlorothiazide': ['thiazide diuretics', 'diuretics'],
};

const List<String> _highWords = [
  'contraindicated', 'do not use', 'do not administer', 'should not be used',
  'avoid', 'fatal', 'life-threatening', 'death', 'serious bleeding',
  'bleeding', 'hemorrhage', 'serotonin syndrome', 'respiratory depression',
  'profound sedation', 'coma', 'lactic acidosis', 'rhabdomyolysis',
  'hyperkalemia',
];

const List<String> _moderateWords = [
  'monitor', 'caution', 'increase', 'decrease', 'reduce', 'adjust',
  'risk', 'potentiate', 'enhance', 'elevat', 'impair', 'diminish',
];

const List<String> _noEffectWords = [
  'no clinically', 'not clinically', 'no significant', 'did not',
  'does not affect', 'no effect', 'no dose adjustment', 'not expected',
  'no pharmacokinetic interaction', 'no interaction',
];

const _rank = {'Low': 0, 'Moderate': 1, 'High': 2};

class _Drug {
  final Medication med;
  final List<String> ingredients;
  final Map<String, DrugLabel> labels; 
  final bool offline;

  _Drug(this.med, this.ingredients, this.labels, this.offline);

  List<String> get specificTerms => ingredients;
  List<String> get classTerms => {
        for (final i in ingredients) ...?_drugClasses[i],
      }.toList();
}

class _Finding {
  final String severity;
  final String detail;
  const _Finding(this.severity, this.detail);
}

String _plainName(String name) {
  final words = name
      .toLowerCase()
      .split(RegExp(r'[^a-z\-]+'))
      .where((w) => w.length > 1 && !['mg', 'mcg', 'ml', 'tablet', 'tablets',
          'capsule', 'capsules', 'oral', 'tab', 'cap'].contains(w))
      .toList();
  final first = words.isEmpty ? name.toLowerCase().trim() : words.first;
  return offlineBrandNames[first] ?? first;
}

Future<_Drug> _lookUp(Medication med) async {
  try {
    var rxcui = med.rxcui;
    if (rxcui == 'N/A' || int.tryParse(rxcui) == null) {
      rxcui = await findRxcui(med.name) ?? '';
    }
    var ingredients =
        rxcui.isEmpty ? <String>[] : await findIngredients(rxcui);
    if (ingredients.isEmpty) ingredients = [_plainName(med.name)];

    final fda = OpenFdaService();
    final labels = <String, DrugLabel>{};
    for (final i in ingredients) {
      final label = await fda.getLabel(i);
      if (label != null) labels[i] = label;
    }
    return _Drug(med, ingredients, labels, false);
  } catch (e) {
    print('Online check failed for ${med.name}: $e');
    return _Drug(med, [_plainName(med.name)], {}, true);
  }
}

_Finding? _search(String text, List<String> terms, {required bool serious}) {
  if (text.isEmpty || terms.isEmpty) return null;
  final pattern = RegExp(
    r'\b(' + terms.map(RegExp.escape).join('|') + r')\b',
    caseSensitive: false,
  );
  _Finding? best;
  for (final sentence in text.split(RegExp(r'(?<=[.;])\s+'))) {
    final match = pattern.firstMatch(sentence);
    if (match == null) continue;
    final s = sentence.toLowerCase();
    if (_noEffectWords.any(s.contains)) continue;

    String severity;
    if (serious || _highWords.any(s.contains)) {
      severity = 'High';
    } else if (_moderateWords.any(s.contains)) {
      severity = 'Moderate';
    } else {
      severity = 'Low';
    }
    if (best == null || _rank[severity]! > _rank[best.severity]!) {
      best = _Finding(severity, _shorten(sentence, match.start));
    }
  }
  return best;
}

String _shorten(String s, int at) {
  if (s.length <= 220) return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  final start = (at - 100).clamp(0, s.length);
  final end = (at + 120).clamp(0, s.length);
  final part = s.substring(start, end).replaceAll(RegExp(r'\s+'), ' ').trim();
  return '${start > 0 ? '...' : ''}$part${end < s.length ? '...' : ''}';
}

_Finding? _checkLabel(_Drug a, _Drug b) {
  _Finding? best;
  void keep(_Finding? f, String source) {
    if (f == null) return;
    if (best == null || _rank[f.severity]! > _rank[best!.severity]!) {
      best = _Finding(f.severity, '$source: "${f.detail}"');
    }
  }

  for (final entry in a.labels.entries) {
    final label = entry.value;
    final source = 'FDA label of ${entry.key}';
    final otherClasses =
        b.classTerms.where((t) => !a.classTerms.contains(t)).toList();
    for (final terms in [b.specificTerms, otherClasses]) {
      keep(_search(label.serious, terms, serious: true), source);
      keep(_search(label.interactions, terms, serious: false), source);
      keep(_search(label.warnings, terms, serious: false), source);
    }
  }
  return best;
}

Interaction? _checkPair(_Drug a, _Drug b) {
  final name = '${a.med.name} + ${b.med.name}';

  final same = a.ingredients.where(b.ingredients.contains).toList();
  if (same.isNotEmpty) {
    return Interaction(
      drugs: name,
      severity: 'High',
      detail: 'Both contain ${same.join(', ')}: taking both doubles the dose.',
    );
  }

  _Finding? best;

  final sharedClass = a.classTerms.where(b.classTerms.contains).toList();
  if (sharedClass.isNotEmpty) {
    best = _Finding('Moderate',
        'Both are ${sharedClass.first.toUpperCase()}: side effects add up.');
  }

  for (final f in [_checkLabel(a, b), _checkLabel(b, a)]) {
    if (f != null &&
        (best == null || _rank[f.severity]! > _rank[best.severity]!)) {
      best = f;
    }
  }

  for (final x in a.ingredients) {
    for (final y in b.ingredients) {
      final s = offlineSeverity(x, y);
      if (s != null && (best == null || _rank[s]! > _rank[best.severity]!)) {
        best = _Finding(s, 'Known interaction (offline list).');
      }
    }
  }

  if (best == null) return null;
  return Interaction(drugs: name, severity: best.severity, detail: best.detail);
}

Future<AnalysisRecord> analyze(List<Medication> meds) async {
  final drugs = await Future.wait(meds.map(_lookUp));

  final found = <Interaction>[];
  for (var i = 0; i < drugs.length; i++) {
    for (var j = i + 1; j < drugs.length; j++) {
      final result = _checkPair(drugs[i], drugs[j]);
      if (result != null) found.add(result);
    }
  }
  found.sort((x, y) => _rank[y.severity]!.compareTo(_rank[x.severity]!));

  String severity = 'Low';
  if (found.any((i) => i.severity == 'High')) {
    severity = 'High';
  } else if (found.any((i) => i.severity == 'Moderate')) {
    severity = 'Moderate';
  }

  final offline = [for (final d in drugs) if (d.offline) d.med.name];
  final noLabel = [
    for (final d in drugs) if (!d.offline && d.labels.isEmpty) d.med.name,
  ];

  var summary = found.isEmpty
      ? 'No interactions were found between these ${meds.length} medicines in their FDA labels.'
      : '${found.length} interaction(s) found among ${meds.length} medicines, based on their FDA labels. The highest risk level is $severity, so please review the combination with a doctor.';
  if (offline.isNotEmpty) {
    summary +=
        ' ${offline.join(', ')} could not be checked online (no internet?), so only the small offline list was used for them.';
  }
  if (noLabel.isNotEmpty) {
    summary += ' No FDA label was found for ${noLabel.join(', ')}.';
  }
  summary += ' Always confirm with a pharmacist.';

  return AnalysisRecord(
    date: formatNow(),
    severity: severity,
    medications: List.unmodifiable(meds),
    summary: summary,
    interactions: found,
    questions: const [
      'Is it safe to keep taking all of these medicines together?',
      'Are there safer alternatives for any of the medicines flagged above?',
      'What warning signs should we watch for at home?',
    ],
  );
}
