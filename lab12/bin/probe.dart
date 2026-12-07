// ignore_for_file: avoid_print
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> get(Map<String, String> q) async {
  final r = await http.get(Uri.https('randomuser.me', '/api/1.4/', q));
  return jsonDecode(r.body) as Map<String, dynamic>;
}

List<String> names(Map<String, dynamic> j) =>
    (j['results'] as List).map((p) => '${p['name']['first']} ${p['name']['last']}').toList();

Future<void> main() async {
  print('--- with seed, run 1 and run 2');
  final a = names(await get({'results': '3', 'seed': 'lab12'}));
  final b = names(await get({'results': '3', 'seed': 'lab12'}));
  print(a);
  print(b);
  print('same: ${a.join() == b.join()}');

  print('--- without seed, run 1 and run 2');
  final c = names(await get({'results': '3'}));
  final d = names(await get({'results': '3'}));
  print(c);
  print(d);
  print('same: ${c.join() == d.join()}');

  print('--- postcode types, nat=us,gb,nl');
  final j = await get({'results': '20', 'nat': 'us,gb,nl'});
  print((j['results'] as List).map((p) => p['location']['postcode'].runtimeType).toSet());

  print('--- gender=female together with a seed');
  final g = await get({'results': '20', 'seed': 'lab12', 'gender': 'female'});
  print((g['results'] as List).map((p) => p['gender']).toSet());
}