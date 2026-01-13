import 'dart:convert';
import 'package:http/http.dart' as http;


class BlogApiService {
  static const String _baseUrl = 'https://shrimo.com/fake-api';

  Future<Map<String, dynamic>> getAllBlogs() async {
    final uri = Uri.parse('$_baseUrl/blog');

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load blogs');
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }
}

