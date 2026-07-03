import 'package:flutter/material.dart';
import '../apis/genai_api.dart';
import '../models/async_result.dart';
import '../models/news.dart';

class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.news,
  });

  final News news;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: ListTile(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.grey, width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        title : Text(
          news.title,
          style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
        ),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Text(news.publishedAt),
                Text(news.publishedBy),
              ]
            ),
            Text(news.description),
          ],
        ),
        onTap: () async{
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (BuildContext context) {
              return NewsModal(news: news);
            },
          );
        }
      ),
    );
  }
}

class NewsModal extends StatefulWidget {
  final News news;

  const NewsModal({
    super.key,
    required this.news,
  });

  @override
  State<NewsModal> createState() => _NewsModalState();
}

class _NewsModalState extends State<NewsModal> {
  AsyncResult<String> summaryState = AsyncResultLoading();

  @override
  void initState(){
    super.initState();
    loadSummary();
  }

  void loadSummary() async{
    try{
      final summarization = await summarize(widget.news.title, widget.news.description);
      if (!mounted) return;
      setState((){
        summaryState = AsyncResultSuccess(summarization ?? widget.news.content);
      });
    }catch(e){
      if(!mounted) return;
      setState((){
        summaryState = AsyncResultError();
      });
    }
  }

  @override
  Widget build(BuildContext context){
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: 500,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              widget.news.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
            SizedBox(height: 10),
            switch(summaryState){
              AsyncResultLoading() => CircularProgressIndicator(),

              AsyncResultSuccess(data: String summarization) => Text(summarization, style: TextStyle(fontSize: 15)),
              
              AsyncResultError() => Text('要約の取得に失敗しました。再度お試しください。', style: TextStyle(fontSize: 15, color: Colors.red))
            },
            SizedBox(height: 15),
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
      )
    );
  }
}