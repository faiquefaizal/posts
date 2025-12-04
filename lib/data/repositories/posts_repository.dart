import 'dart:convert';
import 'dart:developer';

import 'package:post_list/data/models/post_model.dart';
import 'package:http/http.dart' as http;

class PostsRepository {
  static const _baseUrl = "https://jsonplaceholder.typicode.com";
  Future<List<PostModel>> fetchPost(int page) async {
    final url = Uri.parse("$_baseUrl/posts?_page=$page&_limit=20");
    final response = await http.get(url);
    if (response.statusCode == 200) {
      List<Map<String, String>> jsonDataList = jsonDecode(response.body);
      log(jsonDataList.toString());
      return jsonDataList.map((data) => PostModel.fromJson(data)).toList();
    } else {
      throw Exception("failed to throw error");
    }
  }
}
