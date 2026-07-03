import 'package:flutter/material.dart';

class Weather {
  Weather({
    required this.condition,
    required this.temperature,
    required this.maxDegrees,
    required this.minDegrees,
    required this.bgColor,
    required this.fontColor,
  });

  String condition;
  double temperature;
  double maxDegrees;
  double minDegrees;
  Color bgColor;
  Color fontColor;

}