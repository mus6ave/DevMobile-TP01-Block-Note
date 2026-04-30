import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/note_service.dart';
import 'pages/home_page.dart';

// main() est async pour initialiser SharedPreferences avant runApp()
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de SharedPreferences AVANT runApp
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  runApp(
    ChangeNotifierProvider(
      // On passe prefs au constructeur de NoteService
      create: (_) => NoteService(prefs),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloc-Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}
