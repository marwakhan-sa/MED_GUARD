import 'dart:convert';
import 'package:http/http.dart' as http;

class DrugLabel {
  final String interactions; 
  final String serious; 
  final String warnings; 

  const DrugLabel({
    required this.interactions,
    required this.serious,
    required this.warnings,
  });
}

class OpenFdaService {
  static final Map<String, DrugLabel?> _cache = {};

  Future<DrugLabel?> getLabel(String ingredient) async {
    final key = ingredient.toLowerCase();
    if (_cache.containsKey(key)) return _cache[key];

    final name = key.replaceAll('"', '');
    final uri = Uri.https('api.fda.gov', '/drug/label.json', {
      'search': '(openfda.generic_name:"$name" openfda.substance_name:"$name")'
          ' AND _exists_:drug_interactions',
      'limit': '1',
    });

    var response =
        await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) {
      final retry = Uri.https('api.fda.gov', '/drug/label.json', {
        'search': 'openfda.generic_name:"$name" openfda.substance_name:"$name"',
        'limit': '1',
      });
      response = await http.get(retry).timeout(const Duration(seconds: 10));
    }

    if (response.statusCode == 404) {
      _cache[key] = null; 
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

  String _join(Map<String, dynamic> r, List<String> fields) => [
        for (final f in fields)
          if (r[f] is List) (r[f] as List).join(' '),
      ].join(' ');
}
