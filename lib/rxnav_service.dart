import 'dart:convert';
import 'package:http/http.dart' as http;

Future<dynamic> _getJson(String address) async {
  final response =
      await http.get(Uri.parse(address)).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw Exception('Server error ${response.statusCode}');
  }
  return jsonDecode(response.body);
}

Future<String?> findRxcui(String name) async {
  final term = Uri.encodeComponent(name);

  final exact = await _getJson(
    'https://rxnav.nlm.nih.gov/REST/rxcui.json?name=$term&search=2',
  );
  final ids = exact['idGroup']?['rxnormId'];
  if (ids != null && ids.isNotEmpty) return ids[0].toString();

  final close = await _getJson(
    'https://rxnav.nlm.nih.gov/REST/approximateTerm.json?term=$term&maxEntries=1',
  );
  final candidates = close['approximateGroup']?['candidate'];
  if (candidates != null && candidates.isNotEmpty) {
    return candidates[0]['rxcui'].toString();
  }

  return null;
}

Future<List<String>> findIngredients(String rxcui) async {
  final names = <String>{};

  final props = await _getJson(
    'https://rxnav.nlm.nih.gov/REST/rxcui/$rxcui/properties.json',
  );
  final p = props['properties'];
  if (p != null && (p['tty'] == 'IN' || p['tty'] == 'PIN')) {
    names.add(p['name'].toString().toLowerCase());
  }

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
