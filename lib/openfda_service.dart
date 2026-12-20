import 'dart:convert';
import 'package:http/http.dart' as http;

// The parts of an official FDA drug label that talk about other drugs.
class DrugLabel {
  final String interactions; // "Drug Interactions" section
  final String serious; // Boxed warning + Contraindications
  final String warnings; // Warnings and precautions

  const DrugLabel({
    required this.interactions,
    required this.serious,
    required this.warnings,
  });
}

// Reads FDA drug labels from the free openFDA API (no key needed for
// normal use: 240 requests per minute, 1000 per day per IP address).
// https://open.fda.gov/apis/drug/label/
class OpenFdaService {
  // Labels already downloaded in this session, by ingredient name.
  static final Map<String, DrugLabel?> _cache = {};

  // Returns the label of a medicine with this ingredient, or null if the
  // FDA has no label for it. Throws if the network/server fails.
  Future<DrugLabel?> getLabel(String ingredient) async {
    final key = ingredient.toLowerCase();
    if (_cache.containsKey(key)) return _cache[key];

    final name = key.replaceAll('"', '');
    final uri = Uri.https('api.fda.gov', '/drug/label.json', {
      // generic name OR active substance; prefer labels that have the
      // drug interactions section
      'search': '(openfda.generic_name:"$name" openfda.substance_name:"$name")'
          ' AND _exists_:drug_interactions',
      'limit': '1',
    });

    var response =
        await http.get(uri).timeout(const Duration(seconds: 10));

    // Some older labels have no separate interactions section: try again
    // without that condition.
    if (response.statusCode == 404) {
      final retry = Uri.https('api.fda.gov', '/drug/label.json', {
        'search': 'openfda.generic_name:"$name" openfda.substance_name:"$name"',
        'limit': '1',
      });
      response = await http.get(retry).timeout(const Duration(seconds: 10));
    }

    if (response.statusCode == 404) {
      _cache[key] = null; // openFDA answers 404 when nothing matches
      return null;
    }
    if (response.statusCode != 200) {
      throw Exception('openFDA error ${response.statusCode}');
    }

    final results = jsonDecode(response.body)['results'] as List?;
    if (results == null || results.isEmpty) {
      _cache[key] = null;
      return null;
    }
    final r = results.first as Map<String, dynamic>;

    final label = DrugLabel(
      interactions: _join(r, ['drug_interactions']),
      serious: _join(r, ['boxed_warning', 'contraindications']),
      warnings: _join(r, ['warnings_and_cautions', 'warnings', 'precautions']),
    );
    _cache[key] = label;
    return label;
  }

  // Label fields are lists of strings; join the ones that exist.
  String _join(Map<String, dynamic> r, List<String> fields) => [
        for (final f in fields)
          if (r[f] is List) (r[f] as List).join(' '),
      ].join(' ');
}
