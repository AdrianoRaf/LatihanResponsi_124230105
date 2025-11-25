import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:amiibo/models/amiibo_model.dart';

class AmiiboService {
  final String baseUrl = 'http://amiiboapi.com/api/amiibo';

  // Fetch Amiibo by head
  Future<Amiibo> getAmiiboByHead(String head) async {
    final response = await http.get(Uri.parse('$baseUrl/?head=$head'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['amiibo'][0];
      return Amiibo.fromJson(data);
    } else {
      throw Exception('Failed to load amiibo');
    }
  }

  // Fetch full list of Amiibo
  Future<List<Amiibo>> getAmiiboList() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> list = data['amiibo'] ?? [];
      return list.map((item) => Amiibo.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load amiibo list');
    }
  }
}
