import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';


Future<String?> summarize(String title, String description) async{
  await dotenv.load(fileName: ".env");
  final apiKey = dotenv.env['AI_API_KEY'] ?? '';
  final model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: apiKey,
    systemInstruction: Content.system(
      'これからニュースのタイトルと概要(ただし途中まで。)を「タイトル：... 概要：...」の形式で与えます。あなたはそれに対して、ニュースの内容を予測し、その内容を要約して回答してください。'
      '答える時は客観的にかつ、誰にでも分かりやすいように、そして、必ず300字以上400字以内にまとめてください。'
    ),
  );

  final prompt = "タイトル: $title 概要：$description";
  final content = [Content.text(prompt)];
  final answer = await generateAnswer(model, content);
  return answer;
}


Future<String?> advise(String condition, double temperature) async{
  await dotenv.load(fileName: ".env");
  final apiKey = dotenv.env['AI_API_KEY'] ?? '';
  final model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: apiKey,
    systemInstruction: Content.system(
      'これから現在の天気と気温の情報を渡すので、それに対して天気に関する助言を50文字前後で返してください。'
      '例)雨が降るので傘を持っていきましょう。/肌寒いので上着を羽織ることをお勧めします。(なお、このままの文章を採用する必要はないので、独自で考えてください。)'
    ),
  );

  final prompt = "天気: $condition 気温：$temperature";
  final content = [Content.text(prompt)];
  final answer = await generateAnswer(model, content);
  return answer;
}

Future<String?> generateAnswer(GenerativeModel model, List<Content> content) async{
  int maxRetries = 3;
  int delaySeconds = 2;

  for (int i = 1; i <= maxRetries; i++){
    try{
      final response = await model.generateContent(content);
      return response.text;
    }catch(e){
      if (e.toString().contains('503') || e.toString().contains('UNAVAILABLE')) {
        await Future.delayed(Duration(seconds: delaySeconds));
        delaySeconds *= 2;
      }else{
        rethrow;
      }
    }
  }
  throw Exception('サーバーの混雑により、リトライ上限に達しました。');
}
