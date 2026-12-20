import 'dart:convert';
import 'package:http/http.dart' as http;

// Gets the JSON from an RxNav address
Future<dynamic> _getJson(String address) async {
  final response =
      await http.get(Uri.parse(address)).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}');
  }
  return jsonDecode(response.body);
}

// Finds the RxCUI of a drug using the free RxNav API (National Library of Medicine)
Future<String?> findRxcui(String name) async {
  final term = Uri.encodeComponent(name);

  // 1. try an exact match on the drug name
  final exact = await _getJson(
    'https://rxnav.nlm.nih.gov/REST/rxcui.json?name=$term&search=2',
  );
  final ids = exact['idGroup']?['rxnormId'];
  if (ids != null && ids.isNotEmpty) return ids[0].toString();

  // 2. no exact match: use the closest match (works for brand names and typos)
  final close = await _getJson(
    'https://rxnav.nlm.nih.gov/REST/approximateTerm.json?term=$term&maxEntries=1',
  );
  final candidates = close['approximateGroup']?['candidate'];
  if (candidates != null && candidates.isNotEmpty) {
    return candidates[0]['rxcui'].toString();
  }

  return null;
}
// Turns an RxCUI into its active ingredient name(s), in lower case.
// e.g. Advil 200 mg tablet -> ['ibuprofen'], Coumadin -> ['warfarin'].
// A combination product returns several names.
Future<List<String>> findIngredients(String rxcui) async {
  final names = <String>{};

  // If the RxCUI is already an ingredient, use its own name.
  final props = await _getJson(
    'https://rxnav.nlm.nih.gov/REST/rxcui/$rxcui/properties.json',
  );
  final p = props['properties'];
  if (p != null && (p['tty'] == 'IN' || p['tty'] == 'PIN')) {
    names.add(p['name'].toString().toLowerCase());
  }

  // Otherwise (brand name, tablet, ...) ask for the related ingredients.
  if (names.isEmpty) {
    final related = await _getJson(
      'https://rxnav.nlm.nih.gov/REST/rxcui/$rxcui/related.json?tty=IN',
    );
    final groups = related['relatedGroup']?['conceptGroup'] ?? [];
    for (final g in groups) {
      if (g['tty'] != 'IN') continue;
      for (final c in g['conceptProperties'] ?? []) {
        names.add(c['name'].toString().toLowerCase());
      }
    }
  }

  return names.toList();
}
