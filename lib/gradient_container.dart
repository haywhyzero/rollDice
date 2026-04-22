// import 'package:first_app/styled_text.dart';
import 'package:flutter/material.dart';

const startAlignment = Alignment.topLeft;
const endAlignment = Alignment.bottomRight;

class GradientContainer extends StatelessWidget {
  //the class constructor
  const GradientContainer({super.key, required this.colorList, required this.child});

  final List<Color> colorList;
  final Widget child;
  @override //It overrides some stuffs that needed to be used from the StatelessWidget
//The build method
  Widget build(context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colorList,
          begin: startAlignment,
          end: endAlignment,
        ),
      ),
      child: Center(
        child: child,
      ),
    );
  }
}
