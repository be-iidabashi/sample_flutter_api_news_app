import 'package:flutter/material.dart';
import 'apis/news_api.dart';
import 'apis/weather_api.dart';
import 'models/async_result.dart';
import 'models/news.dart';
import 'models/weather.dart';
import 'widgets/news.dart';
import 'widgets/weather.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  AsyncResult<List<News>> newsState = AsyncResultLoading();
  AsyncResult<Weather> weatherState = AsyncResultLoading();

  @override
  void initState(){
    super.initState();
    loadNews();
    loadWeather();
  }
  void loadNews() async{
    try {
      final result = await getNews();
      setState((){
        newsState = AsyncResultSuccess(result);
      });
    } catch (e) {
      setState(() {
        newsState = AsyncResultError();
      });
    }
  }
  void loadWeather() async{
    try{
      final result = await getWeather();
      setState((){
        weatherState = AsyncResultSuccess(result);
      });
    } catch (e) {
      setState((){
        weatherState = AsyncResultError();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF32cd32),
        centerTitle: true,
        title: const Text(
          'News App',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold
          ),
        ),
      ),
      body: switch((newsState, weatherState)){
        (AsyncResultLoading(), _) || (_, AsyncResultLoading())
        => Center(child: CircularProgressIndicator()),

        (AsyncResultSuccess(data: List<News> articles), AsyncResultSuccess(data: Weather weatherInfo)) 
        => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WeatherCard(weatherInfo: weatherInfo),
              Expanded(
                child: ListView.builder(
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    return NewsCard(news: articles[index]);
                  },
                ),
              ),
            ],
          ),

        _ => Center(child: Text("データの取得に失敗しました。", style: TextStyle(color: Colors.red),))
      },
    );
  }
}
