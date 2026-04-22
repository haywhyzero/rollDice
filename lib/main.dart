import 'package:flutter/material.dart';
import 'package:rolldice/gradient_container.dart';
import 'package:rolldice/roller_dice.dart';

void main() {
  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color.fromARGB(255, 123, 93, 173))
      ),
      home: const GradientContainer(colorList:
        [
          Color.fromARGB(255, 207, 198, 222),
          Color.fromARGB(192, 249, 246, 255),
        ],
        child: GameSetupScreen(),
      ),
    );
  }
}
