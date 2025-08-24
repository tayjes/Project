import 'package:flutter/material.dart';
import  'welcome.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(myapp());
}

class myapp extends StatelessWidget {
  const myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false,home:WelcomeScreen(),);
  }
}
