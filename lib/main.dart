import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:healthcare_assistant/screens/chat_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env"); // 載入環境變數
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "AI Healthcare",
      theme: ThemeData(
        fontFamily: 'SF Pro Display',
        primaryColor: Color(0xFF00BFA6),
        scaffoldBackgroundColor: Color(0xFFF8FFFE),
        colorScheme: ColorScheme.light(
          primary: Color(0xFF00BFA6),
          secondary: Color(0xFF4CAF50),
          surface: Colors.white,
          background: Color(0xFFF8FFFE),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF00BFA6)),
          titleTextStyle: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      home: ChatScreen(),
    );
  }
}
