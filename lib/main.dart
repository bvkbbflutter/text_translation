import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/translation_home_page.dart';
import 'providers/translation_provider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TranslationProvider(),
      child: MaterialApp(
        title: 'Text Translator',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: TranslationHomePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
