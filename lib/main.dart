import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
void main() async {
 WidgetsFlutterBinding.ensureInitialized();
 await Firebase.initializeApp(
 options: DefaultFirebaseOptions.currentPlatform,
 );
 runApp(const PitakaApp());
}
class PitakaApp extends StatelessWidget {
 const PitakaApp({super.key});
 @override
 Widget build(BuildContext context) {
 return MaterialApp(
 title: 'Pitaka App',
 debugShowCheckedModeBanner: false,
 theme: ThemeData(
 colorScheme: ColorScheme.fromSwatch().copyWith(
 primary: Colors.black,
 secondary: Colors.grey,
 ),
 inputDecorationTheme: InputDecorationTheme(
 focusedBorder: OutlineInputBorder(
 borderSide: const BorderSide(color: Colors.black, width: 2),
 borderRadius: BorderRadius.circular(12),
 ),
 border: OutlineInputBorder(
 borderRadius: BorderRadius.circular(12),
 ),
 ),
 scaffoldBackgroundColor: Colors.white,
 ),
 home: const SplashScreen(),
);
 }
} 
