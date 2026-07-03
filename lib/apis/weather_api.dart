import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/weather.dart';


Future<Weather> getWeather() async {
  const String latitude = '37.4220';
  const String longitude = '-122.0841';

  await dotenv.load(fileName: ".env");
  final apiKey = dotenv.env['WEATHER_API_KEY'] ?? '';

  final url = Uri.parse(
    'https://api.openweathermap.org/data/2.5/weather'
    '?lat=$latitude'
    '&lon=$longitude'
    '&appid=$apiKey'
    '&units=metric'
    '&lang=ja'
  );

  final response = await http.get(url);
  if (response.statusCode == 200) {
    final Map<String, dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
    final Weather weatherInfo;

    final int conditionId = data['weather'][0]['id'].toInt();

    final Color bgColor;
    final Color fontColor;
    if(200 <= conditionId && conditionId < 300){
      bgColor = Color(0xFF2C1B4D);
      fontColor = Color(0xFFBB86FC);
    }
    else if(300 <= conditionId && conditionId < 400){
      bgColor = Color(0xFF7A92A3);
      fontColor = Color(0xFFE3EFF5);
    }
    else if(500 <= conditionId && conditionId < 600){
      bgColor = Color(0xFF3A6073);
      fontColor = Color(0xFF97CADB);
    }
    else if(600 <= conditionId && conditionId < 700){
      bgColor = Color(0xFFD4E6F1);
      fontColor = Color(0xFF2C3E50);
    }
    else if(700 <= conditionId && conditionId < 800){
      bgColor = Color(0xFFBDC3C7);
      fontColor = Color(0xFF2C3E50);
    }
    else if(800 <= conditionId && conditionId < 802){
      bgColor = Color(0xFF4A90E2);
      fontColor = Color(0xFFF5A623);
    }
    else{
      bgColor = Color(0xFF95A5A6);
      fontColor = Color(0xFFFFFFFF);
    }

    weatherInfo = Weather(
      condition: data['weather'][0]['description'],
      temperature: data['main']['temp'].toDouble(),
      maxDegrees: data['main']['temp_max'].toDouble(),
      minDegrees: data['main']['temp_min'].toDouble(),
      bgColor: bgColor,
      fontColor: fontColor,
    );
    
    return weatherInfo;
  } else {
    throw Exception('サーバーエラー: ${response.statusCode}');
  }
}