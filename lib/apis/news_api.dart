import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/news.dart';


Future<List<News>> getNews() async {
  const searchQuery = '人工知能';

  await dotenv.load(fileName: ".env");
  final apiKey = dotenv.env['NEWS_API_KEY'] ?? '';

  final url = Uri.parse(
    'https://gnews.io/api/v4/search'
    '?q=$searchQuery'
    '&lang=ja'
    '&country=jp'
    '&max=10'
    '&apikey=$apiKey',
  );

  final response = await http.get(url);
  if (response.statusCode == 200) {
    final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
    final List<dynamic> articles = data['articles'] ?? [];
    final List<News> newsList = [];
    

    for (var i = 0; i < articles.length; i++) {
      final article = articles[i];
      newsList.add(
        News(
          title : article['title'],
          publishedBy : article['source']['name'],
          publishedAt : article['publishedAt'],
          description : article['description'],
          content : article['content'],
        )
      );
    }
    return newsList;
  } else {
    throw Exception('サーバーエラー: ${response.statusCode}');
  }
}