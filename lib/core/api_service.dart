
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<List> fetchCharacters(int page) async {
    final baseUrl = dotenv.env['BASE_URL'];
    final res = await _dio.get("$baseUrl/character?page=$page");
    return res.data['results'];
  }
}