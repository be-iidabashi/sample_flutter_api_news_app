import 'package:flutter/material.dart';
import '../apis/genai_api.dart';
import '../models/async_result.dart';
import '../models/weather.dart';

class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.weatherInfo,
  });

  final Weather weatherInfo;

  @override
  Widget build(BuildContext context) {
    return  Container(
      decoration: BoxDecoration(
        color: weatherInfo.bgColor,
      ),
      child: InkWell(
        child: Column(
          mainAxisAlignment: .spaceBetween,
          children: [
            SizedBox(width: 5),
            Row(
              children:[
                const SizedBox(width: 5),
                Text(
                  '今日の天気：${weatherInfo.condition}',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: weatherInfo.fontColor,
                  ),
                ),
              ],
            ),
            Row(
              children:[
                const SizedBox(width: 5),
                Text(
                  '現在の気温：${weatherInfo.temperature}℃',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: weatherInfo.fontColor,
                  ),
                ),
              ],
            ),
            SizedBox(width: 5)
          ]
        ),
        onTap: () async {
          showModalBottomSheet(
            context: context,
            builder: (BuildContext context) {
              return WeatherModal(weatherInfo : weatherInfo);
            }
          );
        }
      )
    );
  }
}

class WeatherModal extends StatefulWidget {
  final Weather weatherInfo;

  const WeatherModal({
    super.key,
    required this.weatherInfo,
  });

  @override
  State<WeatherModal> createState() => _WeatherModalState();
}

class _WeatherModalState extends State<WeatherModal>{
  AsyncResult<String> adviceState = AsyncResultLoading();

  @override
  void initState(){
    super.initState();
    loadAdvice();
  }

  void loadAdvice() async{
    try{
      final advice = await advise(widget.weatherInfo.condition, widget.weatherInfo.temperature);
      if (!mounted) return;
      setState((){
        adviceState = AsyncResultSuccess(advice!);
      });
    }catch(e){
      if(!mounted) return;
      setState((){
        adviceState = AsyncResultError();
      });
    }
  }

  @override
  Widget build(BuildContext context){
    return Container(
      color: widget.weatherInfo.bgColor,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '今日の天気',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: widget.weatherInfo.fontColor,
            ),
          ),
          SizedBox(height: 7),
          Text(
            '今日の天気は${widget.weatherInfo.condition}で現在の気温は${widget.weatherInfo.temperature}℃です。',
            style: TextStyle(
              fontSize: 15,
              color: widget.weatherInfo.fontColor,
            ),
          ),
          Text(
            '最高気温は${widget.weatherInfo.maxDegrees}℃まで上昇する見込みで、最低気温は${widget.weatherInfo.minDegrees}℃です。',
            style: TextStyle(
              fontSize: 15,
              color: widget.weatherInfo.fontColor,
            ),
          ),
          switch(adviceState){
            AsyncResultLoading() => CircularProgressIndicator(),
            AsyncResultSuccess(data: String advice) => Text(advice, style: TextStyle(fontSize: 15, color: widget.weatherInfo.fontColor)),
            AsyncResultError() => Text('AIによる助言の取得に失敗しました。再度お試しください。', style:TextStyle(fontSize: 15, color: Colors.red))
          },
          SizedBox(height: 7),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF32cd32),
            ),
            child: const Text(
              '閉じる',
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}