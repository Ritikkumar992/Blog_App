import 'dart:convert';

import '../../models/blog_model.dart';
import 'blog_api_service.dart';

abstract interface class BlogApiDataSource {
  Future<List<BlogModel>> loadBlogs();
}

class BlogApiDataSourceImpl implements BlogApiDataSource {
  final BlogApiService apiService;
  BlogApiDataSourceImpl(this.apiService);

  @override
  Future<List<BlogModel>> loadBlogs() async {
    final jsonResponse = await apiService.getAllBlogs();

    final List blogsJson = jsonResponse['blogs'] ?? [];

    return blogsJson
        .map((json) => BlogModel.fromApiJson(json))
        .toList();
  }
}
